<?php
declare(strict_types=1);

/**
 * Groq AI configuration for Outlier's Hybrid Rarity Judge.
 *
 * Priority:
 *  1. Environment variable OUTLIER_GROQ_API_KEY
 *  2. Local gitignored file config/ai.local.php
 *
 * If no key is configured, AI evaluation is safely disabled and Outlier
 * falls back to MySQL-only validation with zero errors.
 */
function getAiConfig(): array
{
    static $cached = null;
    if ($cached !== null) {
        return $cached;
    }

    $local = [];
    $localFile = __DIR__ . '/ai.local.php';
    if (is_file($localFile)) {
        $loaded = require $localFile;
        if (is_array($loaded)) {
            $local = $loaded;
        }
    }

    $envKey = getenv('OUTLIER_GROQ_API_KEY');
    $apiKey = ($envKey !== false && trim((string) $envKey) !== '')
        ? trim((string) $envKey)
        : trim((string) ($local['groq_api_key'] ?? ''));

    $envModel = getenv('OUTLIER_GROQ_MODEL');
    $model = ($envModel !== false && trim((string) $envModel) !== '')
        ? trim((string) $envModel)
        : trim((string) ($local['groq_model'] ?? 'openai/gpt-oss-20b'));

    $enabledFlag = array_key_exists('enabled', $local) ? (bool) $local['enabled'] : true;
    $timeoutSec = (float) ($local['timeout_sec'] ?? 3.5);
    $timeoutSec = max(1.0, min(10.0, $timeoutSec));

    $cached = [
        'enabled' => $enabledFlag && $apiKey !== '',
        'provider' => 'groq',
        'api_key' => $apiKey,
        'endpoint' => 'https://api.groq.com/openai/v1/chat/completions',
        'model' => $model !== '' ? $model : 'openai/gpt-oss-20b',
        'timeout_sec' => $timeoutSec,
    ];

    return $cached;
}
