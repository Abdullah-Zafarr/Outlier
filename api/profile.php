<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';

try {
    requireMethod('GET');
    $pdo = getDbConnection();
    $view = trim((string) ($_GET['view'] ?? 'leaderboard'));

    if ($view === 'profile') {
        $player = currentPlayer($pdo);
        if ($player === null) {
            jsonResponse(['error' => 'Sign in to view saved stats and round history.'], 401);
        }

        $aggStmt = $pdo->prepare(
            "SELECT COUNT(*) AS games_played,
                    COALESCE(SUM(total_score), 0) AS total_points,
                    COALESCE(MAX(total_score), 0) AS best_score,
                    COALESCE(AVG(total_score), 0) AS avg_score,
                    COALESCE(SUM(valid_count), 0) AS total_valid,
                    COALESCE(SUM(total_questions), 0) AS total_asked,
                    COALESCE(SUM(outlier_count), 0) AS outliers_found
             FROM game_sessions
             WHERE player_id = :pid AND status = 'completed'"
        );
        $aggStmt->execute([':pid' => $player['id']]);
        $agg = $aggStmt->fetch() ?: [];

        $totalAsked = (int) ($agg['total_asked'] ?? 0);
        $totalValid = (int) ($agg['total_valid'] ?? 0);

        $modeStmt = $pdo->prepare(
            "SELECT m.slug, m.name, m.icon_key,
                    COUNT(gs.id) AS rounds_played,
                    COALESCE(MAX(gs.total_score), 0) AS best_score,
                    COALESCE(AVG(gs.total_score), 0) AS avg_score,
                    COALESCE(SUM(gs.outlier_count), 0) AS outliers_found
             FROM game_modes m
             LEFT JOIN game_sessions gs
               ON gs.mode_id = m.id AND gs.player_id = :pid AND gs.status = 'completed'
             GROUP BY m.id
             ORDER BY m.sort_order ASC"
        );
        $modeStmt->execute([':pid' => $player['id']]);
        $modeStats = [];
        foreach ($modeStmt->fetchAll() as $row) {
            $modeStats[] = [
                'slug' => (string) $row['slug'],
                'name' => (string) $row['name'],
                'icon_key' => (string) $row['icon_key'],
                'rounds_played' => (int) $row['rounds_played'],
                'best_score' => (int) $row['best_score'],
                'avg_score' => (int) round((float) $row['avg_score']),
                'outliers_found' => (int) $row['outliers_found'],
            ];
        }

        $histStmt = $pdo->prepare(
            "SELECT gs.session_token, gs.difficulty, gs.total_score, gs.valid_count,
                    gs.total_questions, gs.outlier_count, gs.completed_at,
                    m.name AS mode_name, m.slug AS mode_slug, m.icon_key AS mode_icon
             FROM game_sessions gs
             INNER JOIN game_modes m ON m.id = gs.mode_id
             WHERE gs.player_id = :pid AND gs.status = 'completed'
             ORDER BY gs.completed_at DESC, gs.id DESC
             LIMIT 15"
        );
        $histStmt->execute([':pid' => $player['id']]);
        $history = [];
        foreach ($histStmt->fetchAll() as $row) {
            $history[] = [
                'session_token' => (string) $row['session_token'],
                'mode_name' => (string) $row['mode_name'],
                'mode_slug' => (string) $row['mode_slug'],
                'mode_icon' => (string) $row['mode_icon'],
                'difficulty' => (string) $row['difficulty'],
                'total_score' => (int) $row['total_score'],
                'valid_count' => (int) $row['valid_count'],
                'total_questions' => (int) $row['total_questions'],
                'outlier_count' => (int) $row['outlier_count'],
                'completed_at' => (string) $row['completed_at'],
            ];
        }

        jsonResponse([
            'player' => $player,
            'stats' => [
                'games_played' => (int) ($agg['games_played'] ?? 0),
                'total_points' => (int) ($agg['total_points'] ?? 0),
                'best_score' => (int) ($agg['best_score'] ?? 0),
                'avg_score' => (int) round((float) ($agg['avg_score'] ?? 0)),
                'accuracy_pct' => $totalAsked > 0 ? round(($totalValid / $totalAsked) * 100, 1) : 0.0,
                'outliers_found' => (int) ($agg['outliers_found'] ?? 0),
            ],
            'by_mode' => $modeStats,
            'recent_rounds' => $history,
        ]);
    }

    if ($view === 'leaderboard') {
        $modeSlug = trim((string) ($_GET['mode'] ?? 'all'));
        $params = [];
        $whereMode = '';

        if ($modeSlug !== '' && $modeSlug !== 'all') {
            $whereMode = ' AND m.slug = :mode_slug';
            $params[':mode_slug'] = $modeSlug;
        }

        $sql = "SELECT gs.session_token, gs.difficulty, gs.total_score, gs.valid_count,
                       gs.total_questions, gs.outlier_count, gs.completed_at,
                       m.name AS mode_name, m.slug AS mode_slug,
                       p.username, p.display_name,
                       (SELECT COALESCE(SUM(sa.time_taken_ms), 0)
                        FROM session_answers sa
                        WHERE sa.session_id = gs.id) AS total_time_ms
                FROM game_sessions gs
                INNER JOIN game_modes m ON m.id = gs.mode_id
                INNER JOIN players p ON p.id = gs.player_id
                WHERE gs.status = 'completed' {$whereMode}
                ORDER BY gs.total_score DESC, gs.outlier_count DESC, total_time_ms ASC, gs.completed_at ASC
                LIMIT 15";

        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);

        $entries = [];
        $rank = 1;
        foreach ($stmt->fetchAll() as $row) {
            $entries[] = [
                'rank' => $rank++,
                'session_token' => (string) $row['session_token'],
                'display_name' => (string) $row['display_name'],
                'username' => (string) $row['username'],
                'mode_name' => (string) $row['mode_name'],
                'mode_slug' => (string) $row['mode_slug'],
                'difficulty' => (string) $row['difficulty'],
                'total_score' => (int) $row['total_score'],
                'valid_count' => (int) $row['valid_count'],
                'total_questions' => (int) $row['total_questions'],
                'outlier_count' => (int) $row['outlier_count'],
                'total_time_ms' => (int) $row['total_time_ms'],
                'completed_at' => (string) $row['completed_at'],
            ];
        }

        jsonResponse([
            'mode' => $modeSlug === '' ? 'all' : $modeSlug,
            'entries' => $entries,
        ]);
    }

    jsonResponse(['error' => 'Unknown profile view.'], 400);
} catch (Throwable $e) {
    handleApiException($e);
}
