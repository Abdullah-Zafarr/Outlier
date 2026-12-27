<?php
declare(strict_types=1);

/**
 * MySQL-backed PHP session handler for stateless serverless environments (e.g., Vercel).
 * Automatically creates the php_sessions table if it does not exist yet.
 */
final class DbSessionHandler implements SessionHandlerInterface
{
    private PDO $pdo;
    private bool $tableEnsured = false;

    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
    }

    private function ensureTable(): void
    {
        if ($this->tableEnsured) {
            return;
        }
        $this->pdo->exec(
            'CREATE TABLE IF NOT EXISTS php_sessions (
                id VARCHAR(128) NOT NULL,
                data MEDIUMTEXT NOT NULL,
                updated_at INT UNSIGNED NOT NULL,
                PRIMARY KEY (id),
                KEY idx_php_sessions_updated (updated_at)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci'
        );
        $this->tableEnsured = true;
    }

    public function open(string $path, string $name): bool
    {
        $this->ensureTable();
        return true;
    }

    public function close(): bool
    {
        return true;
    }

    public function read(string $id): string|false
    {
        $this->ensureTable();
        $stmt = $this->pdo->prepare('SELECT data FROM php_sessions WHERE id = :id LIMIT 1');
        $stmt->execute([':id' => $id]);
        $row = $stmt->fetch();
        return $row ? (string) $row['data'] : '';
    }

    public function write(string $id, string $data): bool
    {
        $this->ensureTable();
        $stmt = $this->pdo->prepare(
            'INSERT INTO php_sessions (id, data, updated_at)
             VALUES (:id, :data, :ts)
             ON DUPLICATE KEY UPDATE data = VALUES(data), updated_at = VALUES(updated_at)'
        );
        return $stmt->execute([
            ':id' => $id,
            ':data' => $data,
            ':ts' => time(),
        ]);
    }

    public function destroy(string $id): bool
    {
        $this->ensureTable();
        $stmt = $this->pdo->prepare('DELETE FROM php_sessions WHERE id = :id');
        return $stmt->execute([':id' => $id]);
    }

    public function gc(int $max_lifetime): int|false
    {
        $this->ensureTable();
        $stmt = $this->pdo->prepare('DELETE FROM php_sessions WHERE updated_at < :cutoff');
        $stmt->execute([':cutoff' => time() - $max_lifetime]);
        return $stmt->rowCount();
    }
}
