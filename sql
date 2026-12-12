/*
===============================================================================
Project: Gym Members Fitness Analysis — Mid-Level Plateau & Simpson's Paradox
Author:  Jerry Chang
Dialect: Standard SQL (Compatible with PostgreSQL & Google BigQuery)
Table:   gym_members_exercise_tracking (973 rows)
===============================================================================
*/

-- ============================================================================
-- 1. DATA QUALITY & INTEGRITY AUDIT
-- Verify row count, missing values, and physiological range sanity checks.
-- ============================================================================
SELECT
    COUNT(*) AS total_records,
    COUNT(Age) AS non_null_age,
    COUNT(Gender) AS non_null_gender,
    COUNT(Weight_kg) AS non_null_weight,
    COUNT(Fat_Percentage) AS non_null_fat_pct,
    COUNT(Experience_Level) AS non_null_exp_level,
    MIN(Weight_kg) AS min_weight_kg,
    MAX(Weight_kg) AS max_weight_kg,
    MIN(Fat_Percentage) AS min_fat_pct,
    MAX(Fat_Percentage) AS max_fat_pct
FROM gym_members_exercise_tracking;


-- ============================================================================
-- 2. MYTH BUSTING: WORKOUT TYPE VS. CALORIE BURN RATE
-- Feature engineering: derive Cal_Per_Min and compare efficiency across types.
-- ============================================================================
WITH workout_metrics AS (
    SELECT
        Workout_Type,
        Calories_Burned,
        Session_Duration_hours * 60.0 AS duration_mins,
        Calories_Burned / NULLIF(Session_Duration_hours * 60.0, 0) AS cal_per_min
    FROM gym_members_exercise_tracking
)
SELECT
    Workout_Type,
    COUNT(*) AS member_count,
    ROUND(CAST(AVG(cal_per_min) AS NUMERIC), 2) AS avg_cal_per_min,
    ROUND(CAST(AVG(Calories_Burned) AS NUMERIC), 1) AS avg_total_calories
FROM workout_metrics
GROUP BY Workout_Type
ORDER BY avg_cal_per_min DESC;


-- ============================================================================
-- 3. THE MID-LEVEL PLATEAU (EXPERIENCE LEVEL & WINDOW FUNCTIONS)
-- Quantify member share (%) and body fat drop across experience tiers.
-- ============================================================================
WITH exp_summary AS (
    SELECT
        Experience_Level,
        COUNT(*) AS member_count,
        AVG(Fat_Percentage) AS avg_fat_pct,
        AVG(Workout_Frequency_days_per_week) AS avg_weekly_freq
    FROM gym_members_exercise_tracking
    GROUP BY Experience_Level
)
SELECT
    Experience_Level,
    member_count,
    ROUND(CAST(100.0 * member_count / SUM(member_count) OVER () AS NUMERIC), 1) AS pct_of_total_members,
    ROUND(CAST(avg_fat_pct AS NUMERIC), 2) AS avg_fat_pct,
    ROUND(CAST(avg_fat_pct - LAG(avg_fat_pct) OVER (ORDER BY Experience_Level) AS NUMERIC), 2) AS fat_pct_change_vs_prev_level,
    ROUND(CAST(avg_weekly_freq AS NUMERIC), 2) AS avg_weekly_freq
FROM exp_summary
ORDER BY Experience_Level;


-- ============================================================================
-- 4. UNCOVERING SIMPSON'S PARADOX: WEIGHT ZONE VS. EXPERIENCE LEVEL
-- Step A: Aggregate view (The Illusion) — Target Weight Zone looks superior.
-- Step B: Stratified view (The Reality) — 100% of Level 3 cluster in Target Zone;
--         within Level 1 & Level 2, weight zone shows no meaningful advantage.
-- ============================================================================

-- 4A. Aggregate View (Evaluating by Weight Zone Alone -> Misleading)
WITH weight_classified AS (
    SELECT
        Gender,
        Weight_kg,
        Experience_Level,
        Fat_Percentage,
        Calories_Burned,
        CASE
            WHEN (Gender = 'Male' AND Weight_kg BETWEEN 80 AND 90)
              OR (Gender = 'Female' AND Weight_kg BETWEEN 55 AND 65)
            THEN 'Target Zone (M:80-90 / F:55-65)'
            ELSE 'Other Weights'
        END AS weight_zone
    FROM gym_members_exercise_tracking
)
SELECT
    weight_zone,
    COUNT(*) AS member_count,
    ROUND(CAST(AVG(Fat_Percentage) AS NUMERIC), 2) AS avg_fat_pct,
    ROUND(CAST(AVG(Calories_Burned) AS NUMERIC), 1) AS avg_calories_burned
FROM weight_classified
GROUP BY weight_zone
ORDER BY avg_fat_pct ASC;


-- 4B. Stratified View (Controlling for Experience Level -> Paradox Exposed)
WITH weight_classified AS (
    SELECT
        Gender,
        Weight_kg,
        Experience_Level,
        Fat_Percentage,
        Calories_Burned,
        CASE
            WHEN (Gender = 'Male' AND Weight_kg BETWEEN 80 AND 90)
              OR (Gender = 'Female' AND Weight_kg BETWEEN 55 AND 65)
            THEN 'Target Zone (M:80-90 / F:55-65)'
            ELSE 'Other Weights'
        END AS weight_zone
    FROM gym_members_exercise_tracking
),
stratified_stats AS (
    SELECT
        Experience_Level,
        weight_zone,
        COUNT(*) AS member_count,
        AVG(Fat_Percentage) AS avg_fat_pct,
        AVG(Calories_Burned) AS avg_calories_burned
    FROM weight_classified
    GROUP BY Experience_Level, weight_zone
)
SELECT
    Experience_Level,
    weight_zone,
    member_count,
    ROUND(CAST(100.0 * member_count / SUM(member_count) OVER (PARTITION BY Experience_Level) AS NUMERIC), 1) AS pct_within_level,
    ROUND(CAST(avg_fat_pct AS NUMERIC), 2) AS avg_fat_pct,
    ROUND(CAST(avg_calories_burned AS NUMERIC), 1) AS avg_calories_burned
FROM stratified_stats
ORDER BY Experience_Level, weight_zone;

-- ============================================================================
-- 5. DOMAIN-SPECIFIC BENCHMARK: ACE BODY FAT STANDARDS BY GENDER
-- Classify members using American Council on Exercise (ACE) gender-specific
-- thresholds and calculate Fitness-tier achievement rates (Male <= 17%, Female <= 24%).
-- ============================================================================
WITH ace_classified AS (
    SELECT
        Gender,
        Experience_Level,
        Fat_Percentage,
        CASE
            WHEN Gender = 'Male' THEN
                CASE
                    WHEN Fat_Percentage <= 13 THEN 'Athletes (<=13%)'
                    WHEN Fat_Percentage <= 17 THEN 'Fitness (14-17%)'
                    WHEN Fat_Percentage <= 24 THEN 'Average (18-24%)'
                    ELSE 'Obese (>=25%)'
                END
            WHEN Gender = 'Female' THEN
                CASE
                    WHEN Fat_Percentage <= 20 THEN 'Athletes (<=20%)'
                    WHEN Fat_Percentage <= 24 THEN 'Fitness (21-24%)'
                    WHEN Fat_Percentage <= 31 THEN 'Average (25-31%)'
                    ELSE 'Obese (>=32%)'
                END
        END AS ace_category,
        CASE
            WHEN (Gender = 'Male' AND Fat_Percentage <= 17)
              OR (Gender = 'Female' AND Fat_Percentage <= 24)
            THEN 1
            ELSE 0
        END AS meets_ace_fitness_limit
    FROM gym_members_exercise_tracking
)
SELECT
    Experience_Level,
    Gender,
    COUNT(*) AS total_members,
    SUM(meets_ace_fitness_limit) AS fitness_limit_achievers,
    ROUND(CAST(100.0 * SUM(meets_ace_fitness_limit) / COUNT(*) AS NUMERIC), 1) AS ace_fitness_pass_rate_pct,
    ROUND(CAST(AVG(Fat_Percentage) AS NUMERIC), 2) AS avg_fat_pct
FROM ace_classified
GROUP BY Experience_Level, Gender
ORDER BY Experience_Level, Gender;
