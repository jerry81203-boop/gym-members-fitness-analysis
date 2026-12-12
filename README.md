# gym-members-fitness-analysis
gym stats analysis
# Gym Members Fitness Analysis: Mid-Level Plateau & Simpson's Paradox

[![Tableau Public](https://img.shields.io/badge/Tableau%20Public-Interactive%20Dashboard-E97627?style=for-the-badge&logo=tableau&logoColor=white)] https://public.tableau.com/app/profile/chejui.chang/viz/GymMembersFitnessAnalysis/GymMembersFitnessAnalysis
![SQL](https://img.shields.io/badge/SQL-BigQuery%20%2F%20PostgreSQL-4285F4?style=for-the-badge&logo=googlebigquery&logoColor=white)
![Python](https://img.shields.io/badge/Python-Data%20Cleaning-3776AB?style=for-the-badge&logo=python&logoColor=white)

## 📌 Executive Summary
This project analyzes workout tracking data from **973 gym members** to identify the true drivers of fat loss and expose a classic **Simpson's Paradox** hidden in body-weight metrics. 

While aggregate data suggests that members within specific weight ranges achieve lower body fat and better performance, stratifying by **Experience Level** reveals that this advantage is a statistical illusion. In reality, **workout consistency and experience level**—not workout type or body weight alone—drive body composition improvements.

---

## 📊 Interactive Dashboard
🔗 **[Explore the Interactive Dashboard on Tableau Public]((https://public.tableau.com/app/profile/chejui.chang/viz/GymMembersFitnessAnalysis/GymMembersFitnessAnalysis)**
*(Tip: Use the `Target Weight` slider to highlight members within ±5 kg of any target weight, or click on any Experience Level bar to cross-filter the entire view.)*

---

## 🔍 Key Insights & Data Storytelling

### 1. Myth Busting: Workout Type Does Not Affect Calorie Burn Rate
* Across all four workout categories (**Cardio, HIIT, Strength, Yoga**), average calorie burn efficiency remains virtually identical at **~11.94 – 12.07 kcal/min**.
* **Takeaway:** Switching workout types alone does not meaningfully accelerate fat loss per minute.

### 2. The Real Driver: Experience Level & The Mid-Level Plateau
* **41.7%** of all members (406 out of 973) are stuck in **Experience Level 2**, where average body fat (**27.3%**) shows almost no improvement over beginners in **Level 1 (27.6%)**.
* Breaking into **Experience Level 3** triggers a dramatic **-12.5 percentage point drop** in average body fat (down to **14.8%**), driven by higher weekly training frequency (~4.5+ days/week).

### 3. Uncovering Simpson's Paradox: Why Weight Alone Is Misleading
* **The Illusion:** Evaluating performance purely by body weight makes certain weight bands look significantly leaner and higher-performing.
* **The Reality:** Stratifying by gender and experience level reveals that **Level 1–2** members are widely dispersed across weights (**Female: 40–80 kg; Male: 40–130 kg**), whereas **100% of Level 3** members cluster tightly in specific ranges (**Female: 55–65 kg; Male: 80–90 kg**).
* **Bias Verification:** Within the same experience tier (Level 1 or Level 2), members in the "Target Weight Zone" show **no meaningful advantage** in body fat percentage or calories burned compared to other weights. The aggregate advantage exists solely because advanced (Level 3) members are concentrated in that zone.

---

## 💡 Actionable Business Recommendations
For gym operators and fitness app product teams:
1. **Target the Level 2 Plateau (Retention Opportunity):** Design structured 8-to-12-week "Level-Up" programs specifically targeting the 41.7% of members in Level 2 to bridge the frequency gap toward Level 3 habits.
2. **Shift KPI Tracking Away from Weight Alone:** Replace weight-only progress alerts in fitness apps with **weekly workout frequency** and **body fat trend** milestones to prevent user discouragement caused by misleading weight metrics.
3. **Personalize Onboarding by Sustainability, Not "Best Burn":** Since burn rate per minute is consistent across workout types, recommend classes based on member enjoyment and adherence rather than marketing one modality as superior for fat burning.

---

## 🛠️ Methodology & Tech Stack
* **Data Source:** [Kaggle – Gym Members Exercise Tracking Dataset](https://www.kaggle.com/) (973 records, 15 original features).
* **Data Preparation (Python / SQL):**
  * Audited missing values, outliers, and distribution skew across gender and experience tiers.
  * Engineered derived metrics including `Cal_Per_Min`, `Duration_mins`, and `HR_Intensity_Pct`.
* **Data Visualization (Tableau Public):**
  * Designed a **2×2 narrative grid** with a light-gray canvas and white-card layout (`#F4F5F7` / `#FFFFFF`) and a restrained gray-orange palette to direct visual attention to Level 3 breakthroughs.
  * Built dynamic parameters (`Target Weight` integer slider) and calculated fields (`Weight Highlight`, `Weight Zone`) to enable interactive exploration of Simpson's Paradox.
  * Implemented top-level **BANs (Big Ass Numbers)** KPI cards and cross-filtering dashboard actions.

---

## 📁 Repository Structure
```text
├── data/
│   └── gym_members_cleaned.csv       # Processed dataset used for Tableau
├── notebooks/
│   └── eda_simpsons_paradox.ipynb    # Python exploratory analysis & verification
├── images/
│   └── dashboard_preview.png         # High-res screenshot of the Tableau Dashboard
└── README.md
