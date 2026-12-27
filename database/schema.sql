CREATE DATABASE IF NOT EXISTS outlier_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE outlier_db;

CREATE TABLE IF NOT EXISTS players (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(32) NOT NULL,
  display_name VARCHAR(48) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_players_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS game_modes (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  slug VARCHAR(32) NOT NULL,
  name VARCHAR(48) NOT NULL,
  description VARCHAR(200) NOT NULL,
  topics VARCHAR(200) NOT NULL,
  icon_key VARCHAR(32) NOT NULL,
  sort_order TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_modes_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS questions (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  mode_id INT UNSIGNED NOT NULL,
  prompt VARCHAR(255) NOT NULL,
  hint VARCHAR(160) NOT NULL DEFAULT '',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_questions_mode (mode_id),
  CONSTRAINT fk_questions_mode
    FOREIGN KEY (mode_id) REFERENCES game_modes (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS accepted_answers (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  question_id INT UNSIGNED NOT NULL,
  canonical_answer VARCHAR(120) NOT NULL,
  normalized_answer VARCHAR(120) NOT NULL,
  rarity_score TINYINT UNSIGNED NOT NULL,
  rarity_tier ENUM('common', 'uncommon', 'rare', 'outlier') NOT NULL,
  popularity_pct DECIMAL(5,2) NOT NULL,
  source ENUM('seed', 'ai') NOT NULL DEFAULT 'seed',
  ai_reason VARCHAR(220) NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_q_norm (question_id, normalized_answer),
  KEY idx_answers_question_rarity (question_id, rarity_score),
  CONSTRAINT fk_answers_question
    FOREIGN KEY (question_id) REFERENCES questions (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS answer_aliases (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  accepted_answer_id INT UNSIGNED NOT NULL,
  normalized_alias VARCHAR(120) NOT NULL,
  PRIMARY KEY (id),
  KEY idx_alias_norm (normalized_alias),
  KEY idx_alias_answer (accepted_answer_id),
  CONSTRAINT fk_aliases_answer
    FOREIGN KEY (accepted_answer_id) REFERENCES accepted_answers (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS game_sessions (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  session_token CHAR(36) NOT NULL,
  player_id INT UNSIGNED NULL,
  guest_label VARCHAR(40) NULL,
  mode_id INT UNSIGNED NOT NULL,
  difficulty ENUM('easy', 'medium', 'hard') NOT NULL,
  total_questions TINYINT UNSIGNED NOT NULL DEFAULT 5,
  current_index TINYINT UNSIGNED NOT NULL DEFAULT 0,
  question_order_json TEXT NOT NULL,
  current_question_started_at DATETIME(3) NULL,
  total_score INT UNSIGNED NOT NULL DEFAULT 0,
  valid_count TINYINT UNSIGNED NOT NULL DEFAULT 0,
  outlier_count TINYINT UNSIGNED NOT NULL DEFAULT 0,
  status ENUM('in_progress', 'completed', 'abandoned') NOT NULL DEFAULT 'in_progress',
  started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_sessions_token (session_token),
  KEY idx_sessions_player (player_id, status),
  KEY idx_sessions_leaderboard (status, mode_id, total_score),
  CONSTRAINT fk_sessions_player
    FOREIGN KEY (player_id) REFERENCES players (id)
    ON DELETE SET NULL,
  CONSTRAINT fk_sessions_mode
    FOREIGN KEY (mode_id) REFERENCES game_modes (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS session_answers (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  session_id INT UNSIGNED NOT NULL,
  question_id INT UNSIGNED NOT NULL,
  question_number TINYINT UNSIGNED NOT NULL,
  submitted_text VARCHAR(140) NOT NULL DEFAULT '',
  matched_answer_id INT UNSIGNED NULL,
  status ENUM('valid', 'invalid', 'duplicate', 'timeout') NOT NULL,
  base_rarity_score TINYINT UNSIGNED NOT NULL DEFAULT 0,
  difficulty_multiplier DECIMAL(3,2) NOT NULL DEFAULT 1.00,
  points_awarded SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  time_taken_ms INT UNSIGNED NOT NULL DEFAULT 0,
  answered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_sess_qnum (session_id, question_number),
  KEY idx_sa_session (session_id),
  CONSTRAINT fk_sa_session
    FOREIGN KEY (session_id) REFERENCES game_sessions (id)
    ON DELETE CASCADE,
  CONSTRAINT fk_sa_question
    FOREIGN KEY (question_id) REFERENCES questions (id)
    ON DELETE CASCADE,
  CONSTRAINT fk_sa_matched_answer
    FOREIGN KEY (matched_answer_id) REFERENCES accepted_answers (id)
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS php_sessions (
  id VARCHAR(128) NOT NULL,
  data MEDIUMTEXT NOT NULL,
  updated_at INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  KEY idx_php_sessions_updated (updated_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
