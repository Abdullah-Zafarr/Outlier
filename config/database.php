<?php
declare(strict_types=1);

/**
 * Returns a shared PDO connection to the Outlier MySQL database.
 * Uses environment variables when present and XAMPP defaults otherwise.
 */
function getDbConfig(): array
{
    return [
        'host' => getenv('OUTLIER_DB_HOST') ?: '127.0.0.1',
        'port' => getenv('OUTLIER_DB_PORT') ?: '3306',
        'name' => getenv('OUTLIER_DB_NAME') ?: 'outlier_db',
        'user' => getenv('OUTLIER_DB_USER') ?: 'root',
        'pass' => getenv('OUTLIER_DB_PASS') !== false ? (string) getenv('OUTLIER_DB_PASS') : '',
    ];
}

function getDbConnection(bool $selectDatabase = true): PDO
{
    static $connections = [];
    $key = $selectDatabase ? 'db' : 'server';

    if (isset($connections[$key]) && $connections[$key] instanceof PDO) {
        return $connections[$key];
    }

    $cfg = getDbConfig();
    $dsn = sprintf(
        'mysql:host=%s;port=%s;%scharset=utf8mb4',
        $cfg['host'],
        $cfg['port'],
        $selectDatabase ? 'dbname=' . $cfg['name'] . ';' : ''
    );

    $pdo = new PDO($dsn, $cfg['user'], $cfg['pass'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    $connections[$key] = $pdo;
    return $pdo;
}
