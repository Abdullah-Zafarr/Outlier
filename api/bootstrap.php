<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';

if (session_status() === PHP_SESSION_NONE) {
    $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || (isset($_SERVER['SERVER_PORT']) && (int) $_SERVER['SERVER_PORT'] === 443)
        || (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && strtolower((string) $_SERVER['HTTP_X_FORWARDED_PROTO']) === 'https');

    $useDbSessions = getenv('VERCEL') === '1'
        || getenv('OUTLIER_DB_SESSIONS') === '1';

    if ($useDbSessions) {
        try {
            require_once __DIR__ . '/../backend/lib/DbSessionHandler.php';
            $handler = new DbSessionHandler(getDbConnection(true));
            session_set_save_handler($handler, true);
        } catch (Throwable $e) {
            error_log('[Outlier Session] Falling back to default session handler: ' . $e->getMessage());
        }
    }

    session_set_cookie_params([
        'lifetime' => 60 * 60 * 24 * 7,
        'path' => '/',
        'httponly' => true,
        'samesite' => 'Lax',
        'secure' => $isHttps,
    ]);
    session_name('OUTLIER_SESSID');
    session_start();
}

header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');
header('Cache-Control: no-store');

function jsonResponse(array $payload, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function getJsonBody(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return [];
    }
    $decoded = json_decode($raw, true);
    if (!is_array($decoded)) {
        jsonResponse(['error' => 'Invalid JSON request body.'], 400);
    }
    return $decoded;
}

function requireMethod(string ...$allowed): void
{
    $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
    if (!in_array($method, $allowed, true)) {
        header('Allow: ' . implode(', ', $allowed));
        jsonResponse(['error' => 'Method not allowed.'], 405);
    }
}

function currentPlayer(PDO $pdo): ?array
{
    $playerId = $_SESSION['player_id'] ?? null;
    if (!is_int($playerId) && !ctype_digit((string) $playerId)) {
        return null;
    }

    $stmt = $pdo->prepare(
        'SELECT id, username, display_name, created_at
         FROM players
         WHERE id = :id
         LIMIT 1'
    );
    $stmt->execute([':id' => (int) $playerId]);
    $row = $stmt->fetch();

    if (!$row) {
        unset($_SESSION['player_id']);
        return null;
    }

    return [
        'id' => (int) $row['id'],
        'username' => (string) $row['username'],
        'display_name' => (string) $row['display_name'],
        'created_at' => (string) $row['created_at'],
    ];
}

function generateUuidV4(): string
{
    $bytes = random_bytes(16);
    $bytes[6] = chr((ord($bytes[6]) & 0x0f) | 0x40);
    $bytes[8] = chr((ord($bytes[8]) & 0x3f) | 0x80);
    return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($bytes), 4));
}

function handleApiException(Throwable $e): never
{
    error_log('[Outlier API] ' . $e->getMessage());
    if ($e instanceof PDOException) {
        jsonResponse(['error' => 'Database error. Verify MySQL is running and setup.php has been run.'], 500);
    }
    jsonResponse(['error' => 'Unexpected server error.'], 500);
}
