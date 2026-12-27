<?php
declare(strict_types=1);

/**
 * Returns a shared PDO connection to the Outlier MySQL database.
 * Uses environment variables when present (e.g., TiDB Cloud on Vercel)
 * and XAMPP local defaults otherwise.
 */
function getDbConfig(): array
{
    $host = getenv('OUTLIER_DB_HOST') ?: '127.0.0.1';
    $isLocal = in_array(strtolower($host), ['127.0.0.1', 'localhost', '::1'], true);
    $sslEnv = getenv('OUTLIER_DB_SSL');
    $useSsl = $sslEnv !== false
        ? in_array(strtolower(trim((string) $sslEnv)), ['1', 'true', 'yes', 'on'], true)
        : !$isLocal;

    return [
        'host' => $host,
        'port' => getenv('OUTLIER_DB_PORT') ?: '3306',
        'name' => getenv('OUTLIER_DB_NAME') ?: 'outlier_db',
        'user' => getenv('OUTLIER_DB_USER') ?: 'root',
        'pass' => getenv('OUTLIER_DB_PASS') !== false ? (string) getenv('OUTLIER_DB_PASS') : '',
        'ssl' => $useSsl,
        'ssl_ca' => getenv('OUTLIER_DB_SSL_CA') ?: '',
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

    $options = [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ];

    if (!empty($cfg['ssl']) && defined('PDO::MYSQL_ATTR_SSL_CA')) {
        $caCandidates = array_filter([
            (string) $cfg['ssl_ca'],
            '/etc/ssl/certs/ca-certificates.crt',
            '/etc/pki/tls/certs/ca-bundle.crt',
            'C:/xampp/apache/bin/curl-ca-bundle.crt',
        ]);
        foreach ($caCandidates as $caPath) {
            if (is_file($caPath)) {
                $options[PDO::MYSQL_ATTR_SSL_CA] = $caPath;
                break;
            }
        }
        if (defined('PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT')) {
            $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = !empty($options[PDO::MYSQL_ATTR_SSL_CA]);
        }
    }

    $pdo = new PDO($dsn, $cfg['user'], $cfg['pass'], $options);

    $connections[$key] = $pdo;
    return $pdo;
}
