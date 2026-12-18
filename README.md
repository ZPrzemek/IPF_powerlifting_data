# IPF Powerlifting Analysis: PostgreSQL, Python EDA & Tableau BI Portfolio

End-to-end data analytics and business intelligence project built on International Powerlifting Federation (IPF) meet results from [OpenPowerlifting](https://openpowerlifting.gitlab.io/opl-csv/bulk-csv.html), combining a PostgreSQL star schema (`dim_lifters`, `dim_meets`, `fact_results`), Python data auditing (`pandas`), and a 4-dashboard interactive portfolio on **Tableau Public**.

> **Interactive Tableau Public Portfolio:** [View Interactive Dashboards on Tableau Public](https://public.tableau.com/app/profile/zprzemek/viz/IPFPowerliftingAnalysis2011/TrendoverTime)

## Overview & Objective
This project evaluates data quality, historical participation trends, geographic distribution, athlete rankings, and strength/bodyweight relationships across IPF powerlifting competitions. The goal is to separate genuine athletic and federation trends from structural data nuances (such as missed attempts, non-SBD events, and weight-class updates) before presenting insights for BI and analytics storytelling.

## Tableau Public Dashboards
- **Trends & Participation:** Tracks annual meet and athlete volume from 2011 onward (including the sharp ~55% drop in 2020, recovery to a record high in 2025, partial 2026 coverage, and generic Nordic meet naming conventions such as *"Klubbstevne"* and *"Åpent stevne"*).
- **Geography:** Maps competition and lifter activity across countries alongside high-level performance metrics.
- **Rankings:** Highlights top performers and deduplicated athlete-level metrics using `FIXED` LOD expressions in Tableau.
- **Distributions & Weight Classes:** Examines lift distributions (box plots and scatter plots), bodyweight-normalized relative strength (`Dots`), and lift composition (`Squat %`, `Bench %`, `Deadlift %`) across weight classes and sexes.


![Trends & Participation](<images/1_Trend over Time.png>)
![Geography](<images/2_Top Lifts per Country.png>)
![Rankings](<images/3_Ranking.png>)
![Distributions & Weight Classes](<images/4_Distribution & Weight Class Analysis.png>)


## Dataset & Data Preparation
- **Source:** OpenPowerlifting bulk CSV export (`openipf-latest.zip` / `openipf.csv`, scoped to IPF records).
- **Local setup:** Place the source file in your local working directory (e.g., `open_ipf/openipf.csv` as used in the notebook) and keep raw/exported CSV files out of Git via `.gitignore`.
- **Notebook workflow (`powerlifting_data.ipynb`):** Loads the dataset with `pandas`, audits schema and missing/failed attempts, filters to `2011+` events (`powerlifting_2011`), computes summary statistics by equipment, sex, and weight class, and exports a working CSV extract (`powerlifting_2011.csv`) for downstream visualization.

## Key Findings
- **Attempt encoding & missingness:** Failed attempts are recorded as negative values (`<= 0`) rather than `NaN` or `0`, while `NaN` values frequently appear in individual lifts when lifters compete in specialized formats (e.g., bench-only) or miss all attempts in a lift. Filtering for `> 0` is essential for accurate lift averages, medians, and extremes.
- **Equipment & division effects:** Supportive equipment (`Single-ply`) increases squat and bench press benchmarks compared to `Raw` across both men and women, while differences in `TotalKg` and lift counts reflect format mix and incomplete SBD totals.
- **Weight class dynamics:** Absolute strength and spread increase with bodyweight, whereas `Dots` scores compress median relative strength into a much narrower band across divisions. Within `SBD` totals, bench press share rises in heavier classes while deadlift share declines as weight class increases.
- **Data caveats (`2011+`, `Mx`, `Open/NaN`):** The 2011 cutoff aligns with IPF weight-class restructuring (with later women's weight-class shifts noted in analysis). `WeightClassKg` missing/open entries are explicitly labeled (`Open (NaN)`) rather than silently dropped, and `Sex == 'Mx'` has minimal post-2011 volume (`8` rows) so it is separated in standard male/female comparisons.

## Repository Structure
- `README.md` — project documentation, methodology notes, and link to the interactive Tableau Public dashboards.
- `powerlifting_data.ipynb` — data quality audit, cleaning logic, grouped aggregations, and export step (`pandas`).
- `images/` — static screenshots of the 4 Tableau dashboards displayed in this documentation.
- `sql_prep/` — PostgreSQL DDL and data-loading scripts (`01`–`04`) building the star schema from staging.
- `sql_analysis/` — standalone PostgreSQL analytical queries (`05`–`07`) run against the star schema.


## PostgreSQL Star Schema & Database Design
To move beyond flat CSV extracts into a structured analytical layer, the project loads raw staging data (`stg_powerlifting`) into a **Star Schema** in PostgreSQL consisting of two dimension tables and one start-level fact table:

```mermaid
erDiagram
    dim_lifters ||--o{ fact_results : "lifter_id"
    dim_meets ||--o{ fact_results : "meet_id"

    dim_lifters {
        int lifter_id PK
        text name UK
        text sex
        text country
        text state
    }

    dim_meets {
        int meet_id PK
        date meet_date
        text meet_name
        text federation
        text meet_country
        text meet_state
        text meet_town
    }

    fact_results {
        int result_id PK
        int lifter_id FK
        int meet_id FK
        text event
        text equipment
        numeric bodyweight_kg
        numeric total_kg
        text birth_year_class
    }
```

- Dimension Tables (dim_lifters, dim_meets): Surrogate primary keys use GENERATED ALWAYS AS IDENTITY. dim_lifters deduplicates athletes (306,743 rows), while dim_meets (18,203 rows) identifies unique competitions across meet_date, meet_name, federation, meet_country, meet_state, and meet_town so recurring events with identical names/dates (such as Nordic "Klubbstevne" meets) are not collapsed incorrectly.

- Fact Table (fact_results): Stores one row per lifter start/entry alongside start-level attributes (event, equipment, birth_year_class, bodyweight_kg, attempt/best lifts, total_kg, and score metrics) with FOREIGN KEY constraints referencing dim_lifters and dim_meets (matching stg_powerlifting row counts 1:1 after loading).

- Join & Query Tuning Notes: Because meet_state and meet_town contain NULL values while non-nullable event attributes can use direct equality (=), COALESCE(..., '') is applied specifically to those nullable location columns during fact_results population so PostgreSQL avoids costly IS DISTINCT FROM nested loops and executes efficient Merge Join / Hash Join plans, paired with indexes on foreign keys (lifter_id, meet_id) and ANALYZE statistics refreshes.



### Analytical SQL Queries

To demonstrate analytical querying directly on the PostgreSQL Star Schema, the `sql_analysis/` directory contains standalone scripts:

- **[`sql_analysis/05_top_lifters_dots_benchmarks.sql`](sql_analysis/05_top_lifters_dots_benchmarks.sql)** — Ranks the Top 10 lifters per `(sex, equipment)` by normalized `Dots` personal bests (SBD, 2011+) rather than raw `total_kg`. Deduplicates athlete starts via `ROW_NUMBER()` (tie-breakers: `total_kg DESC`, earliest `meet_date ASC`, `result_id ASC`), benchmarks each PB against its `(sex, equipment, meet_year)` cohort average using `AVG() OVER`, and applies `DENSE_RANK()` for fair tie handling.

- **[`sql_analysis/06_yearly_dots_distribution.sql`](sql_analysis/06_yearly_dots_distribution.sql)** — Annual `Dots` distribution (`AVG`, `PERCENTILE_CONT` median and P90, `MAX`) across `(sex, equipment, age_class, meet_year)` for SBD events.

- **[`sql_analysis/07_top_median_growth_2011_2026.sql`](sql_analysis/07_top_median_growth_2011_2026.sql)** — Top 5 `(sex, equipment, age_class)` cohorts by median `Dots` percentage growth from 2011 to 2026, pivoted with conditional aggregation and guarded with `NULLIF`.