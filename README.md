# Gym Members Fitness Analysis: Mid-Level Plateau & Simpson's Paradox


[![Tableau Public](https://img.shields.io/badge/Tableau%20Public-Interactive%20Dashboard-E97627?style=for-the-badge&logo=tableau&logoColor=white)](https://public.tableau.com/app/profile/chejui.chang/viz/GymMembersFitnessAnalysis/GymMembersFitnessAnalysis)
![SQL](https://img.shields.io/badge/SQL-BigQuery%20%2F%20PostgreSQL-4285F4?style=for-the-badge&logo=googlebigquery&logoColor=white)

## 📌 Executive Summary
This project analyzes workout tracking data from **973 gym members** using **SQL** and **Tableau Public** to identify the true drivers of fat loss and expose a classic **Simpson's Paradox** hidden in body-weight metrics.

While aggregate data suggests that members within specific weight ranges achieve lower body fat and better performance, stratifying by **Experience Level** and **Gender** reveals that this advantage is a statistical illusion. In reality, **workout consistency and experience level**—not workout type or body weight alone—drive body composition improvements.

---

## 📊 Interactive Dashboard
🔗 **[Explore the Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/chejui.chang/viz/GymMembersFitnessAnalysis/GymMembersFitnessAnalysis)**

*(Interactive features: Slide the `Target Weight` parameter to highlight members within ±5 kg, click any Experience Level bar to cross-filter, or toggle `Gender` (All / Female / Male) in the bottom-right view to inspect stratified performance.)*

![Gym Members Fitness Analysis dashboard](Dashboard_Image.png)

---

## 🔍 Key Insights & Data Storytelling

### 1. Myth Busting: Workout Type Does Not Affect Calorie Burn Rate
* Across all four workout categories (**Cardio, HIIT, Strength, Yoga**), average calorie burn efficiency remains virtually identical at **~11.94 – 12.07 kcal/min**.
* **Takeaway:** Switching workout types alone does not meaningfully accelerate fat loss per minute.

### 2. The Real Driver: Experience Level & The Mid-Level Plateau
* **41.7%** of all members (406 out of 973) are stuck in **Experience Level 2**, where average body fat (**27.3%**) shows almost no improvement over beginners in **Level 1 (27.6%)**.
* Breaking into **Experience Level 3** triggers a sharp **-12.5 percentage point drop** in average body fat (down to **14.8%**), driven by higher weekly training frequency (~4.5+ days/week).

### 3. Uncovering Simpson's Paradox & ACE Benchmark Validation
* **The Illusion:** Evaluating performance purely by body weight makes certain weight bands look significantly leaner and higher-performing.
* **The Reality:** Stratifying by gender and experience level reveals that **Level 1–2** members are widely dispersed across weights (**Female: 40–80 kg; Male: 40–130 kg**), whereas **100% of Level 3** members cluster tightly in specific ranges (**Female: 55–65 kg; Male: 80–90 kg**).
* **Domain Benchmark:** Applying gender-specific **ACE (American Council on Exercise) Fitness Standards** (**Male ≤ 17%**, **Female ≤ 24%**) confirms that Level 3 members overwhelmingly meet fitness-tier body composition targets, whereas within Level 1 or Level 2, being in the "Target Weight Zone" provides no meaningful performance advantage.

---

## 💡 Actionable Business Recommendations
For gym operators and fitness app product teams:
1. **Target the Level 2 Plateau (Retention Opportunity):** Launch structured 8-to-12-week "Level-Up" programs specifically targeting the 41.7% of members in Level 2 to bridge the frequency gap toward Level 3 habits.
2. **Shift KPI Tracking Away from Weight Alone:** Replace weight-only progress alerts in fitness apps with **weekly workout frequency** and **gender-adjusted body fat trends** to prevent user discouragement caused by misleading weight metrics.
3. **Personalize Onboarding by Sustainability, Not "Best Burn":** Since calorie burn per minute is consistent across modalities, recommend classes based on enjoyment and long-term adherence rather than marketing one workout type as superior for fat loss.

---

## 🛠️ Methodology & Tech Stack

### SQL Analysis (`sql/gym_analysis.sql`)
Written in Standard SQL (compatible with **PostgreSQL** and **Google BigQuery**), covering:
* **Data Integrity Audit:** Verified 973 records for nulls and physiological range anomalies.
* **Feature Engineering:** Computed `cal_per_min`, gender-specific `weight_zone` buckets, and **ACE Body Fat Categories** using nested `CASE WHEN` logic.
* **Statistical Verification:** Used **CTEs** and **Window Functions** (`SUM() OVER()`, `LAG() OVER()`, `PARTITION BY`) to quantify the Level 2 plateau and expose Simpson's Paradox.

<details>
<summary><b>Click to view core SQL snippet (Stratified Simpson's Paradox Verification)</b></summary>

```sql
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
```

</details>

### Data Source
* [Kaggle – Gym Members Exercise Dataset](https://www.kaggle.com/datasets/valakhorasani/gym-members-exercise-dataset) (973 records, 15 features).
* Column names were converted to SQL-friendly names on import (e.g. `Weight (kg)` → `Weight_kg`).

---

## 📁 Repository Structure
```text
├── data/
│   └── gym_members_exercise_tracking.csv   # Raw dataset (973 rows)
├── sql/
│   └── gym_analysis.sql                    # Data audit, Simpson's Paradox & ACE benchmark queries
├── Dashboard_Image.png                     # Export of the Tableau Public dashboard
└── README.md
```
