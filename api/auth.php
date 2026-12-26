<?php
declare(strict_types=1);

require_once __DIR__ . '/bootstrap.php';

try {
    $pdo = getDbConnection();
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');

    if ($method === 'GET') {
        $player = currentPlayer($pdo);
        jsonResponse([
            'authenticated' => $player !== null,
            'player' => $player,
        ]);
    }

    requireMethod('POST');
    $body = getJsonBody();
    $action = (string) ($body['action'] ?? '');

    if ($action === 'register') {
        $username = strtolower(trim((string) ($body['username'] ?? '')));
        $displayName = trim((string) ($body['display_name'] ?? ''));
        $password = (string) ($body['password'] ?? '');

        if (preg_match('/^[a-z0-9_]{3,24}$/', $username) !== 1) {
            jsonResponse([
                'error' => 'Username must be 3 to 24 characters using letters, numbers, or underscores.',
            ], 422);
        }

        if ($displayName === '') {
            $displayName = $username;
        }
        $displayLen = mb_strlen($displayName, 'UTF-8');
        if ($displayLen < 2 || $displayLen > 40) {
            jsonResponse([
                'error' => 'Display name must be between 2 and 40 characters.',
            ], 422);
        }

        if (strlen($password) < 6 || strlen($password) > 128) {
            jsonResponse([
                'error' => 'Password must be at least 6 characters.',
            ], 422);
        }

        $check = $pdo->prepare('SELECT id FROM players WHERE username = :u LIMIT 1');
        $check->execute([':u' => $username]);
        if ($check->fetch()) {
            jsonResponse(['error' => 'That username is already taken.'], 409);
        }

        $hash = password_hash($password, PASSWORD_DEFAULT);
        $insert = $pdo->prepare(
            'INSERT INTO players (username, display_name, password_hash)
             VALUES (:u, :d, :p)'
        );
        $insert->execute([
            ':u' => $username,
            ':d' => $displayName,
            ':p' => $hash,
        ]);

        $playerId = (int) $pdo->lastInsertId();
        session_regenerate_id(true);
        $_SESSION['player_id'] = $playerId;

        jsonResponse([
            'authenticated' => true,
            'player' => [
                'id' => $playerId,
                'username' => $username,
                'display_name' => $displayName,
            ],
        ], 201);
    }

    if ($action === 'login') {
        $username = strtolower(trim((string) ($body['username'] ?? '')));
        $password = (string) ($body['password'] ?? '');

        if ($username === '' || $password === '') {
            jsonResponse(['error' => 'Enter both username and password.'], 422);
        }

        $stmt = $pdo->prepare(
            'SELECT id, username, display_name, password_hash, created_at
             FROM players
             WHERE username = :u
             LIMIT 1'
        );
        $stmt->execute([':u' => $username]);
        $row = $stmt->fetch();

        if (!$row || !password_verify($password, (string) $row['password_hash'])) {
            jsonResponse(['error' => 'Invalid username or password.'], 401);
        }

        session_regenerate_id(true);
        $_SESSION['player_id'] = (int) $row['id'];

        jsonResponse([
            'authenticated' => true,
            'player' => [
                'id' => (int) $row['id'],
                'username' => (string) $row['username'],
                'display_name' => (string) $row['display_name'],
                'created_at' => (string) $row['created_at'],
            ],
        ]);
    }

    if ($action === 'logout') {
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(
                session_name(),
                '',
                time() - 42000,
                $params['path'],
                $params['domain'],
                (bool) $params['secure'],
                (bool) $params['httponly']
            );
        }
        session_destroy();
        jsonResponse(['authenticated' => false, 'player' => null]);
    }

    jsonResponse(['error' => 'Unknown auth action.'], 400);
} catch (Throwable $e) {
    handleApiException($e);
}
