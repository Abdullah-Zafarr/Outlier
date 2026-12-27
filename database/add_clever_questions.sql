-- Outlier: Additive Clever Questions Update (MariaDB 10.4+ / MySQL 8+ / TiDB Cloud)
-- Select your target database first (for example in TiDB Cloud SQL Editor).
-- Safe to re-run: contains no TRUNCATE, no DROP, and no USE statement.
-- Preserves players, sessions, leaderboards, and AI-cached answers.
SET NAMES utf8mb4;

-- Mode: Geography (geography)
INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a landlocked country', 'Think Central Europe, Central Asia, South America, or microstates.'
FROM game_modes m
WHERE m.slug = 'geography'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a landlocked country'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Switzerland', 'switzerland', 16, 'common', 76.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'swiss'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country' AND aa.normalized_answer = 'switzerland'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'swiss'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Austria', 'austria', 24, 'common', 58.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Nepal', 'nepal', 22, 'common', 62.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Afghanistan', 'afghanistan', 30, 'common', 48.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mongolia', 'mongolia', 34, 'common', 41.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bolivia', 'bolivia', 39, 'uncommon', 34.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Paraguay', 'paraguay', 47, 'uncommon', 23.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Czech Republic', 'czech republic', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'czechia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country' AND aa.normalized_answer = 'czech republic'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'czechia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hungary', 'hungary', 44, 'uncommon', 27.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ethiopia', 'ethiopia', 48, 'uncommon', 22.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kazakhstan', 'kazakhstan', 36, 'common', 38.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Serbia', 'serbia', 57, 'uncommon', 15.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bhutan', 'bhutan', 63, 'uncommon', 11.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Laos', 'laos', 65, 'rare', 10.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Uzbekistan', 'uzbekistan', 67, 'rare', 9.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Moldova', 'moldova', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Andorra', 'andorra', 82, 'rare', 3.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Liechtenstein', 'liechtenstein', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Vatican City', 'vatican city', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'vatican'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country' AND aa.normalized_answer = 'vatican city'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'vatican'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'holy see'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country' AND aa.normalized_answer = 'vatican city'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'holy see'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'San Marino', 'san marino', 90, 'outlier', 1.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lesotho', 'lesotho', 91, 'outlier', 1.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Eswatini', 'eswatini', 95, 'outlier', 0.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'swaziland'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a landlocked country' AND aa.normalized_answer = 'eswatini'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'swaziland'
  )
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a country whose name starts with the letter M', 'Think island nations in the Indian or Pacific Ocean, or small European states.'
FROM game_modes m
WHERE m.slug = 'geography'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a country whose name starts with the letter M'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mexico', 'mexico', 13, 'common', 82.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Morocco', 'morocco', 23, 'common', 60.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Malaysia', 'malaysia', 26, 'common', 54.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Madagascar', 'madagascar', 34, 'common', 41.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mongolia', 'mongolia', 40, 'uncommon', 32.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Myanmar', 'myanmar', 45, 'uncommon', 25.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'burma'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M' AND aa.normalized_answer = 'myanmar'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'burma'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Maldives', 'maldives', 48, 'uncommon', 22.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Malta', 'malta', 55, 'uncommon', 16.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mozambique', 'mozambique', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mali', 'mali', 62, 'uncommon', 12.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Monaco', 'monaco', 58, 'uncommon', 14.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Montenegro', 'montenegro', 70, 'rare', 7.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Moldova', 'moldova', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Malawi', 'malawi', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mauritius', 'mauritius', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mauritania', 'mauritania', 87, 'outlier', 2.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Micronesia', 'micronesia', 92, 'outlier', 1.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'federated states of micronesia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M' AND aa.normalized_answer = 'micronesia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'federated states of micronesia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Marshall Islands', 'marshall islands', 94, 'outlier', 0.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country whose name starts with the letter M'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a capital city that is NOT its country\'s largest city', 'Think planned capitals built for government rather than population.'
FROM game_modes m
WHERE m.slug = 'geography'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Washington, D.C.', 'washington d c', 16, 'common', 76.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'washington'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'washington d c'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'washington'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'washington dc'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'washington d c'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'washington dc'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'dc'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'washington d c'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'dc'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Canberra', 'canberra', 21, 'common', 65.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ottawa', 'ottawa', 26, 'common', 55.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Brasilia', 'brasilia', 33, 'common', 43.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ankara', 'ankara', 37, 'common', 36.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Islamabad', 'islamabad', 31, 'common', 46.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bern', 'bern', 44, 'uncommon', 27.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'berne'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'bern'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'berne'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Wellington', 'wellington', 48, 'uncommon', 22.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Abu Dhabi', 'abu dhabi', 41, 'uncommon', 30.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pretoria', 'pretoria', 56, 'uncommon', 16.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rabat', 'rabat', 60, 'uncommon', 13.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hanoi', 'hanoi', 54, 'uncommon', 17.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'New Delhi', 'new delhi', 28, 'common', 51.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'delhi'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'new delhi'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'delhi'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Abuja', 'abuja', 71, 'rare', 7.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Astana', 'astana', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'nur sultan'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'astana'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'nur sultan'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Dodoma', 'dodoma', 87, 'outlier', 2.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Naypyidaw', 'naypyidaw', 89, 'outlier', 1.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'nay pyi taw'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city' AND aa.normalized_answer = 'naypyidaw'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'nay pyi taw'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Belmopan', 'belmopan', 94, 'outlier', 0.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Yamoussoukro', 'yamoussoukro', 96, 'outlier', 0.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sucre', 'sucre', 91, 'outlier', 1.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a capital city that is NOT its country\'s largest city'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a country that spans two continents', 'Think Europe-Asia borders, Africa-Asia bridges, or overseas territories.'
FROM game_modes m
WHERE m.slug = 'geography'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a country that spans two continents'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Russia', 'russia', 14, 'common', 80.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'russian federation'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents' AND aa.normalized_answer = 'russia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'russian federation'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Turkey', 'turkey', 17, 'common', 74.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'turkiye'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents' AND aa.normalized_answer = 'turkey'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'turkiye'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Egypt', 'egypt', 24, 'common', 58.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kazakhstan', 'kazakhstan', 38, 'uncommon', 35.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Indonesia', 'indonesia', 43, 'uncommon', 28.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Azerbaijan', 'azerbaijan', 55, 'uncommon', 16.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Georgia', 'georgia', 58, 'uncommon', 14.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Panama', 'panama', 46, 'uncommon', 24.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Spain', 'spain', 52, 'uncommon', 19.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'United States', 'united states', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'usa'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents' AND aa.normalized_answer = 'united states'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'usa'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'us'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents' AND aa.normalized_answer = 'united states'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'us'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'america'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents' AND aa.normalized_answer = 'united states'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'america'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'France', 'france', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Denmark', 'denmark', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Portugal', 'portugal', 75, 'rare', 5.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Chile', 'chile', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Colombia', 'colombia', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Yemen', 'yemen', 88, 'outlier', 1.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Greece', 'greece', 72, 'rare', 6.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Italy', 'italy', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Papua New Guinea', 'papua new guinea', 92, 'outlier', 1.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'geography' AND q.prompt = 'Name a country that spans two continents'
LIMIT 1;

-- Mode: General Knowledge (general-knowledge)
INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a chemical element whose symbol does NOT match its English name', 'Think Latin or German roots like Aurum, Ferrum, or Wolfram.'
FROM game_modes m
WHERE m.slug = 'general-knowledge'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gold', 'gold', 15, 'common', 78.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'aurum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'gold'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'aurum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Silver', 'silver', 21, 'common', 65.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'argentum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'silver'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'argentum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Iron', 'iron', 24, 'common', 58.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ferrum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'iron'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ferrum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sodium', 'sodium', 32, 'common', 44.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'natrium'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'sodium'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'natrium'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Potassium', 'potassium', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'kalium'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'potassium'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'kalium'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Copper', 'copper', 44, 'uncommon', 27.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cuprum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'copper'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cuprum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lead', 'lead', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'plumbum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'lead'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'plumbum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mercury', 'mercury', 52, 'uncommon', 19.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'quicksilver'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'mercury'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'quicksilver'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'hydrargyrum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'mercury'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'hydrargyrum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tin', 'tin', 63, 'uncommon', 11.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'stannum'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'tin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'stannum'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tungsten', 'tungsten', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'wolfram'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'tungsten'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'wolfram'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Antimony', 'antimony', 92, 'outlier', 1.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'stibium'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a chemical element whose symbol does NOT match its English name' AND aa.normalized_answer = 'antimony'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'stibium'
  )
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a mammal that does NOT live mainly on land', 'Think marine mammals, freshwater species, or flying mammals.'
FROM game_modes m
WHERE m.slug = 'general-knowledge'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a mammal that does NOT live mainly on land'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Dolphin', 'dolphin', 14, 'common', 80.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'dolphins'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'dolphin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'dolphins'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Whale', 'whale', 18, 'common', 72.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'whales'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'whale'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'whales'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Blue Whale', 'blue whale', 27, 'common', 52.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bat', 'bat', 25, 'common', 56.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'bats'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'bat'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'bats'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Seal', 'seal', 34, 'common', 41.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'seals'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'seal'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'seals'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sea Lion', 'sea lion', 41, 'uncommon', 30.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Orca', 'orca', 39, 'uncommon', 34.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'killer whale'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'orca'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'killer whale'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Walrus', 'walrus', 45, 'uncommon', 25.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Otter', 'otter', 50, 'uncommon', 21.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sea Otter', 'sea otter', 54, 'uncommon', 17.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Manatee', 'manatee', 59, 'uncommon', 14.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sea cow'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'manatee'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sea cow'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Narwhal', 'narwhal', 63, 'uncommon', 11.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Beluga Whale', 'beluga whale', 66, 'rare', 9.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'beluga'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'beluga whale'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'beluga'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Porpoise', 'porpoise', 71, 'rare', 7.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Platypus', 'platypus', 57, 'uncommon', 15.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sperm Whale', 'sperm whale', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Dugong', 'dugong', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Flying Fox', 'flying fox', 84, 'rare', 2.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Amazon River Dolphin', 'amazon river dolphin', 90, 'outlier', 1.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'pink river dolphin'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'amazon river dolphin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'pink river dolphin'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'boto'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land' AND aa.normalized_answer = 'amazon river dolphin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'boto'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Vaquita', 'vaquita', 95, 'outlier', 0.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a mammal that does NOT live mainly on land'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a recognized phobia (fear)', 'Think Greek roots for fears of heights, water, crowds, or numbers.'
FROM game_modes m
WHERE m.slug = 'general-knowledge'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a recognized phobia (fear)'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Arachnophobia', 'arachnophobia', 14, 'common', 80.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Claustrophobia', 'claustrophobia', 18, 'common', 72.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Acrophobia', 'acrophobia', 28, 'common', 50.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Agoraphobia', 'agoraphobia', 35, 'common', 39.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hydrophobia', 'hydrophobia', 38, 'uncommon', 35.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'aquaphobia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)' AND aa.normalized_answer = 'hydrophobia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'aquaphobia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Trypophobia', 'trypophobia', 41, 'uncommon', 31.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Nyctophobia', 'nyctophobia', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Thalassophobia', 'thalassophobia', 45, 'uncommon', 26.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ophidiophobia', 'ophidiophobia', 56, 'uncommon', 16.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Aerophobia', 'aerophobia', 53, 'uncommon', 18.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'aviophobia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)' AND aa.normalized_answer = 'aerophobia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'aviophobia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Coulrophobia', 'coulrophobia', 62, 'uncommon', 12.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Germaphobia', 'germaphobia', 58, 'uncommon', 14.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'mysophobia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)' AND aa.normalized_answer = 'germaphobia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'mysophobia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hemophobia', 'hemophobia', 65, 'rare', 10.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'haemophobia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)' AND aa.normalized_answer = 'hemophobia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'haemophobia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Astraphobia', 'astraphobia', 71, 'rare', 7.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'brontophobia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)' AND aa.normalized_answer = 'astraphobia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'brontophobia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Cynophobia', 'cynophobia', 69, 'rare', 8.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Glossophobia', 'glossophobia', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Megalophobia', 'megalophobia', 74, 'rare', 6.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Entomophobia', 'entomophobia', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pyrophobia', 'pyrophobia', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ornithophobia', 'ornithophobia', 88, 'outlier', 1.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Triskaidekaphobia', 'triskaidekaphobia', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a recognized phobia (fear)'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a unit of measurement', 'Try SI derived units, astronomy distances, or old imperial measures.'
FROM game_modes m
WHERE m.slug = 'general-knowledge'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a unit of measurement'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Meter', 'meter', 13, 'common', 82.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'metre'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement' AND aa.normalized_answer = 'meter'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'metre'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kilogram', 'kilogram', 16, 'common', 76.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Second', 'second', 22, 'common', 62.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mile', 'mile', 25, 'common', 56.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Liter', 'liter', 27, 'common', 52.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'litre'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement' AND aa.normalized_answer = 'liter'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'litre'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pound', 'pound', 30, 'common', 48.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Foot', 'foot', 32, 'common', 44.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'feet'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement' AND aa.normalized_answer = 'foot'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'feet'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Celsius', 'celsius', 34, 'common', 41.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Watt', 'watt', 41, 'uncommon', 30.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Volt', 'volt', 43, 'uncommon', 28.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ampere', 'ampere', 47, 'uncommon', 23.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'amp'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement' AND aa.normalized_answer = 'ampere'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'amp'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Joule', 'joule', 50, 'uncommon', 21.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Newton', 'newton', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kelvin', 'kelvin', 53, 'uncommon', 18.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hertz', 'hertz', 55, 'uncommon', 16.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ohm', 'ohm', 59, 'uncommon', 14.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Light-Year', 'light year', 57, 'uncommon', 15.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pascal', 'pascal', 66, 'rare', 10.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Candela', 'candela', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mole', 'mole', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lumen', 'lumen', 72, 'rare', 6.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tesla', 'tesla', 75, 'rare', 5.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Knot', 'knot', 68, 'rare', 8.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Parsec', 'parsec', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Furlong', 'furlong', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Angstrom', 'angstrom', 89, 'outlier', 1.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Becquerel', 'becquerel', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sievert', 'sievert', 96, 'outlier', 0.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'general-knowledge' AND q.prompt = 'Name a unit of measurement'
LIMIT 1;

-- Mode: Movies (movies)
INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a movie with a one-word title', 'Think classics, Pixar hits, or sci-fi and thriller single-word titles.'
FROM game_modes m
WHERE m.slug = 'movies'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a movie with a one-word title'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Titanic', 'titanic', 14, 'common', 80.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Avatar', 'avatar', 17, 'common', 74.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Inception', 'inception', 19, 'common', 69.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Interstellar', 'interstellar', 22, 'common', 62.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Jaws', 'jaws', 25, 'common', 56.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gladiator', 'gladiator', 28, 'common', 50.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Frozen', 'frozen', 24, 'common', 58.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rocky', 'rocky', 30, 'common', 48.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Shrek', 'shrek', 27, 'common', 52.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Joker', 'joker', 32, 'common', 44.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Up', 'up', 35, 'common', 39.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Psycho', 'psycho', 40, 'uncommon', 32.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Alien', 'alien', 38, 'uncommon', 35.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Dune', 'dune', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Coco', 'coco', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Parasite', 'parasite', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Whiplash', 'whiplash', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Memento', 'memento', 53, 'uncommon', 18.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Arrival', 'arrival', 56, 'uncommon', 16.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gravity', 'gravity', 51, 'uncommon', 20.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Fargo', 'fargo', 60, 'uncommon', 13.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Moonlight', 'moonlight', 62, 'uncommon', 12.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Scarface', 'scarface', 46, 'uncommon', 24.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Casablanca', 'casablanca', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Heat', 'heat', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Vertigo', 'vertigo', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Akira', 'akira', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Amelie', 'amelie', 73, 'rare', 6.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Metropolis', 'metropolis', 77, 'rare', 5.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sicario', 'sicario', 75, 'rare', 5.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rashomon', 'rashomon', 85, 'outlier', 2.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Stalker', 'stalker', 87, 'outlier', 2.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Solaris', 'solaris', 88, 'outlier', 1.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Primer', 'primer', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Incendies', 'incendies', 91, 'outlier', 1.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie with a one-word title'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a movie where a main character is a robot, AI, or android', 'Think sci-fi thrillers, animated robots, or indie AI dramas.'
FROM game_modes m
WHERE m.slug = 'movies'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'WALL-E', 'wall e', 14, 'common', 80.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'walle'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android' AND aa.normalized_answer = 'wall e'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'walle'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'The Terminator', 'terminator', 17, 'common', 74.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'RoboCop', 'robocop', 25, 'common', 56.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'I, Robot', 'i robot', 28, 'common', 50.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Transformers', 'transformers', 22, 'common', 62.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ex Machina', 'ex machina', 41, 'uncommon', 30.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Blade Runner', 'blade runner', 38, 'uncommon', 35.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Big Hero 6', 'big hero 6', 35, 'common', 39.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'The Iron Giant', 'iron giant', 44, 'uncommon', 27.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'A.I. Artificial Intelligence', 'i artificial intelligence', 52, 'uncommon', 19.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ai artificial intelligence'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android' AND aa.normalized_answer = 'i artificial intelligence'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ai artificial intelligence'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'i'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android' AND aa.normalized_answer = 'i artificial intelligence'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'i'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Her', 'her', 49, 'uncommon', 21.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Chappie', 'chappie', 57, 'uncommon', 15.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'M3GAN', 'm3gan', 54, 'uncommon', 17.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'megan'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android' AND aa.normalized_answer = 'm3gan'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'megan'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bicentennial Man', 'bicentennial man', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Short Circuit', 'short circuit', 74, 'rare', 6.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Metropolis', 'metropolis', 78, 'rare', 4.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Upgrade', 'upgrade', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Alita: Battle Angel', 'alita battle angel', 63, 'uncommon', 11.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'alita'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android' AND aa.normalized_answer = 'alita battle angel'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'alita'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'The Wild Robot', 'wild robot', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'After Yang', 'after yang', 92, 'outlier', 1.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie where a main character is a robot, AI, or android'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name an actor who has played Batman, Spider-Man, or James Bond on film', 'Remember classic 1960s stars, voice actors, or one-film Bonds.'
FROM game_modes m
WHERE m.slug = 'movies'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Christian Bale', 'christian bale', 14, 'common', 80.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'bale'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'christian bale'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'bale'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Robert Pattinson', 'robert pattinson', 19, 'common', 69.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'pattinson'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'robert pattinson'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'pattinson'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tom Holland', 'tom holland', 16, 'common', 76.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tobey Maguire', 'tobey maguire', 20, 'common', 67.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'maguire'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'tobey maguire'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'maguire'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Andrew Garfield', 'andrew garfield', 24, 'common', 58.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'garfield'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'andrew garfield'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'garfield'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Daniel Craig', 'daniel craig', 22, 'common', 62.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'craig'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'daniel craig'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'craig'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sean Connery', 'sean connery', 29, 'common', 49.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'connery'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'sean connery'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'connery'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Michael Keaton', 'michael keaton', 32, 'common', 44.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'keaton'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'michael keaton'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'keaton'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ben Affleck', 'ben affleck', 27, 'common', 52.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'affleck'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'ben affleck'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'affleck'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pierce Brosnan', 'pierce brosnan', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'brosnan'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'pierce brosnan'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'brosnan'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Roger Moore', 'roger moore', 42, 'uncommon', 29.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'George Clooney', 'george clooney', 45, 'uncommon', 26.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'clooney'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'george clooney'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'clooney'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Val Kilmer', 'val kilmer', 52, 'uncommon', 19.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'kilmer'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'val kilmer'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'kilmer'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Timothy Dalton', 'timothy dalton', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'dalton'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'timothy dalton'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'dalton'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'George Lazenby', 'george lazenby', 75, 'rare', 5.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'lazenby'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film' AND aa.normalized_answer = 'george lazenby'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'lazenby'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Adam West', 'adam west', 57, 'uncommon', 15.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Shameik Moore', 'shameik moore', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kevin Conroy', 'kevin conroy', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Will Arnett', 'will arnett', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'David Niven', 'david niven', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name an actor who has played Batman, Spider-Man, or James Bond on film'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a movie based on a video game', 'Think 90s adaptations, horror hits, or underrated indie picks.'
FROM game_modes m
WHERE m.slug = 'movies'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a movie based on a video game'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'The Super Mario Bros. Movie', 'super mario bros movie', 14, 'common', 80.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'super mario'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'super mario bros movie'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'super mario'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'mario movie'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'super mario bros movie'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'mario movie'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'super mario bros'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'super mario bros movie'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'super mario bros'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sonic the Hedgehog', 'sonic the hedgehog', 18, 'common', 72.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sonic'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'sonic the hedgehog'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sonic'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'A Minecraft Movie', 'minecraft movie', 22, 'common', 62.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'minecraft'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'minecraft movie'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'minecraft'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Detective Pikachu', 'detective pikachu', 28, 'common', 50.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'pokemon detective pikachu'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'detective pikachu'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'pokemon detective pikachu'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mortal Kombat', 'mortal kombat', 31, 'common', 46.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tomb Raider', 'tomb raider', 34, 'common', 41.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Resident Evil', 'resident evil', 33, 'common', 42.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Uncharted', 'uncharted', 36, 'common', 38.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Five Nights at Freddy\'s', 'five nights at freddys', 39, 'uncommon', 34.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'fnaf'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'five nights at freddys'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'fnaf'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gran Turismo', 'gran turismo', 47, 'uncommon', 23.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Warcraft', 'warcraft', 50, 'uncommon', 21.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Assassin\'s Creed', 'assassins creed', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rampage', 'rampage', 55, 'uncommon', 16.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Silent Hill', 'silent hill', 58, 'uncommon', 14.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Prince of Persia', 'prince of persia', 53, 'uncommon', 18.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'prince of persia the sands of time'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'prince of persia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'prince of persia the sands of time'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hitman', 'hitman', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Max Payne', 'max payne', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Need for Speed', 'need for speed', 56, 'uncommon', 16.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Street Fighter', 'street fighter', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Doom', 'doom', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Final Fantasy: The Spirits Within', 'final fantasy the spirits within', 88, 'outlier', 1.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'spirits within'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game' AND aa.normalized_answer = 'final fantasy the spirits within'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'spirits within'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Werewolves Within', 'werewolves within', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'movies' AND q.prompt = 'Name a movie based on a video game'
LIMIT 1;

-- Mode: Sports (sports)
INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a sport played with a racket or paddle', 'Go beyond the big three: think walled courts, beaches, or historic games.'
FROM game_modes m
WHERE m.slug = 'sports'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a sport played with a racket or paddle'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tennis', 'tennis', 12, 'common', 85.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Badminton', 'badminton', 16, 'common', 76.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Table Tennis', 'table tennis', 20, 'common', 67.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ping pong'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'table tennis'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ping pong'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Squash', 'squash', 29, 'common', 49.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pickleball', 'pickleball', 33, 'common', 43.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Padel', 'padel', 37, 'common', 36.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'padel tennis'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'padel'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'padel tennis'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Racquetball', 'racquetball', 48, 'uncommon', 22.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Beach Tennis', 'beach tennis', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Real Tennis', 'real tennis', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'court tennis'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'real tennis'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'court tennis'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Soft Tennis', 'soft tennis', 82, 'rare', 3.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Paddle Tennis', 'paddle tennis', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'pop tennis'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'paddle tennis'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'pop tennis'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Basque Pelota', 'basque pelota', 87, 'outlier', 2.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'pelota'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'basque pelota'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'pelota'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Crossminton', 'crossminton', 91, 'outlier', 1.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'speedminton'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'crossminton'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'speedminton'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Frontenis', 'frontenis', 93, 'outlier', 0.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rackets', 'rackets', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'racquets'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle' AND aa.normalized_answer = 'rackets'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'racquets'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Matkot', 'matkot', 96, 'outlier', 0.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Touchtennis', 'touchtennis', 90, 'outlier', 1.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport played with a racket or paddle'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a city that has hosted the Summer or Winter Olympic Games', 'Think smaller European or North American Winter host towns.'
FROM game_modes m
WHERE m.slug = 'sports'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Paris', 'paris', 14, 'common', 80.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'London', 'london', 16, 'common', 76.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Tokyo', 'tokyo', 18, 'common', 72.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Beijing', 'beijing', 21, 'common', 65.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rio de Janeiro', 'rio de janeiro', 24, 'common', 58.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'rio'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games' AND aa.normalized_answer = 'rio de janeiro'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'rio'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Los Angeles', 'los angeles', 23, 'common', 60.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'la'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games' AND aa.normalized_answer = 'los angeles'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'la'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Athens', 'athens', 27, 'common', 52.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sydney', 'sydney', 29, 'common', 49.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rome', 'rome', 33, 'common', 43.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Barcelona', 'barcelona', 35, 'common', 39.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Seoul', 'seoul', 38, 'uncommon', 35.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Atlanta', 'atlanta', 42, 'uncommon', 29.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Montreal', 'montreal', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Munich', 'munich', 43, 'uncommon', 28.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Moscow', 'moscow', 41, 'uncommon', 30.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Berlin', 'berlin', 40, 'uncommon', 32.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sochi', 'sochi', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Vancouver', 'vancouver', 47, 'uncommon', 23.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Salt Lake City', 'salt lake city', 51, 'uncommon', 20.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Antwerp', 'antwerp', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Stockholm', 'stockholm', 60, 'uncommon', 13.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Helsinki', 'helsinki', 62, 'uncommon', 12.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Melbourne', 'melbourne', 54, 'uncommon', 17.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mexico City', 'mexico city', 53, 'uncommon', 18.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Amsterdam', 'amsterdam', 58, 'uncommon', 14.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Nagano', 'nagano', 70, 'rare', 7.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lillehammer', 'lillehammer', 78, 'rare', 4.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sapporo', 'sapporo', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Innsbruck', 'innsbruck', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Turin', 'turin', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'torino'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games' AND aa.normalized_answer = 'turin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'torino'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'PyeongChang', 'pyeongchang', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sarajevo', 'sarajevo', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Calgary', 'calgary', 66, 'rare', 10.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Chamonix', 'chamonix', 89, 'outlier', 1.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lake Placid', 'lake placid', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a city that has hosted the Summer or Winter Olympic Games'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a football (soccer) player who has won the Ballon d\'Or', 'Think defenders, goalkeepers, or 1950s–1980s European legends.'
FROM game_modes m
WHERE m.slug = 'sports'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lionel Messi', 'lionel messi', 11, 'common', 88.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'messi'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'lionel messi'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'messi'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Cristiano Ronaldo', 'cristiano ronaldo', 13, 'common', 83.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ronaldo'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'cristiano ronaldo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ronaldo'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cr7'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'cristiano ronaldo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cr7'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Luka Modric', 'luka modric', 24, 'common', 58.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'modric'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'luka modric'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'modric'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Karim Benzema', 'karim benzema', 26, 'common', 54.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'benzema'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'karim benzema'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'benzema'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rodri', 'rodri', 29, 'common', 49.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kaka', 'kaka', 32, 'common', 44.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ronaldinho', 'ronaldinho', 27, 'common', 52.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Zinedine Zidane', 'zinedine zidane', 30, 'common', 48.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'zidane'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'zinedine zidane'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'zidane'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ronaldo Nazario', 'ronaldo nazario', 31, 'common', 46.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'r9'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'ronaldo nazario'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'r9'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ronaldo lima'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'ronaldo nazario'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ronaldo lima'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Johan Cruyff', 'johan cruyff', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cruyff'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'johan cruyff'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cruyff'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Franz Beckenbauer', 'franz beckenbauer', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'beckenbauer'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'franz beckenbauer'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'beckenbauer'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Michel Platini', 'michel platini', 53, 'uncommon', 18.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'platini'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'michel platini'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'platini'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Marco van Basten', 'marco van basten', 56, 'uncommon', 16.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'van basten'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'marco van basten'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'van basten'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Fabio Cannavaro', 'fabio cannavaro', 54, 'uncommon', 17.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cannavaro'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'fabio cannavaro'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cannavaro'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Luis Figo', 'luis figo', 51, 'uncommon', 20.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'figo'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'luis figo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'figo'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Michael Owen', 'michael owen', 58, 'uncommon', 14.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rivaldo', 'rivaldo', 57, 'uncommon', 15.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'George Best', 'george best', 60, 'uncommon', 13.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lev Yashin', 'lev yashin', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'yashin'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'lev yashin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'yashin'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Alfredo Di Stefano', 'alfredo di stefano', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'di stefano'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'alfredo di stefano'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'di stefano'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Eusebio', 'eusebio', 66, 'rare', 10.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gerd Muller', 'gerd muller', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Roberto Baggio', 'roberto baggio', 65, 'rare', 10.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'baggio'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'roberto baggio'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'baggio'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'George Weah', 'george weah', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'weah'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'george weah'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'weah'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pavel Nedved', 'pavel nedved', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'nedved'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'pavel nedved'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'nedved'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Andriy Shevchenko', 'andriy shevchenko', 63, 'uncommon', 11.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'shevchenko'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'andriy shevchenko'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'shevchenko'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hristo Stoichkov', 'hristo stoichkov', 78, 'rare', 4.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'stoichkov'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'hristo stoichkov'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'stoichkov'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Lothar Matthaus', 'lothar matthaus', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'matthaus'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'lothar matthaus'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'matthaus'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Stanley Matthews', 'stanley matthews', 85, 'outlier', 2.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Matthias Sammer', 'matthias sammer', 91, 'outlier', 1.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sammer'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'matthias sammer'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sammer'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Oleg Blokhin', 'oleg blokhin', 94, 'outlier', 0.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'blokhin'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a football (soccer) player who has won the Ballon d\'Or' AND aa.normalized_answer = 'oleg blokhin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'blokhin'
  )
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a sport where players do NOT use a ball', 'Think combat, winter ice sports, track field throws, or water events.'
FROM game_modes m
WHERE m.slug = 'sports'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a sport where players do NOT use a ball'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Swimming', 'swimming', 15, 'common', 78.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Boxing', 'boxing', 19, 'common', 69.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ice Hockey', 'ice hockey', 23, 'common', 60.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'hockey'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball' AND aa.normalized_answer = 'ice hockey'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'hockey'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Badminton', 'badminton', 25, 'common', 56.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gymnastics', 'gymnastics', 29, 'common', 49.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Wrestling', 'wrestling', 31, 'common', 46.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Fencing', 'fencing', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Archery', 'archery', 38, 'uncommon', 35.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rowing', 'rowing', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Cycling', 'cycling', 34, 'common', 41.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Judo', 'judo', 45, 'uncommon', 26.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Taekwondo', 'taekwondo', 47, 'uncommon', 23.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Figure Skating', 'figure skating', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Skiing', 'skiing', 40, 'uncommon', 32.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Weightlifting', 'weightlifting', 46, 'uncommon', 24.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Surfing', 'surfing', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Karate', 'karate', 43, 'uncommon', 28.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Curling', 'curling', 56, 'uncommon', 16.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Diving', 'diving', 51, 'uncommon', 20.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Pole Vault', 'pole vault', 59, 'uncommon', 14.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Javelin Throw', 'javelin throw', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'javelin'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball' AND aa.normalized_answer = 'javelin throw'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'javelin'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sumo', 'sumo', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sumo wrestling'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball' AND aa.normalized_answer = 'sumo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sumo wrestling'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Speed Skating', 'speed skating', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Biathlon', 'biathlon', 75, 'rare', 5.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Bobsleigh', 'bobsleigh', 72, 'rare', 6.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'bobsled'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball' AND aa.normalized_answer = 'bobsleigh'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'bobsled'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Luge', 'luge', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kendo', 'kendo', 84, 'rare', 2.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Skeleton', 'skeleton', 88, 'outlier', 1.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'sports' AND q.prompt = 'Name a sport where players do NOT use a ball'
LIMIT 1;

-- Mode: History (history)
INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a country or empire that no longer exists', 'Think 20th-century breakups, European duchies, or historical kingdoms.'
FROM game_modes m
WHERE m.slug = 'history'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a country or empire that no longer exists'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Soviet Union', 'soviet union', 14, 'common', 80.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ussr'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'soviet union'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ussr'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cccp'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'soviet union'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cccp'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ottoman Empire', 'ottoman empire', 18, 'common', 72.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'ottomans'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'ottoman empire'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'ottomans'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Roman Empire', 'roman empire', 20, 'common', 67.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'rome'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'roman empire'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'rome'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Yugoslavia', 'yugoslavia', 26, 'common', 54.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Czechoslovakia', 'czechoslovakia', 30, 'common', 48.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'British Empire', 'british empire', 28, 'common', 50.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Austro-Hungarian Empire', 'austro hungarian empire', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'austria hungary'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'austro hungarian empire'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'austria hungary'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Byzantine Empire', 'byzantine empire', 39, 'uncommon', 34.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'byzantium'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'byzantine empire'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'byzantium'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Prussia', 'prussia', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'East Germany', 'east germany', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'gdr'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'east germany'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'gdr'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Persian Empire', 'persian empire', 35, 'common', 39.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mongol Empire', 'mongol empire', 37, 'common', 36.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mughal Empire', 'mughal empire', 33, 'common', 43.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Aztec Empire', 'aztec empire', 46, 'uncommon', 24.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Inca Empire', 'inca empire', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Holy Roman Empire', 'holy roman empire', 52, 'uncommon', 19.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Carthage', 'carthage', 57, 'uncommon', 15.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Republic of Venice', 'republic of venice', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kingdom of Siam', 'kingdom of siam', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'siam'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists' AND aa.normalized_answer = 'kingdom of siam'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'siam'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rhodesia', 'rhodesia', 72, 'rare', 6.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Gran Colombia', 'gran colombia', 77, 'rare', 5.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Polish-Lithuanian Commonwealth', 'polish lithuanian commonwealth', 75, 'rare', 5.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Republic of Texas', 'republic of texas', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Zaire', 'zaire', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Abyssinia', 'abyssinia', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kingdom of Hawaii', 'kingdom of hawaii', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a country or empire that no longer exists'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a famous battle in world history', 'Think ancient clashes, medieval turning points, or South Asian battles.'
FROM game_modes m
WHERE m.slug = 'history'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a famous battle in world history'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Waterloo', 'battle of waterloo', 15, 'common', 78.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'waterloo'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of waterloo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'waterloo'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Gettysburg', 'battle of gettysburg', 20, 'common', 67.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'gettysburg'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of gettysburg'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'gettysburg'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Stalingrad', 'battle of stalingrad', 22, 'common', 62.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'stalingrad'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of stalingrad'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'stalingrad'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Normandy', 'battle of normandy', 24, 'common', 58.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'd day'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of normandy'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'd day'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'normandy'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of normandy'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'normandy'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Thermopylae', 'battle of thermopylae', 31, 'common', 46.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'thermopylae'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of thermopylae'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'thermopylae'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Hastings', 'battle of hastings', 33, 'common', 43.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'hastings'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of hastings'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'hastings'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Midway', 'battle of midway', 37, 'common', 36.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'midway'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of midway'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'midway'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Marathon', 'battle of marathon', 38, 'uncommon', 35.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'marathon'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of marathon'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'marathon'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Trafalgar', 'battle of trafalgar', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'trafalgar'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of trafalgar'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'trafalgar'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of the Somme', 'battle of the somme', 41, 'uncommon', 30.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'somme'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of the somme'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'somme'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Verdun', 'battle of verdun', 46, 'uncommon', 24.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'verdun'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of verdun'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'verdun'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Agincourt', 'battle of agincourt', 52, 'uncommon', 19.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'agincourt'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of agincourt'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'agincourt'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Panipat', 'battle of panipat', 49, 'uncommon', 21.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'panipat'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of panipat'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'panipat'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Bunker Hill', 'battle of bunker hill', 50, 'uncommon', 21.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'bunker hill'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of bunker hill'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'bunker hill'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Cannae', 'battle of cannae', 62, 'uncommon', 12.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cannae'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of cannae'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cannae'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Actium', 'battle of actium', 66, 'rare', 10.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'actium'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of actium'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'actium'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Gaugamela', 'battle of gaugamela', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'gaugamela'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of gaugamela'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'gaugamela'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Salamis', 'battle of salamis', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'salamis'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of salamis'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'salamis'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Tours', 'battle of tours', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'tours'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of tours'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'tours'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Lepanto', 'battle of lepanto', 79, 'rare', 4.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'lepanto'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of lepanto'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'lepanto'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Plassey', 'battle of plassey', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'plassey'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of plassey'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'plassey'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Austerlitz', 'battle of austerlitz', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'austerlitz'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of austerlitz'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'austerlitz'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Kursk', 'battle of kursk', 60, 'uncommon', 13.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'kursk'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of kursk'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'kursk'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Sekigahara', 'battle of sekigahara', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sekigahara'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of sekigahara'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sekigahara'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Zama', 'battle of zama', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'zama'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of zama'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'zama'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Yarmouk', 'battle of yarmouk', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'yarmouk'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of yarmouk'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'yarmouk'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Battle of Hattin', 'battle of hattin', 89, 'outlier', 1.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'hattin'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous battle in world history' AND aa.normalized_answer = 'battle of hattin'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'hattin'
  )
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a historical treaty, charter, or peace agreement', 'Think ancient peace treaties, colonial accords, or climate pacts.'
FROM game_modes m
WHERE m.slug = 'history'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Versailles', 'treaty of versailles', 14, 'common', 80.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'versailles'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of versailles'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'versailles'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Magna Carta', 'magna carta', 19, 'common', 69.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Geneva Convention', 'geneva convention', 25, 'common', 56.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'geneva conventions'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'geneva convention'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'geneva conventions'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Paris', 'treaty of paris', 27, 'common', 52.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Paris Agreement', 'paris agreement', 31, 'common', 46.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'paris climate accord'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'paris agreement'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'paris climate accord'
  )
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'paris accord'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'paris agreement'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'paris accord'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Kyoto Protocol', 'kyoto protocol', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Camp David Accords', 'camp david accords', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'camp david'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'camp david accords'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'camp david'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Tordesillas', 'treaty of tordesillas', 52, 'uncommon', 19.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'tordesillas'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of tordesillas'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'tordesillas'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Westphalia', 'treaty of westphalia', 55, 'uncommon', 16.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'peace of westphalia'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of westphalia'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'peace of westphalia'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Ghent', 'treaty of ghent', 58, 'uncommon', 14.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Guadalupe Hidalgo', 'treaty of guadalupe hidalgo', 64, 'uncommon', 11.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'guadalupe hidalgo'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of guadalupe hidalgo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'guadalupe hidalgo'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Brest-Litovsk', 'treaty of brest litovsk', 67, 'rare', 9.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'brest litovsk'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of brest litovsk'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'brest litovsk'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Utrecht', 'treaty of utrecht', 72, 'rare', 6.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Nanking', 'treaty of nanking', 74, 'rare', 6.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'treaty of nanjing'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of nanking'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'treaty of nanjing'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Waitangi', 'treaty of waitangi', 78, 'rare', 4.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Lausanne', 'treaty of lausanne', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Sevres', 'treaty of sevres', 76, 'rare', 5.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'sevres'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement' AND aa.normalized_answer = 'treaty of sevres'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'sevres'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Peace of Augsburg', 'peace of augsburg', 83, 'rare', 3.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Edict of Nantes', 'edict of nantes', 81, 'rare', 3.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Verdun', 'treaty of verdun', 85, 'outlier', 2.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Treaty of Kadesh', 'treaty of kadesh', 92, 'outlier', 1.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a historical treaty, charter, or peace agreement'
LIMIT 1;

INSERT INTO questions (mode_id, prompt, hint)
SELECT m.id, 'Name a famous woman in history (before the year 2000)', 'Think scientists, ancient rulers, educators, or trailblazers.'
FROM game_modes m
WHERE m.slug = 'history'
  AND NOT EXISTS (
    SELECT 1 FROM questions q WHERE q.mode_id = m.id AND q.prompt = 'Name a famous woman in history (before the year 2000)'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Cleopatra', 'cleopatra', 13, 'common', 82.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'cleopatra vii'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'cleopatra'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'cleopatra vii'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Marie Curie', 'marie curie', 16, 'common', 76.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'curie'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'marie curie'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'curie'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Joan of Arc', 'joan of arc', 20, 'common', 67.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Queen Victoria', 'queen victoria', 24, 'common', 58.60
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'victoria'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'queen victoria'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'victoria'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rosa Parks', 'rosa parks', 22, 'common', 62.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Amelia Earhart', 'amelia earhart', 26, 'common', 54.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'earhart'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'amelia earhart'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'earhart'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Queen Elizabeth I', 'queen elizabeth i', 28, 'common', 50.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'elizabeth i'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'queen elizabeth i'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'elizabeth i'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Florence Nightingale', 'florence nightingale', 31, 'common', 46.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'nightingale'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'florence nightingale'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'nightingale'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Frida Kahlo', 'frida kahlo', 34, 'common', 41.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'kahlo'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'frida kahlo'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'kahlo'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Anne Frank', 'anne frank', 29, 'common', 49.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Harriet Tubman', 'harriet tubman', 33, 'common', 43.10
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'tubman'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'harriet tubman'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'tubman'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mother Teresa', 'mother teresa', 30, 'common', 48.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ada Lovelace', 'ada lovelace', 42, 'uncommon', 29.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'lovelace'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'ada lovelace'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'lovelace'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Catherine the Great', 'catherine the great', 44, 'uncommon', 27.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Jane Austen', 'jane austen', 39, 'uncommon', 34.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Helen Keller', 'helen keller', 36, 'common', 38.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Eleanor Roosevelt', 'eleanor roosevelt', 46, 'uncommon', 24.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Indira Gandhi', 'indira gandhi', 48, 'uncommon', 22.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Rosalind Franklin', 'rosalind franklin', 54, 'uncommon', 17.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sacagawea', 'sacagawea', 52, 'uncommon', 19.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Sojourner Truth', 'sojourner truth', 57, 'uncommon', 15.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Grace Hopper', 'grace hopper', 63, 'uncommon', 11.80
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hedy Lamarr', 'hedy lamarr', 61, 'uncommon', 12.90
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Emmeline Pankhurst', 'emmeline pankhurst', 66, 'rare', 10.00
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Wu Zetian', 'wu zetian', 68, 'rare', 8.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Boudica', 'boudica', 69, 'rare', 8.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'boudicca'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'boudica'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'boudicca'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hatshepsut', 'hatshepsut', 73, 'rare', 6.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Razia Sultana', 'razia sultana', 71, 'rare', 7.20
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'razia sultan'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'razia sultana'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'razia sultan'
  )
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Mary Wollstonecraft', 'mary wollstonecraft', 75, 'rare', 5.70
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Hypatia', 'hypatia', 82, 'rare', 3.40
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Fatima al-Fihri', 'fatima al fihri', 86, 'outlier', 2.30
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT IGNORE INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
SELECT q.id, 'Ching Shih', 'ching shih', 90, 'outlier', 1.50
FROM questions q
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)'
LIMIT 1;
INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
SELECT aa.id, 'zheng yi sao'
FROM accepted_answers aa
INNER JOIN questions q ON q.id = aa.question_id
INNER JOIN game_modes m ON m.id = q.mode_id
WHERE m.slug = 'history' AND q.prompt = 'Name a famous woman in history (before the year 2000)' AND aa.normalized_answer = 'ching shih'
  AND NOT EXISTS (
    SELECT 1 FROM answer_aliases al WHERE al.accepted_answer_id = aa.id AND al.normalized_alias = 'zheng yi sao'
  )
LIMIT 1;

-- Summary: 20 questions, 473 anchor answers, 173 aliases.
