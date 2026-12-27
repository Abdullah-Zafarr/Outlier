<?php
declare(strict_types=1);

/**
 * Outlier Database Setup & Seeder
 *
 * Usage:
 *   C:\xampp\php\php.exe database/setup.php              (creates schema, seeds if empty)
 *   C:\xampp\php\php.exe database/setup.php --reseed     (replaces modes/questions/answers, preserves players/sessions)
 *   C:\xampp\php\php.exe database/setup.php --reset-all  (drops and recreates all tables)
 */

require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../backend/lib/Normalizer.php';
require_once __DIR__ . '/seed_data.php';

function tierFromScore(int $score): string
{
    if ($score >= 85) {
        return 'outlier';
    }
    if ($score >= 65) {
        return 'rare';
    }
    if ($score >= 38) {
        return 'uncommon';
    }
    return 'common';
}

function sqlString(string $value): string
{
    return "'" . str_replace(["\\", "'", "\r", "\n"], ["\\\\", "\\'", "\\r", "\\n"], $value) . "'";
}

function writeSeedSql(string $path, array $modes): void
{
    $lines = [];
    $lines[] = '-- Outlier: Standalone Seed Data (MariaDB 10.4+ / MySQL 8+)';
    $lines[] = 'USE outlier_db;';
    $lines[] = 'SET NAMES utf8mb4;';
    $lines[] = 'SET FOREIGN_KEY_CHECKS = 0;';
    $lines[] = 'TRUNCATE TABLE answer_aliases;';
    $lines[] = 'TRUNCATE TABLE accepted_answers;';
    $lines[] = 'TRUNCATE TABLE questions;';
    $lines[] = 'TRUNCATE TABLE game_modes;';
    $lines[] = 'SET FOREIGN_KEY_CHECKS = 1;';
    $lines[] = '';

    $modeId = 1;
    $questionId = 1;
    $answerId = 1;

    foreach ($modes as $mode) {
        $lines[] = sprintf(
            'INSERT INTO game_modes (id, slug, name, description, topics, icon_key, sort_order) VALUES (%d, %s, %s, %s, %s, %s, %d);',
            $modeId,
            sqlString($mode['slug']),
            sqlString($mode['name']),
            sqlString($mode['description']),
            sqlString($mode['topics']),
            sqlString($mode['icon_key']),
            (int) $mode['sort_order']
        );

        foreach ($mode['questions'] as $question) {
            $lines[] = sprintf(
                'INSERT INTO questions (id, mode_id, prompt, hint) VALUES (%d, %d, %s, %s);',
                $questionId,
                $modeId,
                sqlString($question['prompt']),
                sqlString($question['hint'] ?? '')
            );

            $seenNorm = [];
            foreach ($question['answers'] as $ans) {
                [$canonical, $rarityScore, $popularityPct, $aliases] = $ans;
                $norm = AnswerNormalizer::normalize((string) $canonical);
                if ($norm === '' || isset($seenNorm[$norm])) {
                    continue;
                }
                $seenNorm[$norm] = true;
                $rarityScore = max(10, min(99, (int) $rarityScore));
                $tier = tierFromScore($rarityScore);

                $lines[] = sprintf(
                    'INSERT INTO accepted_answers (id, question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct) VALUES (%d, %d, %s, %s, %d, %s, %.2f);',
                    $answerId,
                    $questionId,
                    sqlString((string) $canonical),
                    sqlString($norm),
                    $rarityScore,
                    sqlString($tier),
                    (float) $popularityPct
                );

                $seenAliases = [$norm => true];
                foreach ($aliases as $alias) {
                    $normAlias = AnswerNormalizer::normalize((string) $alias);
                    if ($normAlias === '' || isset($seenAliases[$normAlias])) {
                        continue;
                    }
                    $seenAliases[$normAlias] = true;
                    $lines[] = sprintf(
                        'INSERT INTO answer_aliases (accepted_answer_id, normalized_alias) VALUES (%d, %s);',
                        $answerId,
                        sqlString($normAlias)
                    );
                }
                $answerId++;
            }
            $questionId++;
        }
        $modeId++;
        $lines[] = '';
    }

    $lines[] = sprintf(
        'INSERT INTO game_modes (id, slug, name, description, topics, icon_key, sort_order) VALUES (%d, %s, %s, %s, %s, %s, 0);',
        $modeId,
        sqlString('mixed'),
        sqlString('Mixed Dive'),
        sqlString('All five topic banks shuffled into one daily-style dive.'),
        sqlString('Geography, General Knowledge, Movies, Sports and History'),
        sqlString('waves')
    );
    $lines[] = '';

    file_put_contents($path, implode("\n", $lines) . "\n");
}

function executeSchemaSql(PDO $serverPdo, string $schemaPath): void
{
    $sql = file_get_contents($schemaPath);
    if ($sql === false) {
        throw new RuntimeException("Could not read schema file: {$schemaPath}");
    }

    $statements = array_filter(
        array_map('trim', explode(';', $sql)),
        static fn(string $stmt): bool => $stmt !== ''
    );

    foreach ($statements as $statement) {
        $serverPdo->exec($statement);
    }
}

$args = $argv ?? [];
$reseed = in_array('--reseed', $args, true);
$resetAll = in_array('--reset-all', $args, true);
$exportOnly = in_array('--export-sql', $args, true);

$modes = getOutlierSeedData();
$seedSqlPath = __DIR__ . '/seed.sql';
writeSeedSql($seedSqlPath, $modes);

if ($exportOnly) {
    echo "Exported {$seedSqlPath}\n";
    exit(0);
}

$cfg = getDbConfig();
$serverPdo = getDbConnection(false);

if ($resetAll) {
    $serverPdo->exec("DROP DATABASE IF EXISTS `{$cfg['name']}`");
    echo "Dropped database {$cfg['name']}\n";
}

executeSchemaSql($serverPdo, __DIR__ . '/schema.sql');
$pdo = getDbConnection(true);

// Idempotent migration for existing databases: add AI cache columns if missing.
$colCheck = $pdo->query("SHOW COLUMNS FROM accepted_answers LIKE 'source'")->fetch();
if (!$colCheck) {
    $pdo->exec("ALTER TABLE accepted_answers ADD COLUMN source ENUM('seed', 'ai') NOT NULL DEFAULT 'seed' AFTER popularity_pct");
}
$reasonCheck = $pdo->query("SHOW COLUMNS FROM accepted_answers LIKE 'ai_reason'")->fetch();
if (!$reasonCheck) {
    $pdo->exec("ALTER TABLE accepted_answers ADD COLUMN ai_reason VARCHAR(220) NULL DEFAULT NULL AFTER source");
}

$existingModes = (int) $pdo->query('SELECT COUNT(*) FROM game_modes')->fetchColumn();

if ($existingModes > 0 && !$reseed && !$resetAll) {
    $qCount = (int) $pdo->query('SELECT COUNT(*) FROM questions')->fetchColumn();
    $aCount = (int) $pdo->query('SELECT COUNT(*) FROM accepted_answers')->fetchColumn();
    $alCount = (int) $pdo->query('SELECT COUNT(*) FROM answer_aliases')->fetchColumn();
    echo "Database ready (existing data kept): {$existingModes} modes, {$qCount} questions, {$aCount} accepted answers, {$alCount} aliases.\n";
    echo "Refreshed standalone seed file: {$seedSqlPath}\n";
    exit(0);
}

$pdo->exec('SET FOREIGN_KEY_CHECKS = 0');
if ($reseed) {
    $pdo->exec('TRUNCATE TABLE session_answers');
    $pdo->exec('TRUNCATE TABLE game_sessions');
}
$pdo->exec('TRUNCATE TABLE answer_aliases');
$pdo->exec('TRUNCATE TABLE accepted_answers');
$pdo->exec('TRUNCATE TABLE questions');
$pdo->exec('TRUNCATE TABLE game_modes');
$pdo->exec('SET FOREIGN_KEY_CHECKS = 1');

$insertMode = $pdo->prepare(
    'INSERT INTO game_modes (slug, name, description, topics, icon_key, sort_order)
     VALUES (:slug, :name, :description, :topics, :icon_key, :sort_order)'
);
$insertQuestion = $pdo->prepare(
    'INSERT INTO questions (mode_id, prompt, hint)
     VALUES (:mode_id, :prompt, :hint)'
);
$insertAnswer = $pdo->prepare(
    'INSERT INTO accepted_answers (question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct)
     VALUES (:question_id, :canonical, :normalized, :rarity_score, :rarity_tier, :popularity_pct)'
);
$insertAlias = $pdo->prepare(
    'INSERT INTO answer_aliases (accepted_answer_id, normalized_alias)
     VALUES (:answer_id, :alias)'
);

$modeCount = 0;
$questionCount = 0;
$answerCount = 0;
$aliasCount = 0;

$pdo->beginTransaction();
try {
    $insertMode->execute([
        ':slug' => 'mixed',
        ':name' => 'Mixed Dive',
        ':description' => 'All five topic banks shuffled into one daily-style dive.',
        ':topics' => 'Geography, General Knowledge, Movies, Sports and History',
        ':icon_key' => 'waves',
        ':sort_order' => 0,
    ]);
    $modeCount++;

    foreach ($modes as $mode) {
        $insertMode->execute([
            ':slug' => $mode['slug'],
            ':name' => $mode['name'],
            ':description' => $mode['description'],
            ':topics' => $mode['topics'],
            ':icon_key' => $mode['icon_key'],
            ':sort_order' => (int) $mode['sort_order'],
        ]);
        $modeId = (int) $pdo->lastInsertId();
        $modeCount++;

        foreach ($mode['questions'] as $question) {
            $insertQuestion->execute([
                ':mode_id' => $modeId,
                ':prompt' => $question['prompt'],
                ':hint' => $question['hint'] ?? '',
            ]);
            $questionId = (int) $pdo->lastInsertId();
            $questionCount++;

            $seenNorm = [];
            foreach ($question['answers'] as $ans) {
                [$canonical, $rarityScore, $popularityPct, $aliases] = $ans;
                $norm = AnswerNormalizer::normalize((string) $canonical);
                if ($norm === '' || isset($seenNorm[$norm])) {
                    continue;
                }
                $seenNorm[$norm] = true;
                $rarityScore = max(10, min(99, (int) $rarityScore));

                $insertAnswer->execute([
                    ':question_id' => $questionId,
                    ':canonical' => (string) $canonical,
                    ':normalized' => $norm,
                    ':rarity_score' => $rarityScore,
                    ':rarity_tier' => tierFromScore($rarityScore),
                    ':popularity_pct' => (float) $popularityPct,
                ]);
                $answerId = (int) $pdo->lastInsertId();
                $answerCount++;

                $seenAliases = [$norm => true];
                foreach ($aliases as $alias) {
                    $normAlias = AnswerNormalizer::normalize((string) $alias);
                    if ($normAlias === '' || isset($seenAliases[$normAlias])) {
                        continue;
                    }
                    $seenAliases[$normAlias] = true;
                    $insertAlias->execute([
                        ':answer_id' => $answerId,
                        ':alias' => $normAlias,
                    ]);
                    $aliasCount++;
                }
            }
        }
    }
    $pdo->commit();
} catch (Throwable $e) {
    $pdo->rollBack();
    fwrite(STDERR, 'Seed failed: ' . $e->getMessage() . "\n");
    exit(1);
}

echo "Seeded successfully: {$modeCount} modes, {$questionCount} questions, {$answerCount} accepted answers, {$aliasCount} aliases.\n";
echo "Wrote standalone SQL seed: {$seedSqlPath}\n";
