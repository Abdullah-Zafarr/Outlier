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
    private ?string $loadedId = null;
    private ?string $loadedData = null;

    public function __construct(PDO $pdo)
    {
        $this->pdo = $pdo;
    }

    private function isMissingTableError(PDOException $e): bool
    {
        return $e->getCode() === '42S02' || str_contains($e->getMessage(), '42S02');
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
        return true;
    }

    public function close(): bool
    {
        return true;
    }

    public function read(string $id): string|false
    {
        $cookieName = session_name();
        if (empty($_COOKIE[$cookieName]) || $_COOKIE[$cookieName] !== $id) {
            $this->loadedId = $id;
            $this->loadedData = '';
            return '';
        }

        try {
            $stmt = $this->pdo->prepare('SELECT data FROM php_sessions WHERE id = :id LIMIT 1');
            $stmt->execute([':id' => $id]);
            $row = $stmt->fetch();
        } catch (PDOException $e) {
            if (!$this->isMissingTableError($e)) {
                throw $e;
            }
            $this->ensureTable();
            $stmt = $this->pdo->prepare('SELECT data FROM php_sessions WHERE id = :id LIMIT 1');
            $stmt->execute([':id' => $id]);
            $row = $stmt->fetch();
        }

        $data = $row ? (string) $row['data'] : '';
        $this->loadedId = $id;
        $this->loadedData = $data;
        return $data;
    }

    public function write(string $id, string $data): bool
    {
        if ($data === '' && ($this->loadedData === null || $this->loadedData === '')) {
            return true;
        }
        if ($id === $this->loadedId && $data === $this->loadedData) {
            return true;
        }

        $params = [
            ':id' => $id,
            ':data' => $data,
            ':ts' => time(),
        ];
        $sql = 'INSERT INTO php_sessions (id, data, updated_at)
                VALUES (:id, :data, :ts)
                ON DUPLICATE KEY UPDATE data = VALUES(data), updated_at = VALUES(updated_at)';

        try {
            $stmt = $this->pdo->prepare($sql);
            $ok = $stmt->execute($params);
        } catch (PDOException $e) {
            if (!$this->isMissingTableError($e)) {
                throw $e;
            }
            $this->ensureTable();
            $stmt = $this->pdo->prepare($sql);
            $ok = $stmt->execute($params);
        }

        if ($ok) {
            $this->loadedId = $id;
            $this->loadedData = $data;
        }
        return $ok;
    }

    public function destroy(string $id): bool
    {
        $this->loadedId = null;
        $this->loadedData = null;
        try {
            $stmt = $this->pdo->prepare('DELETE FROM php_sessions WHERE id = :id');
            return $stmt->execute([':id' => $id]);
        } catch (PDOException $e) {
            if ($this->isMissingTableError($e)) {
                return true;
            }
            throw $e;
        }
    }

    public function gc(int $max_lifetime): int|false
    {
        try {
            $stmt = $this->pdo->prepare('DELETE FROM php_sessions WHERE updated_at < :cutoff');
            $stmt->execute([':cutoff' => time() - $max_lifetime]);
            return $stmt->rowCount();
        } catch (PDOException $e) {
            if ($this->isMissingTableError($e)) {
                return 0;
            }
            throw $e;
        }
    }
}
