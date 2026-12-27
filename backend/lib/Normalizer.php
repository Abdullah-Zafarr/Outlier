<?php
declare(strict_types=1);

/**
 * Normalizes player answers and canonical seed answers with identical rules
 * so matching stays predictable across punctuation, accents, and articles.
 */
final class AnswerNormalizer
{
    /** @var array<string, string> */
    private const ACCENT_MAP = [
        'À' => 'A', 'Á' => 'A', 'Â' => 'A', 'Ã' => 'A', 'Ä' => 'A', 'Å' => 'A', 'Æ' => 'AE',
        'Ç' => 'C', 'È' => 'E', 'É' => 'E', 'Ê' => 'E', 'Ë' => 'E',
        'Ì' => 'I', 'Í' => 'I', 'Î' => 'I', 'Ï' => 'I', 'Ñ' => 'N',
        'Ò' => 'O', 'Ó' => 'O', 'Ô' => 'O', 'Õ' => 'O', 'Ö' => 'O', 'Ø' => 'O',
        'Ù' => 'U', 'Ú' => 'U', 'Û' => 'U', 'Ü' => 'U', 'Ý' => 'Y', 'ß' => 'ss',
        'à' => 'a', 'á' => 'a', 'â' => 'a', 'ã' => 'a', 'ä' => 'a', 'å' => 'a', 'æ' => 'ae',
        'ç' => 'c', 'è' => 'e', 'é' => 'e', 'ê' => 'e', 'ë' => 'e',
        'ì' => 'i', 'í' => 'i', 'î' => 'i', 'ï' => 'i', 'ñ' => 'n',
        'ò' => 'o', 'ó' => 'o', 'ô' => 'o', 'õ' => 'o', 'ö' => 'o', 'ø' => 'o',
        'ù' => 'u', 'ú' => 'u', 'û' => 'u', 'ü' => 'u', 'ý' => 'y', 'ÿ' => 'y',
        'ā' => 'a', 'ă' => 'a', 'ą' => 'a', 'ć' => 'c', 'č' => 'c', 'ď' => 'd', 'đ' => 'd',
        'ē' => 'e', 'ė' => 'e', 'ę' => 'e', 'ě' => 'e', 'ğ' => 'g', 'ī' => 'i', 'ı' => 'i',
        'ł' => 'l', 'ń' => 'n', 'ň' => 'n', 'ō' => 'o', 'ő' => 'o', 'ŕ' => 'r', 'ř' => 'r',
        'ś' => 's', 'ş' => 's', 'š' => 's', 'ţ' => 't', 'ť' => 't', 'ū' => 'u', 'ů' => 'u',
        'ű' => 'u', 'ź' => 'z', 'ż' => 'z', 'ž' => 'z',
        'Ā' => 'A', 'Ă' => 'A', 'Ą' => 'A', 'Ć' => 'C', 'Č' => 'C', 'Ď' => 'D', 'Đ' => 'D',
        'Ē' => 'E', 'Ė' => 'E', 'Ę' => 'E', 'Ě' => 'E', 'Ğ' => 'G', 'Ī' => 'I', 'İ' => 'I',
        'Ł' => 'L', 'Ń' => 'N', 'Ň' => 'N', 'Ō' => 'O', 'Ő' => 'O', 'Ŕ' => 'R', 'Ř' => 'R',
        'Ś' => 'S', 'Ş' => 'S', 'Š' => 'S', 'Ţ' => 'T', 'Ť' => 'T', 'Ū' => 'U', 'Ů' => 'U',
        'Ű' => 'U', 'Ź' => 'Z', 'Ż' => 'Z', 'Ž' => 'Z',
    ];

    public static function normalize(string $text): string
    {
        $text = trim($text);
        if ($text === '') {
            return '';
        }

        // Replace ampersand with "and" before stripping punctuation.
        $text = str_replace('&', ' and ', $text);
        $text = strtr($text, self::ACCENT_MAP);

        if (function_exists('iconv')) {
            $translit = @iconv('UTF-8', 'ASCII//TRANSLIT//IGNORE', $text);
            if ($translit !== false && $translit !== '') {
                $text = $translit;
            }
        }

        $text = mb_strtolower($text, 'UTF-8');

        // Turn hyphens and slashes into spaces so "Spider-Man" matches "Spider Man".
        $text = preg_replace('/[\-\/]+/', ' ', $text) ?? $text;
        // Drop apostrophes without splitting contractions/names ("O'Neal" -> "oneal").
        $text = str_replace(["'", "\u{2019}", "\u{2018}", '`'], '', $text);
        // Strip remaining non-alphanumeric characters except spaces.
        $text = preg_replace('/[^a-z0-9\s]+/', ' ', $text) ?? $text;
        // Collapse repeated spaces.
        $text = trim(preg_replace('/\s+/', ' ', $text) ?? $text);

        // Remove leading articles only when at least one word follows.
        if (preg_match('/^(?:the|a|an)\s+(.+)$/', $text, $matches) === 1) {
            $text = $matches[1];
        }

        return $text;
    }
}
