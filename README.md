# IPF Powerlifting Analysis: Python EDA & Tableau BI Portfolio

End-to-end exploratory data analysis (EDA) and business intelligence project built on International Powerlifting Federation (IPF) meet results from [OpenPowerlifting](https://openpowerlifting.gitlab.io/opl-csv/bulk-csv.html), combining Python data auditing (`pandas`) with a 4-dashboard interactive portfolio on **Tableau Public**.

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
