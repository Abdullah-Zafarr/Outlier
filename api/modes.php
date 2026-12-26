<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';
require_once __DIR__ . '/../backend/lib/ScoringEngine.php';

try {
    requireMethod('GET');
    $pdo = getDbConnection();
    $player = currentPlayer($pdo);

    $stmt = $pdo->query(
        'SELECT m.id, m.slug, m.name, m.description, m.topics, m.icon_key, m.sort_order,
                COUNT(q.id) AS question_count
         FROM game_modes m
         LEFT JOIN questions q ON q.mode_id = m.id
         GROUP BY m.id
         ORDER BY m.sort_order ASC, m.id ASC'
    );
    $modes = $stmt->fetchAll();

    $playerStatsByMode = [];
    if ($player !== null) {
        $statsStmt = $pdo->prepare(
            "SELECT mode_id, COUNT(*) AS rounds_played, MAX(total_score) AS best_score
             FROM game_sessions
             WHERE player_id = :pid AND status = 'completed'
             GROUP BY mode_id"
        );
        $statsStmt->execute([':pid' => $player['id']]);
        foreach ($statsStmt->fetchAll() as $row) {
            $playerStatsByMode[(int) $row['mode_id']] = [
                'rounds_played' => (int) $row['rounds_played'],
                'best_score' => (int) $row['best_score'],
            ];
        }
    }

    $result = [];
    foreach ($modes as $mode) {
        $modeId = (int) $mode['id'];
        $stats = $playerStatsByMode[$modeId] ?? ['rounds_played' => 0, 'best_score' => null];
        $result[] = [
            'id' => $modeId,
            'slug' => (string) $mode['slug'],
            'name' => (string) $mode['name'],
            'description' => (string) $mode['description'],
            'topics' => (string) $mode['topics'],
            'icon_key' => (string) $mode['icon_key'],
            'question_count' => (int) $mode['question_count'],
            'rounds_played' => $stats['rounds_played'],
            'best_score' => $stats['best_score'],
        ];
    }

    jsonResponse([
        'modes' => $result,
        'difficulties' => ScoringEngine::getPublicDifficultyList(),
        'questions_per_round' => ScoringEngine::QUESTIONS_PER_ROUND,
    ]);
} catch (Throwable $e) {
    handleApiException($e);
}
