<?php
declare(strict_types=1);

require_once __DIR__ . '/Normalizer.php';
require_once __DIR__ . '/AiRarityEvaluator.php';

/**
 * Validates open-ended player answers against MySQL accepted answers and aliases,
 * performs Damerau-Levenshtein + phonetic + space-collapsed spell correction across
 * difficulties, and exposes anti-spoiler spelling suggestions.
 */
final class ScoringEngine
{
    public const QUESTIONS_PER_ROUND = 5;
    public const NETWORK_GRACE_MS = 1500;

    /** Generic trailing words excluded from single-word final-token surname matching. */
    private const GENERIC_TRAILING_TOKENS = [
        'river', 'city', 'empire', 'island', 'islands', 'tower', 'kingdom', 'republic',
        'united', 'state', 'states', 'great', 'north', 'south', 'east', 'west', 'sea',
        'ocean', 'war', 'king', 'queen', 'new', 'part', 'fc', 'ac', 'gp', 'ii', 'iii',
        'iv', 'jr', 'sr', 'club', 'team', 'park', 'lake', 'mount', 'street', 'square',
        'palace', 'temple', 'castle', 'bridge', 'wall', 'gate', 'land', 'movie', 'film',
        'story', 'man', 'men', 'boy', 'girl', 'room', 'life', 'dead', 'dark', 'moon',
        'sun', 'star', 'gland', 'bone', 'body', 'china', 'india', 'greece', 'rome',
        'egypt', 'world', 'dollar', 'pound', 'franc', 'peso', 'dinar', 'rupee',
    ];

    /** @var array<string, array<string, int|float|bool|string>> */
    public const DIFFICULTIES = [
        'easy' => [
            'key' => 'easy',
            'label' => 'Easy',
            'time_limit_sec' => 25,
            'multiplier' => 1.0,
            'show_hint' => true,
            'typo_tolerance' => true,
            'common_penalty' => 1.0,
            'description' => '25s timer, category hint, smart spell-check, 1.0x points.',
        ],
        'medium' => [
            'key' => 'medium',
            'label' => 'Medium',
            'time_limit_sec' => 18,
            'multiplier' => 1.25,
            'show_hint' => false,
            'typo_tolerance' => true,
            'common_penalty' => 1.0,
            'description' => '18s timer, no hints, smart spell-check, 1.25x points.',
        ],
        'hard' => [
            'key' => 'hard',
            'label' => 'Hard',
            'time_limit_sec' => 12,
            'multiplier' => 1.5,
            'show_hint' => false,
            'typo_tolerance' => true,
            'common_penalty' => 0.5,
            'description' => '12s timer, common answers halved, smart spell-check, 1.5x points.',
        ],
    ];

    public static function getDifficultyConfig(string $difficulty): array
    {
        if (!isset(self::DIFFICULTIES[$difficulty])) {
            throw new InvalidArgumentException('Invalid difficulty level.');
        }
        return self::DIFFICULTIES[$difficulty];
    }

    public static function getPublicDifficultyList(): array
    {
        $list = [];
        foreach (self::DIFFICULTIES as $cfg) {
            $list[] = [
                'key' => $cfg['key'],
                'label' => $cfg['label'],
                'time_limit_sec' => $cfg['time_limit_sec'],
                'multiplier' => $cfg['multiplier'],
                'show_hint' => $cfg['show_hint'],
                'typo_tolerance' => $cfg['typo_tolerance'],
                'description' => $cfg['description'],
            ];
        }
        return $list;
    }

    private static function dbRarityTierFromScore(int $score): string
    {
        if ($score >= 85) {
            return 'outlier';
        }
        if ($score >= 65) {
            return 'rare';
        }
        if ($score >= 38) {
            return 'uncommon';
        }
        return 'common';
    }

    /**
     * Caches a Groq AI-verified answer into MySQL accepted_answers (self-learning cache)
     * so future players get instant ~5ms MySQL matching with zero repeat API calls.
     */
    private static function cacheAiAnswer(
        PDO $pdo,
        int $questionId,
        string $normalizedInput,
        array $aiResult
    ): ?array {
        $canonical = (string) $aiResult['canonical_answer'];
        $normCanonical = AnswerNormalizer::normalize($canonical);
        if ($normCanonical === '') {
            $normCanonical = $normalizedInput;
        }
        if ($normCanonical === '') {
            return null;
        }

        // Check if canonical answer already exists in MySQL (e.g., player gave an unseeded alias/synonym).
        $existStmt = $pdo->prepare(
            'SELECT id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct, source, ai_reason
             FROM accepted_answers
             WHERE question_id = :qid AND normalized_answer = :norm
             LIMIT 1'
        );
        $existStmt->execute([':qid' => $questionId, ':norm' => $normCanonical]);
        $existing = $existStmt->fetch() ?: null;

        if ($existing !== null) {
            $answerId = (int) $existing['id'];
            if ($normalizedInput !== '' && $normalizedInput !== $normCanonical) {
                $alCheck = $pdo->prepare(
                    'SELECT id FROM answer_aliases WHERE accepted_answer_id = :aid AND normalized_alias = :norm LIMIT 1'
                );
                $alCheck->execute([':aid' => $answerId, ':norm' => $normalizedInput]);
                if (!$alCheck->fetch()) {
                    $alIns = $pdo->prepare(
                        'INSERT INTO answer_aliases (accepted_answer_id, normalized_alias) VALUES (:aid, :norm)'
                    );
                    $alIns->execute([':aid' => $answerId, ':norm' => $normalizedInput]);
                }
            }
            return $existing;
        }

        $rarityScore = max(10, min(99, (int) $aiResult['rarity_score']));
        $popularityPct = max(0.1, min(95.0, (float) $aiResult['popularity_pct']));
        $dbTier = self::dbRarityTierFromScore($rarityScore);
        $reason = (string) ($aiResult['reason'] ?? '');

        $ins = $pdo->prepare(
            "INSERT INTO accepted_answers (
                question_id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct, source, ai_reason
             ) VALUES (
                :qid, :canon, :norm, :score, :tier, :pop, 'ai', :reason
             )"
        );
        $ins->execute([
            ':qid' => $questionId,
            ':canon' => $canonical,
            ':norm' => $normCanonical,
            ':score' => $rarityScore,
            ':tier' => $dbTier,
            ':pop' => $popularityPct,
            ':reason' => $reason !== '' ? $reason : null,
        ]);

        $newId = (int) $pdo->lastInsertId();

        if ($normalizedInput !== '' && $normalizedInput !== $normCanonical) {
            $alIns = $pdo->prepare(
                'INSERT INTO answer_aliases (accepted_answer_id, normalized_alias) VALUES (:aid, :norm)'
            );
            $alIns->execute([':aid' => $newId, ':norm' => $normalizedInput]);
        }

        return [
            'id' => $newId,
            'canonical_answer' => $canonical,
            'normalized_answer' => $normCanonical,
            'rarity_score' => $rarityScore,
            'rarity_tier' => $dbTier,
            'popularity_pct' => $popularityPct,
            'source' => 'ai',
            'ai_reason' => $reason !== '' ? $reason : null,
        ];
    }

    /**
     * Maps a 10-99 base rarity score onto the six Krillion ocean depth tiers.
     */
    public static function depthTierFromScore(int $score): string
    {
        if ($score >= 85) {
            return 'outlier';
        }
        if ($score >= 70) {
            return 'deep_cut';
        }
        if ($score >= 55) {
            return 'rare';
        }
        if ($score >= 38) {
            return 'schooler';
        }
        if ($score >= 23) {
            return 'too_clever';
        }
        return 'plankton';
    }

    /**
     * Optimal String Alignment (restricted Damerau-Levenshtein) distance.
     * Counts adjacent transpositions ("ei" <-> "ie") as 1 edit instead of 2.
     */
    public static function damerauLevenshtein(string $a, string $b): int
    {
        $lenA = strlen($a);
        $lenB = strlen($b);

        if ($a === $b) {
            return 0;
        }
        if ($lenA === 0) {
            return $lenB;
        }
        if ($lenB === 0) {
            return $lenA;
        }

        $d = [];
        for ($i = 0; $i <= $lenA; $i++) {
            $d[$i][0] = $i;
        }
        for ($j = 0; $j <= $lenB; $j++) {
            $d[0][$j] = $j;
        }

        for ($i = 1; $i <= $lenA; $i++) {
            for ($j = 1; $j <= $lenB; $j++) {
                $cost = ($a[$i - 1] === $b[$j - 1]) ? 0 : 1;
                $best = min(
                    $d[$i - 1][$j] + 1,          // deletion
                    $d[$i][$j - 1] + 1,          // insertion
                    $d[$i - 1][$j - 1] + $cost   // substitution
                );
                if (
                    $i > 1 && $j > 1
                    && $a[$i - 1] === $b[$j - 2]
                    && $a[$i - 2] === $b[$j - 1]
                ) {
                    $best = min($best, $d[$i - 2][$j - 2] + 1); // transposition
                }
                $d[$i][$j] = $best;
            }
        }

        return $d[$lenA][$lenB];
    }

    /**
     * Evaluates a submitted answer against accepted answers and aliases for one question.
     *
     * @param int[] $usedAnswerIds Accepted answer IDs already used in this session.
     */
    public static function evaluateAnswer(
        PDO $pdo,
        int $questionId,
        string $rawAnswer,
        string $difficulty,
        array $usedAnswerIds = []
    ): array {
        $rules = self::getDifficultyConfig($difficulty);
        $normalizedInput = AnswerNormalizer::normalize($rawAnswer);

        if ($normalizedInput === '') {
            return [
                'status' => 'invalid',
                'matched_answer_id' => null,
                'matched_answer' => null,
                'match_type' => 'empty',
                'typo_corrected' => false,
                'base_rarity_score' => 0,
                'common_halved' => false,
                'difficulty_multiplier' => (float) $rules['multiplier'],
                'points_awarded' => 0,
                'rarity_tier' => null,
                'popularity_pct' => null,
                'rare_examples' => self::fetchRareExamples($pdo, $questionId, null, 3),
            ];
        }

        // Step 1: exact normalized canonical match.
        $exactStmt = $pdo->prepare(
            'SELECT id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct, source, ai_reason
             FROM accepted_answers
             WHERE question_id = :qid AND normalized_answer = :norm
             LIMIT 1'
        );
        $exactStmt->execute([':qid' => $questionId, ':norm' => $normalizedInput]);
        $match = $exactStmt->fetch() ?: null;
        $matchType = 'exact';

        // Step 2: exact normalized alias match.
        if ($match === null) {
            $aliasStmt = $pdo->prepare(
                'SELECT aa.id, aa.canonical_answer, aa.normalized_answer, aa.rarity_score, aa.rarity_tier, aa.popularity_pct, aa.source, aa.ai_reason
                 FROM answer_aliases al
                 INNER JOIN accepted_answers aa ON aa.id = al.accepted_answer_id
                 WHERE aa.question_id = :qid AND al.normalized_alias = :norm
                 LIMIT 1'
            );
            $aliasStmt->execute([':qid' => $questionId, ':norm' => $normalizedInput]);
            $match = $aliasStmt->fetch() ?: null;
            if ($match !== null) {
                $matchType = 'alias';
            }
        }

        // Step 3: Damerau-Levenshtein + phonetic + space-collapsed + surname spell correction.
        if ($match === null && (bool) $rules['typo_tolerance']) {
            $spellMatches = self::findSpellMatches($pdo, $questionId, $normalizedInput, 1, false);
            if (!empty($spellMatches)) {
                $best = $spellMatches[0];
                $match = $best['row'];
                $matchType = $best['exact_collapsed'] ? 'alias' : 'typo';
            }
        }

        // Step 4: Hybrid Groq AI Rarity Judge for unseen plausible answers (+ self-learning MySQL cache).
        if ($match === null && AiRarityEvaluator::isConfigured()) {
            $aiResult = AiRarityEvaluator::evaluate($pdo, $questionId, $rawAnswer);
            if ($aiResult !== null && $aiResult['is_valid'] === true) {
                $cached = self::cacheAiAnswer($pdo, $questionId, $normalizedInput, $aiResult);
                if ($cached !== null) {
                    $match = $cached;
                    $matchType = 'ai';
                }
            }
        }

        if ($match === null) {
            return [
                'status' => 'invalid',
                'matched_answer_id' => null,
                'matched_answer' => null,
                'match_type' => 'none',
                'typo_corrected' => false,
                'base_rarity_score' => 0,
                'common_halved' => false,
                'difficulty_multiplier' => (float) $rules['multiplier'],
                'points_awarded' => 0,
                'rarity_tier' => null,
                'popularity_pct' => null,
                'ai_evaluated' => false,
                'ai_reason' => null,
                'rare_examples' => self::fetchRareExamples($pdo, $questionId, null, 3),
            ];
        }

        $answerId = (int) $match['id'];
        $baseRarity = (int) $match['rarity_score'];
        $multiplier = (float) $rules['multiplier'];
        $rareExamples = self::fetchRareExamples($pdo, $questionId, $answerId, 3);
        $isAiEvaluated = ($matchType === 'ai') || (($match['source'] ?? 'seed') === 'ai');
        $aiReason = isset($match['ai_reason']) && trim((string) $match['ai_reason']) !== ''
            ? (string) $match['ai_reason']
            : null;

        // Duplicate check across the current round.
        if (in_array($answerId, $usedAnswerIds, true)) {
            return [
                'status' => 'duplicate',
                'matched_answer_id' => $answerId,
                'matched_answer' => (string) $match['canonical_answer'],
                'match_type' => $matchType,
                'typo_corrected' => $matchType === 'typo',
                'base_rarity_score' => $baseRarity,
                'common_halved' => false,
                'difficulty_multiplier' => $multiplier,
                'points_awarded' => 0,
                'rarity_tier' => self::depthTierFromScore($baseRarity),
                'popularity_pct' => (float) $match['popularity_pct'],
                'ai_evaluated' => $isAiEvaluated,
                'ai_reason' => $aiReason,
                'rare_examples' => $rareExamples,
            ];
        }

        // Apply Hard-mode penalty on common answers (< 40 rarity score).
        $commonHalved = false;
        $effectiveBase = (float) $baseRarity;
        if ($difficulty === 'hard' && $baseRarity < 40) {
            $effectiveBase *= (float) $rules['common_penalty'];
            $commonHalved = true;
        }

        $points = (int) round($effectiveBase * $multiplier);

        return [
            'status' => 'valid',
            'matched_answer_id' => $answerId,
            'matched_answer' => (string) $match['canonical_answer'],
            'match_type' => $matchType,
            'typo_corrected' => $matchType === 'typo',
            'base_rarity_score' => $baseRarity,
            'common_halved' => $commonHalved,
            'difficulty_multiplier' => $multiplier,
            'points_awarded' => $points,
            'rarity_tier' => self::depthTierFromScore($baseRarity),
            'popularity_pct' => (float) $match['popularity_pct'],
            'ai_evaluated' => $isAiEvaluated,
            'ai_reason' => $aiReason,
            'rare_examples' => $rareExamples,
        ];
    }

    /**
     * Returns strict spell-correction matches only (no prefix completion/spoilers).
     *
     * @return array<int, string>
     */
    public static function suggestAnswers(PDO $pdo, int $questionId, string $rawQuery, int $limit = 2): array
    {
        $normalized = AnswerNormalizer::normalize($rawQuery);
        if (strlen($normalized) < 4) {
            return [];
        }

        $matches = self::findSpellMatches($pdo, $questionId, $normalized, max(1, min(2, $limit)), false);
        $out = [];
        foreach ($matches as $item) {
            $out[] = (string) $item['row']['canonical_answer'];
        }
        return $out;
    }

    /**
     * Finds ranked spelling matches for a normalized query on one question.
     *
     * @return array<int, array{row: array, rank: int, dist: int, similarity: float, exact_collapsed: bool}>
     */
    public static function findSpellMatches(
        PDO $pdo,
        int $questionId,
        string $normalizedInput,
        int $limit = 3,
        bool $allowPrefix = false
    ): array {
        $inputLen = strlen($normalizedInput);
        if ($inputLen < 4 || $inputLen > 120) {
            return [];
        }

        $inputNoSpaces = str_replace(' ', '', $normalizedInput);
        $inputHasSpace = str_contains($normalizedInput, ' ');
        $inputMeta = metaphone($inputNoSpaces);
        $inputSorted = self::sortedChars($inputNoSpaces);

        $stmt = $pdo->prepare(
            'SELECT aa.id, aa.canonical_answer, aa.normalized_answer, aa.rarity_score, aa.rarity_tier, aa.popularity_pct,
                    aa.source, aa.ai_reason, al.normalized_alias
             FROM accepted_answers aa
             LEFT JOIN answer_aliases al ON al.accepted_answer_id = aa.id
             WHERE aa.question_id = :qid'
        );
        $stmt->execute([':qid' => $questionId]);
        $rows = $stmt->fetchAll();

        $bestById = [];

        foreach ($rows as $row) {
            $id = (int) $row['id'];
            $candidates = [(string) $row['normalized_answer']];
            if (!empty($row['normalized_alias'])) {
                $candidates[] = (string) $row['normalized_alias'];
            }

            // Add safe trailing surname token for multi-word answers when input is a single word >= 5 chars.
            if (!$inputHasSpace && $inputLen >= 5) {
                $normCanon = (string) $row['normalized_answer'];
                if (str_contains($normCanon, ' ')) {
                    $parts = explode(' ', $normCanon);
                    $last = end($parts);
                    if (
                        is_string($last)
                        && strlen($last) >= 5
                        && !in_array($last, self::GENERIC_TRAILING_TOKENS, true)
                    ) {
                        $candidates[] = $last;
                    }
                }
            }

            $seenCand = [];
            foreach ($candidates as $candidate) {
                if ($candidate === '' || isset($seenCand[$candidate])) {
                    continue;
                }
                $seenCand[$candidate] = true;

                $candNoSpaces = str_replace(' ', '', $candidate);
                $scored = self::scoreCandidate(
                    $normalizedInput,
                    $inputNoSpaces,
                    $inputMeta,
                    $inputSorted,
                    $candidate,
                    $candNoSpaces,
                    $allowPrefix
                );

                if ($scored === null) {
                    continue;
                }

                $entry = [
                    'row' => $row,
                    'rank' => $scored['rank'],
                    'dist' => $scored['dist'],
                    'similarity' => $scored['similarity'],
                    'exact_collapsed' => $scored['exact_collapsed'],
                ];

                if (!isset($bestById[$id]) || self::isBetterMatch($entry, $bestById[$id])) {
                    $bestById[$id] = $entry;
                }
            }
        }

        $results = array_values($bestById);
        usort($results, static function (array $a, array $b): int {
            if ($a['rank'] !== $b['rank']) {
                return $a['rank'] <=> $b['rank'];
            }
            if ($a['dist'] !== $b['dist']) {
                return $a['dist'] <=> $b['dist'];
            }
            if (abs($a['similarity'] - $b['similarity']) > 0.0001) {
                return $b['similarity'] <=> $a['similarity'];
            }
            return ((int) $b['row']['rarity_score']) <=> ((int) $a['row']['rarity_score']);
        });

        return array_slice($results, 0, max(1, $limit));
    }

    /**
     * @return array{rank: int, dist: int, similarity: float, exact_collapsed: bool}|null
     */
    private static function scoreCandidate(
        string $input,
        string $inputNoSpaces,
        string $inputMeta,
        string $inputSorted,
        string $cand,
        string $candNoSpaces,
        bool $allowPrefix
    ): ?array {
        $inLen = strlen($inputNoSpaces);
        $candLen = strlen($candNoSpaces);
        if ($inLen < 4 || $candLen < 4) {
            return null;
        }

        // Exact or space-collapsed exact match ("kualalumpur" -> "kuala lumpur").
        if ($input === $cand || $inputNoSpaces === $candNoSpaces) {
            return ['rank' => 0, 'dist' => 0, 'similarity' => 1.0, 'exact_collapsed' => true];
        }

        // Prefix completion ONLY for live suggestions with >= 58% typed coverage (anti-spoiler).
        if ($allowPrefix && $inLen >= 4 && str_starts_with($candNoSpaces, $inputNoSpaces)) {
            $coverage = $inLen / $candLen;
            if ($coverage >= 0.58) {
                return [
                    'rank' => 1,
                    'dist' => $candLen - $inLen,
                    'similarity' => $coverage,
                    'exact_collapsed' => false,
                ];
            }
        }

        // Strict 4-char rule: allow pure adjacent transposition only ("peur" -> "peru", blocks "iran" -> "iraq").
        if ($inLen === 4) {
            if ($candLen !== 4) {
                return null;
            }
            if ($inputSorted !== self::sortedChars($candNoSpaces)) {
                return null;
            }
            $dist = self::damerauLevenshtein($inputNoSpaces, $candNoSpaces);
            if ($dist === 1) {
                return ['rank' => 2, 'dist' => 1, 'similarity' => 0.75, 'exact_collapsed' => false];
            }
            return null;
        }

        // 5+ char proportional Damerau-Levenshtein + phonetic boost.
        $maxLen = max($inLen, $candLen);
        $lenDiff = abs($inLen - $candLen);

        if ($maxLen <= 6) {
            $baseMaxDist = 1;
            $phoneticMaxDist = 2;
            $minSim = 0.72;
        } elseif ($maxLen <= 10) {
            $baseMaxDist = 2;
            $phoneticMaxDist = 3;
            $minSim = 0.72;
        } else {
            $baseMaxDist = 3;
            $phoneticMaxDist = 4;
            $minSim = 0.74;
        }

        if ($lenDiff > $phoneticMaxDist) {
            return null;
        }

        $dist = self::damerauLevenshtein($inputNoSpaces, $candNoSpaces);
        $similarity = 1.0 - ($dist / $maxLen);

        if ($dist <= $baseMaxDist && $similarity >= $minSim) {
            return ['rank' => 2, 'dist' => $dist, 'similarity' => $similarity, 'exact_collapsed' => false];
        }

        // Exact same letters reordered (e.g. "ghandi" -> "gandhi") within +1 edit.
        if (
            $inLen >= 6
            && $candLen === $inLen
            && $dist <= $phoneticMaxDist
            && $inputSorted === self::sortedChars($candNoSpaces)
            && $similarity >= 0.65
        ) {
            return ['rank' => 2, 'dist' => $dist, 'similarity' => $similarity, 'exact_collapsed' => false];
        }

        // Phonetic match allows +1 edit when starting letter matches and metaphone aligns.
        if (
            $dist <= $phoneticMaxDist
            && $inputNoSpaces[0] === $candNoSpaces[0]
            && $inputMeta !== ''
            && $inputMeta === metaphone($candNoSpaces)
            && $similarity >= 0.65
        ) {
            return ['rank' => 3, 'dist' => $dist, 'similarity' => $similarity, 'exact_collapsed' => false];
        }

        return null;
    }

    private static function sortedChars(string $s): string
    {
        $chars = str_split($s);
        sort($chars);
        return implode('', $chars);
    }

    private static function isBetterMatch(array $candidate, array $current): bool
    {
        if ($candidate['rank'] !== $current['rank']) {
            return $candidate['rank'] < $current['rank'];
        }
        if ($candidate['dist'] !== $current['dist']) {
            return $candidate['dist'] < $current['dist'];
        }
        return $candidate['similarity'] > $current['similarity'];
    }

    /**
     * Fetches top rare/outlier example answers for post-answer feedback.
     *
     * @return array<int, array{answer: string, rarity_score: int, rarity_tier: string}>
     */
    public static function fetchRareExamples(PDO $pdo, int $questionId, ?int $excludeAnswerId, int $limit = 3): array
    {
        $sql = 'SELECT canonical_answer, rarity_score, rarity_tier
                FROM accepted_answers
                WHERE question_id = :qid';
        $params = [':qid' => $questionId];

        if ($excludeAnswerId !== null) {
            $sql .= ' AND id != :exclude_id';
            $params[':exclude_id'] = $excludeAnswerId;
        }

        $sql .= ' ORDER BY rarity_score DESC, popularity_pct ASC LIMIT ' . max(1, min(10, $limit));

        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

        $out = [];
        foreach ($rows as $row) {
            $out[] = [
                'answer' => (string) $row['canonical_answer'],
                'rarity_score' => (int) $row['rarity_score'],
                'rarity_tier' => self::depthTierFromScore((int) $row['rarity_score']),
            ];
        }
        return $out;
    }
}
