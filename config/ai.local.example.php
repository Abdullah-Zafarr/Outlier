<?php
declare(strict_types=1);

/**
 * Copy this file to config/ai.local.php (gitignored) and paste your free
 * Groq API key from https://console.groq.com/keys to enable AI rarity judging.
 */
return [
    'enabled' => true,
    'groq_api_key' => 'gsk_paste_your_groq_api_key_here',
    'groq_model' => 'openai/gpt-oss-20b',
    'timeout_sec' => 3.5,
];
