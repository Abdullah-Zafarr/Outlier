<?php
declare(strict_types=1);

require_once __DIR__ . '/Normalizer.php';

/**
 * Validates open-ended player answers against MySQL accepted answers and aliases,
 * applies difficulty-based typo tolerance and scoring multipliers, and returns
 * rarity feedback without exposing the full answer list before submission.
 */
final class ScoringEngine
{
    public const QUESTIONS_PER_ROUND = 5;
    public const NETWORK_GRACE_MS = 1500;

    /** @var array<string, array<string, int|float|bool|string>> */
    public const DIFFICULTIES = [
        'easy' => [
            'key' => 'easy',
            'label' => 'Easy',
            'time_limit_sec' => 25,
            'multiplier' => 1.0,
            'show_hint' => true,
            'typo_tolerance' => true,
            'typo_one_min_len' => 5,
            'typo_two_min_len' => 9,
            'common_penalty' => 1.0,
            'description' => '25s timer, category hint, generous typo forgiveness, 1.0x points.',
        ],
        'medium' => [
            'key' => 'medium',
            'label' => 'Medium',
            'time_limit_sec' => 18,
            'multiplier' => 1.25,
            'show_hint' => false,
            'typo_tolerance' => true,
            'typo_one_min_len' => 6,
            'typo_two_min_len' => 10,
            'common_penalty' => 1.0,
            'description' => '18s timer, no hints, light typo forgiveness, 1.25x points.',
        ],
        'hard' => [
            'key' => 'hard',
            'label' => 'Hard',
            'time_limit_sec' => 12,
            'multiplier' => 1.5,
            'show_hint' => false,
            'typo_tolerance' => false,
            'typo_one_min_len' => 999,
            'typo_two_min_len' => 999,
            'common_penalty' => 0.5,
            'description' => '12s timer, exact or alias match only, common answers halved, 1.5x points.',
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
        $normalizedInput = Normalizer::normalize($rawAnswer);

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
            'SELECT id, canonical_answer, normalized_answer, rarity_score, rarity_tier, popularity_pct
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
                'SELECT aa.id, aa.canonical_answer, aa.normalized_answer, aa.rarity_score, aa.rarity_tier, aa.popularity_pct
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

        // Step 3: bounded Levenshtein typo tolerance on Easy and Medium only.
        if ($match === null && (bool) $rules['typo_tolerance']) {
            $match = self::findFuzzyMatch(
                $pdo,
                $questionId,
                $normalizedInput,
                (int) $rules['typo_one_min_len'],
                (int) $rules['typo_two_min_len']
            );
            if ($match !== null) {
                $matchType = 'typo';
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
                'rare_examples' => self::fetchRareExamples($pdo, $questionId, null, 3),
            ];
        }

        $answerId = (int) $match['id'];
        $baseRarity = (int) $match['rarity_score'];
        $multiplier = (float) $rules['multiplier'];
        $rareExamples = self::fetchRareExamples($pdo, $questionId, $answerId, 3);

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
                'rarity_tier' => (string) $match['rarity_tier'],
                'popularity_pct' => (float) $match['popularity_pct'],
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
            'rarity_tier' => (string) $match['rarity_tier'],
            'popularity_pct' => (float) $match['popularity_pct'],
            'rare_examples' => $rareExamples,
        ];
    }

    /**
     * Finds the closest accepted answer or alias within bounded edit distance.
     */
    private static function findFuzzyMatch(
        PDO $pdo,
        int $questionId,
        string $normalizedInput,
        int $oneEditMinLen,
        int $twoEditMinLen
    ): ?array {
        $inputLen = strlen($normalizedInput);
        if ($inputLen < $oneEditMinLen || $inputLen > 120) {
            return null;
        }

        $maxDist = $inputLen >= $twoEditMinLen ? 2 : 1;

        $stmt = $pdo->prepare(
            'SELECT aa.id, aa.canonical_answer, aa.normalized_answer, aa.rarity_score, aa.rarity_tier, aa.popularity_pct,
                    al.normalized_alias
             FROM accepted_answers aa
             LEFT JOIN answer_aliases al ON al.accepted_answer_id = aa.id
             WHERE aa.question_id = :qid'
        );
        $stmt->execute([':qid' => $questionId]);
        $rows = $stmt->fetchAll();

        $bestRow = null;
        $bestDist = $maxDist + 1;
        $bestRarity = -1;

        foreach ($rows as $row) {
            $candidates = [(string) $row['normalized_answer']];
            if (!empty($row['normalized_alias'])) {
                $candidates[] = (string) $row['normalized_alias'];
            }

            foreach ($candidates as $candidate) {
                $candLen = strlen($candidate);
                // Guard against fuzzy matching very short strings (e.g., element symbols).
                if ($candLen < $oneEditMinLen) {
                    continue;
                }
                if (abs($candLen - $inputLen) > $maxDist) {
                    continue;
                }

                $dist = levenshtein($normalizedInput, $candidate);
                $candMaxDist = min($maxDist, $candLen >= $twoEditMinLen ? 2 : 1);

                if ($dist > 0 && $dist <= $candMaxDist) {
                    $rarity = (int) $row['rarity_score'];
                    if ($dist < $bestDist || ($dist === $bestDist && $rarity > $bestRarity)) {
                        $bestDist = $dist;
                        $bestRarity = $rarity;
                        $bestRow = $row;
                    }
                }
            }
        }

        return $bestRow;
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
                'rarity_tier' => (string) $row['rarity_tier'],
            ];
        }
        return $out;
    }
}
