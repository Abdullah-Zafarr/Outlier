<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';
require_once __DIR__ . '/../backend/lib/ScoringEngine.php';

function authorizeSessionAccess(array $session, ?array $player): bool
{
    $token = (string) $session['session_token'];
    $ownedTokens = $_SESSION['active_game_tokens'] ?? [];
    if (isset($ownedTokens[$token])) {
        return true;
    }
    if ($player !== null && $session['player_id'] !== null && (int) $session['player_id'] === $player['id']) {
        return true;
    }
    return false;
}

function fetchQuestionPayload(PDO $pdo, int $questionId, int $number, array $rules): array
{
    $stmt = $pdo->prepare(
        'SELECT id, prompt, hint
         FROM questions
         WHERE id = :id
         LIMIT 1'
    );
    $stmt->execute([':id' => $questionId]);
    $row = $stmt->fetch();
    if (!$row) {
        throw new RuntimeException('Question not found for session.');
    }

    return [
        'id' => (int) $row['id'],
        'number' => $number,
        'prompt' => (string) $row['prompt'],
        'hint' => (bool) $rules['show_hint'] ? (string) $row['hint'] : null,
        'time_limit_sec' => (int) $rules['time_limit_sec'],
    ];
}

function computeElapsedMs(?string $startedAt): int
{
    if ($startedAt === null || $startedAt === '') {
        return 0;
    }
    try {
        $tz = new DateTimeZone(date_default_timezone_get());
        $start = DateTimeImmutable::createFromFormat('Y-m-d H:i:s.u', $startedAt, $tz)
            ?: DateTimeImmutable::createFromFormat('Y-m-d H:i:s', $startedAt, $tz);
        if (!$start) {
            return 0;
        }
        $nowMicro = microtime(true);
        $startMicro = (float) $start->format('U.u');
        return max(0, (int) round(($nowMicro - $startMicro) * 1000));
    } catch (Throwable) {
        return 0;
    }
}

function nowMysqlMillis(): string
{
    $micro = microtime(true);
    $sec = (int) floor($micro);
    $ms = (int) floor(($micro - $sec) * 1000);
    return date('Y-m-d H:i:s', $sec) . '.' . str_pad((string) $ms, 3, '0', STR_PAD_LEFT);
}

try {
    $pdo = getDbConnection();
    $player = currentPlayer($pdo);
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');

    if ($method === 'GET') {
        $action = (string) ($_GET['action'] ?? '');
        if ($action === 'summary') {
            $token = trim((string) ($_GET['token'] ?? ''));
            if ($token === '') {
                jsonResponse(['error' => 'Missing session token.'], 400);
            }

            $stmt = $pdo->prepare(
                'SELECT gs.*, m.slug AS mode_slug, m.name AS mode_name, m.icon_key AS mode_icon,
                        p.username AS player_username, p.display_name AS player_display_name
                 FROM game_sessions gs
                 INNER JOIN game_modes m ON m.id = gs.mode_id
                 LEFT JOIN players p ON p.id = gs.player_id
                 WHERE gs.session_token = :token
                 LIMIT 1'
            );
            $stmt->execute([':token' => $token]);
            $session = $stmt->fetch();

            if (!$session) {
                jsonResponse(['error' => 'Round not found.'], 404);
            }

            $isPublicCompleted = ($session['status'] === 'completed' && $session['player_id'] !== null);
            if (!authorizeSessionAccess($session, $player) && !$isPublicCompleted) {
                jsonResponse(['error' => 'You do not have access to this round.'], 403);
            }

            $ansStmt = $pdo->prepare(
                'SELECT sa.*, q.prompt, aa.canonical_answer, aa.rarity_tier, aa.popularity_pct, aa.source, aa.ai_reason
                 FROM session_answers sa
                 INNER JOIN questions q ON q.id = sa.question_id
                 LEFT JOIN accepted_answers aa ON aa.id = sa.matched_answer_id
                 WHERE sa.session_id = :sid
                 ORDER BY sa.question_number ASC'
            );
            $ansStmt->execute([':sid' => (int) $session['id']]);
            $answerRows = $ansStmt->fetchAll();

            $rareByQuestion = [];
            $uniqueQuestionIds = array_values(array_unique(array_map(
                static fn (array $r): int => (int) $r['question_id'],
                $answerRows
            )));
            if (!empty($uniqueQuestionIds)) {
                $placeholders = implode(',', array_fill(0, count($uniqueQuestionIds), '?'));
                $rareStmt = $pdo->prepare(
                    "SELECT id, question_id, canonical_answer, rarity_score
                     FROM accepted_answers
                     WHERE question_id IN ($placeholders)
                     ORDER BY question_id ASC, rarity_score DESC, popularity_pct ASC"
                );
                $rareStmt->execute($uniqueQuestionIds);
                foreach ($rareStmt->fetchAll() as $rRow) {
                    $rareByQuestion[(int) $rRow['question_id']][] = $rRow;
                }
            }

            $breakdown = [];
            foreach ($answerRows as $row) {
                $qid = (int) $row['question_id'];
                $excludeId = $row['matched_answer_id'] !== null ? (int) $row['matched_answer_id'] : null;
                $rarest = [];
                foreach ($rareByQuestion[$qid] ?? [] as $cand) {
                    if ($excludeId !== null && (int) $cand['id'] === $excludeId) {
                        continue;
                    }
                    $rarest[] = [
                        'answer' => (string) $cand['canonical_answer'],
                        'rarity_score' => (int) $cand['rarity_score'],
                        'rarity_tier' => ScoringEngine::depthTierFromScore((int) $cand['rarity_score']),
                    ];
                    if (count($rarest) >= 2) {
                        break;
                    }
                }
                $breakdown[] = [
                    'question_number' => (int) $row['question_number'],
                    'prompt' => (string) $row['prompt'],
                    'submitted_text' => (string) $row['submitted_text'],
                    'matched_answer' => $row['canonical_answer'] !== null ? (string) $row['canonical_answer'] : null,
                    'status' => (string) $row['status'],
                    'base_rarity_score' => (int) $row['base_rarity_score'],
                    'difficulty_multiplier' => (float) $row['difficulty_multiplier'],
                    'points_awarded' => (int) $row['points_awarded'],
                    'rarity_tier' => $row['status'] === 'valid'
                        ? ScoringEngine::depthTierFromScore((int) $row['base_rarity_score'])
                        : null,
                    'popularity_pct' => $row['popularity_pct'] !== null ? (float) $row['popularity_pct'] : null,
                    'ai_evaluated' => ($row['source'] ?? 'seed') === 'ai',
                    'ai_reason' => $row['ai_reason'] !== null && trim((string) $row['ai_reason']) !== '' ? (string) $row['ai_reason'] : null,
                    'time_taken_ms' => (int) $row['time_taken_ms'],
                    'rarest_examples' => $rarest,
                ];
            }

            $isPersonalBest = false;
            if ($session['player_id'] !== null && $session['status'] === 'completed') {
                $bestStmt = $pdo->prepare(
                    "SELECT MAX(total_score) FROM game_sessions
                     WHERE player_id = :pid AND mode_id = :mid AND status = 'completed' AND id != :sid"
                );
                $bestStmt->execute([
                    ':pid' => (int) $session['player_id'],
                    ':mid' => (int) $session['mode_id'],
                    ':sid' => (int) $session['id'],
                ]);
                $prevBest = $bestStmt->fetchColumn();
                if ($prevBest === false || $prevBest === null || (int) $session['total_score'] > (int) $prevBest) {
                    $isPersonalBest = (int) $session['total_score'] > 0;
                }
            }

            $rules = ScoringEngine::getDifficultyConfig((string) $session['difficulty']);
            jsonResponse([
                'session_token' => (string) $session['session_token'],
                'status' => (string) $session['status'],
                'mode' => [
                    'slug' => (string) $session['mode_slug'],
                    'name' => (string) $session['mode_name'],
                    'icon_key' => (string) $session['mode_icon'],
                ],
                'difficulty' => (string) $session['difficulty'],
                'difficulty_label' => (string) $rules['label'],
                'multiplier' => (float) $rules['multiplier'],
                'total_questions' => (int) $session['total_questions'],
                'total_score' => (int) $session['total_score'],
                'valid_count' => (int) $session['valid_count'],
                'outlier_count' => (int) $session['outlier_count'],
                'is_guest' => $session['player_id'] === null,
                'player_name' => $session['player_display_name'] ?: ($session['guest_label'] ?: 'Guest'),
                'is_personal_best' => $isPersonalBest,
                'completed_at' => $session['completed_at'],
                'breakdown' => $breakdown,
            ]);
        }

        jsonResponse(['error' => 'Unknown action.'], 400);
    }

    requireMethod('POST');
    $body = getJsonBody();
    $action = (string) ($body['action'] ?? '');

    if ($action === 'start') {
        $modeSlug = trim((string) ($body['mode_slug'] ?? ''));
        $difficulty = trim((string) ($body['difficulty'] ?? 'medium'));

        if (!isset(ScoringEngine::DIFFICULTIES[$difficulty])) {
            jsonResponse(['error' => 'Choose Easy, Medium, or Hard difficulty.'], 422);
        }

        $modeStmt = $pdo->prepare('SELECT id, slug, name, description, icon_key FROM game_modes WHERE slug = :slug LIMIT 1');
        $modeStmt->execute([':slug' => $modeSlug]);
        $mode = $modeStmt->fetch();
        if (!$mode) {
            jsonResponse(['error' => 'Selected game mode was not found.'], 404);
        }

        $totalQuestions = ScoringEngine::QUESTIONS_PER_ROUND;
        if ($mode['slug'] === 'mixed') {
            $qStmt = $pdo->query('SELECT id FROM questions ORDER BY RAND() LIMIT ' . $totalQuestions);
            $questionIds = array_map('intval', $qStmt->fetchAll(PDO::FETCH_COLUMN));
        } else {
            $qStmt = $pdo->prepare(
                'SELECT id FROM questions WHERE mode_id = :mid ORDER BY RAND() LIMIT ' . $totalQuestions
            );
            $qStmt->execute([':mid' => (int) $mode['id']]);
            $questionIds = array_map('intval', $qStmt->fetchAll(PDO::FETCH_COLUMN));
        }

        if (count($questionIds) < $totalQuestions) {
            jsonResponse(['error' => 'This mode does not have enough questions seeded yet.'], 500);
        }

        $rules = ScoringEngine::getDifficultyConfig($difficulty);
        $token = generateUuidV4();
        $startedAt = nowMysqlMillis();

        $insert = $pdo->prepare(
            "INSERT INTO game_sessions (
                session_token, player_id, guest_label, mode_id, difficulty,
                total_questions, current_index, question_order_json, current_question_started_at, status
             ) VALUES (
                :token, :pid, :guest, :mid, :diff,
                :total_q, 0, :order_json, :started_at, 'in_progress'
             )"
        );
        $insert->execute([
            ':token' => $token,
            ':pid' => $player['id'] ?? null,
            ':guest' => $player === null ? 'Guest' : null,
            ':mid' => (int) $mode['id'],
            ':diff' => $difficulty,
            ':total_q' => $totalQuestions,
            ':order_json' => json_encode($questionIds),
            ':started_at' => $startedAt,
        ]);

        if (!isset($_SESSION['active_game_tokens']) || !is_array($_SESSION['active_game_tokens'])) {
            $_SESSION['active_game_tokens'] = [];
        }
        $_SESSION['active_game_tokens'][$token] = true;

        $firstQuestion = fetchQuestionPayload($pdo, $questionIds[0], 1, $rules);

        jsonResponse([
            'session_token' => $token,
            'mode' => [
                'slug' => (string) $mode['slug'],
                'name' => (string) $mode['name'],
                'icon_key' => (string) $mode['icon_key'],
            ],
            'difficulty' => $difficulty,
            'rules' => [
                'label' => (string) $rules['label'],
                'time_limit_sec' => (int) $rules['time_limit_sec'],
                'multiplier' => (float) $rules['multiplier'],
                'show_hint' => (bool) $rules['show_hint'],
                'typo_tolerance' => (bool) $rules['typo_tolerance'],
            ],
            'total_questions' => $totalQuestions,
            'current_index' => 0,
            'total_score' => 0,
            'ai_enabled' => AiRarityEvaluator::isConfigured(),
            'question' => $firstQuestion,
        ], 201);
    }

    if ($action === 'answer') {
        $token = trim((string) ($body['session_token'] ?? ''));
        $rawAnswer = mb_substr(trim((string) ($body['answer'] ?? '')), 0, 140, 'UTF-8');
        $timedOutClient = (bool) ($body['timed_out'] ?? false);
        $checkAutocorrect = (bool) ($body['check_autocorrect'] ?? false);

        if ($token === '') {
            jsonResponse(['error' => 'Missing session token.'], 400);
        }

        $pdo->beginTransaction();
        try {
            $stmt = $pdo->prepare('SELECT * FROM game_sessions WHERE session_token = :token FOR UPDATE');
            $stmt->execute([':token' => $token]);
            $session = $stmt->fetch();

            if (!$session) {
                $pdo->rollBack();
                jsonResponse(['error' => 'Game session not found.'], 404);
            }

            if (!authorizeSessionAccess($session, $player)) {
                $pdo->rollBack();
                jsonResponse(['error' => 'You do not own this game session.'], 403);
            }

            if ($session['status'] !== 'in_progress') {
                $pdo->rollBack();
                jsonResponse(['error' => 'This round is already finished.'], 409);
            }

            $questionOrder = json_decode((string) $session['question_order_json'], true);
            $currentIndex = (int) $session['current_index'];
            $totalQuestions = (int) $session['total_questions'];

            if (!is_array($questionOrder) || !isset($questionOrder[$currentIndex])) {
                $pdo->rollBack();
                jsonResponse(['error' => 'Round state is invalid.'], 409);
            }

            $questionId = (int) $questionOrder[$currentIndex];
            $questionNumber = $currentIndex + 1;
            $difficulty = (string) $session['difficulty'];
            $rules = ScoringEngine::getDifficultyConfig($difficulty);

            $limitMs = ((int) $rules['time_limit_sec']) * 1000;
            $elapsedMs = computeElapsedMs($session['current_question_started_at'] !== null ? (string) $session['current_question_started_at'] : null);
            $cappedElapsedMs = min($elapsedMs, $limitMs);
            $serverTimedOut = $elapsedMs > ($limitMs + ScoringEngine::NETWORK_GRACE_MS);

            // Single query checks duplicate question_number and collects previously matched answer IDs.
            $existingStmt = $pdo->prepare(
                'SELECT question_number, matched_answer_id FROM session_answers WHERE session_id = :sid'
            );
            $existingStmt->execute([':sid' => (int) $session['id']]);
            $usedAnswerIds = [];
            $alreadyAnswered = false;
            foreach ($existingStmt->fetchAll() as $existingRow) {
                if ((int) $existingRow['question_number'] === $questionNumber) {
                    $alreadyAnswered = true;
                    break;
                }
                if ($existingRow['matched_answer_id'] !== null) {
                    $usedAnswerIds[] = (int) $existingRow['matched_answer_id'];
                }
            }
            if ($alreadyAnswered) {
                $pdo->rollBack();
                jsonResponse(['error' => 'This question has already been answered.'], 409);
            }

            if ($timedOutClient || $serverTimedOut) {
                $evaluation = [
                    'status' => 'timeout',
                    'matched_answer_id' => null,
                    'matched_answer' => null,
                    'match_type' => 'timeout',
                    'typo_corrected' => false,
                    'base_rarity_score' => 0,
                    'common_halved' => false,
                    'difficulty_multiplier' => (float) $rules['multiplier'],
                    'points_awarded' => 0,
                    'rarity_tier' => null,
                    'popularity_pct' => null,
                    'rare_examples' => ScoringEngine::fetchRareExamples($pdo, $questionId, null, 3),
                ];
                $submittedStore = $timedOutClient && $rawAnswer === '' ? '' : $rawAnswer;
            } else {
                $evaluation = ScoringEngine::evaluateAnswer($pdo, $questionId, $rawAnswer, $difficulty, $usedAnswerIds);
                $submittedStore = $rawAnswer;

                if (
                    $checkAutocorrect
                    && $evaluation['status'] === 'valid'
                    && !empty($evaluation['typo_corrected'])
                    && $evaluation['matched_answer'] !== null
                    && mb_strtolower((string) $evaluation['matched_answer'], 'UTF-8') !== mb_strtolower($rawAnswer, 'UTF-8')
                ) {
                    $pdo->rollBack();
                    $remainingMs = max(0, $limitMs - $elapsedMs);
                    jsonResponse([
                        'autocorrect' => (string) $evaluation['matched_answer'],
                        'question_number' => $questionNumber,
                        'remaining_ms' => $remainingMs,
                    ]);
                }

                // Keep the prompt alive on invalid or duplicate answers while time remains.
                if ($evaluation['status'] !== 'valid') {
                    $pdo->rollBack();
                    $remainingMs = max(0, $limitMs - $elapsedMs);
                    jsonResponse([
                        'retry' => true,
                        'question_number' => $questionNumber,
                        'total_questions' => $totalQuestions,
                        'submitted_text' => $submittedStore,
                        'status' => $evaluation['status'],
                        'remaining_ms' => $remainingMs,
                        'message' => $evaluation['status'] === 'duplicate'
                            ? 'Already used earlier in this dive — try another!'
                            : 'Not recognized — try another answer!',
                    ]);
                }
            }

            $insertAns = $pdo->prepare(
                'INSERT INTO session_answers (
                    session_id, question_id, question_number, submitted_text, matched_answer_id,
                    status, base_rarity_score, difficulty_multiplier, points_awarded, time_taken_ms
                 ) VALUES (
                    :sid, :qid, :qnum, :sub_text, :matched_id,
                    :status, :base_score, :mult, :points, :time_ms
                 )'
            );
            $insertAns->execute([
                ':sid' => (int) $session['id'],
                ':qid' => $questionId,
                ':qnum' => $questionNumber,
                ':sub_text' => $submittedStore,
                ':matched_id' => $evaluation['matched_answer_id'],
                ':status' => $evaluation['status'],
                ':base_score' => (int) $evaluation['base_rarity_score'],
                ':mult' => (float) $evaluation['difficulty_multiplier'],
                ':points' => (int) $evaluation['points_awarded'],
                ':time_ms' => $cappedElapsedMs,
            ]);

            $newScore = (int) $session['total_score'] + (int) $evaluation['points_awarded'];
            $newValid = (int) $session['valid_count'] + ($evaluation['status'] === 'valid' ? 1 : 0);
            $newOutliers = (int) $session['outlier_count'] + (
                ($evaluation['status'] === 'valid' && $evaluation['rarity_tier'] === 'outlier') ? 1 : 0
            );
            $nextIndex = $currentIndex + 1;
            $isComplete = $nextIndex >= $totalQuestions;

            // Pause current_question_started_at until client calls action=next so players can read feedback.
            if ($isComplete) {
                $upd = $pdo->prepare(
                    "UPDATE game_sessions
                     SET total_score = :score, valid_count = :valid, outlier_count = :outliers,
                         current_index = :idx, current_question_started_at = NULL,
                         status = 'completed', completed_at = NOW()
                     WHERE id = :id"
                );
            } else {
                $upd = $pdo->prepare(
                    "UPDATE game_sessions
                     SET total_score = :score, valid_count = :valid, outlier_count = :outliers,
                         current_index = :idx, current_question_started_at = NULL
                     WHERE id = :id"
                );
            }
            $upd->execute([
                ':score' => $newScore,
                ':valid' => $newValid,
                ':outliers' => $newOutliers,
                ':idx' => $nextIndex,
                ':id' => (int) $session['id'],
            ]);

            $pdo->commit();

            jsonResponse([
                'question_number' => $questionNumber,
                'total_questions' => $totalQuestions,
                'submitted_text' => $submittedStore,
                'status' => $evaluation['status'],
                'matched_answer' => $evaluation['matched_answer'],
                'match_type' => $evaluation['match_type'],
                'typo_corrected' => (bool) $evaluation['typo_corrected'],
                'base_rarity_score' => (int) $evaluation['base_rarity_score'],
                'common_halved' => (bool) $evaluation['common_halved'],
                'difficulty_multiplier' => (float) $evaluation['difficulty_multiplier'],
                'points_awarded' => (int) $evaluation['points_awarded'],
                'rarity_tier' => $evaluation['rarity_tier'],
                'popularity_pct' => $evaluation['popularity_pct'],
                'ai_evaluated' => (bool) ($evaluation['ai_evaluated'] ?? false),
                'ai_reason' => $evaluation['ai_reason'] ?? null,
                'time_taken_ms' => $cappedElapsedMs,
                'rare_examples' => $evaluation['rare_examples'],
                'total_score' => $newScore,
                'valid_count' => $newValid,
                'outlier_count' => $newOutliers,
                'is_complete' => $isComplete,
                'server_timed_out' => $serverTimedOut && !$timedOutClient,
            ]);
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            throw $e;
        }
    }

    if ($action === 'suggest') {
        $token = trim((string) ($body['session_token'] ?? ''));
        $query = mb_substr(trim((string) ($body['query'] ?? '')), 0, 120, 'UTF-8');

        if ($token === '' || mb_strlen($query, 'UTF-8') < 4) {
            jsonResponse(['suggestions' => []]);
        }

        $stmt = $pdo->prepare('SELECT * FROM game_sessions WHERE session_token = :token LIMIT 1');
        $stmt->execute([':token' => $token]);
        $session = $stmt->fetch();

        if (!$session || !authorizeSessionAccess($session, $player) || $session['status'] !== 'in_progress') {
            jsonResponse(['suggestions' => []]);
        }

        $questionOrder = json_decode((string) $session['question_order_json'], true);
        $currentIndex = (int) $session['current_index'];
        if (!is_array($questionOrder) || !isset($questionOrder[$currentIndex])) {
            jsonResponse(['suggestions' => []]);
        }

        $suggestions = ScoringEngine::suggestAnswers($pdo, (int) $questionOrder[$currentIndex], $query, 2);
        jsonResponse(['suggestions' => $suggestions]);
    }

    if ($action === 'next') {
        $token = trim((string) ($body['session_token'] ?? ''));
        if ($token === '') {
            jsonResponse(['error' => 'Missing session token.'], 400);
        }

        $stmt = $pdo->prepare('SELECT * FROM game_sessions WHERE session_token = :token LIMIT 1');
        $stmt->execute([':token' => $token]);
        $session = $stmt->fetch();

        if (!$session) {
            jsonResponse(['error' => 'Game session not found.'], 404);
        }
        if (!authorizeSessionAccess($session, $player)) {
            jsonResponse(['error' => 'You do not own this game session.'], 403);
        }
        if ($session['status'] !== 'in_progress') {
            jsonResponse(['error' => 'This round is already finished.'], 409);
        }

        $questionOrder = json_decode((string) $session['question_order_json'], true);
        $currentIndex = (int) $session['current_index'];
        if (!is_array($questionOrder) || !isset($questionOrder[$currentIndex])) {
            jsonResponse(['error' => 'No next question available.'], 409);
        }

        // Start clock cleanly only if not already running for this question.
        if ($session['current_question_started_at'] === null) {
            $upd = $pdo->prepare('UPDATE game_sessions SET current_question_started_at = :started WHERE id = :id');
            $upd->execute([':started' => nowMysqlMillis(), ':id' => (int) $session['id']]);
        }

        $rules = ScoringEngine::getDifficultyConfig((string) $session['difficulty']);
        $questionPayload = fetchQuestionPayload($pdo, (int) $questionOrder[$currentIndex], $currentIndex + 1, $rules);

        jsonResponse([
            'session_token' => $token,
            'current_index' => $currentIndex,
            'total_questions' => (int) $session['total_questions'],
            'total_score' => (int) $session['total_score'],
            'question' => $questionPayload,
        ]);
    }

    jsonResponse(['error' => 'Unknown game action.'], 400);
} catch (Throwable $e) {
    handleApiException($e);
}
