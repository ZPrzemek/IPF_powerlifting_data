
-- Query: Top 10 lifters by Dots personal best (per sex & equipment) vs. cohort benchmark (sex, equipment, meet_year)
-- Grain: 1 row per ranked lifter within (sex, equipment) for SBD events from 2011+
-- Key assumptions:
--   * Deduplicates multiple starts via ROW_NUMBER() (tie-breakers: total_kg, meet_date, result_id).
--   * Filters out non-SBD formats and missing/non-positive dots or total_kg.
--   * cohort_avg_dots benchmarks each PB against the (sex, equipment, meet_year) cohort.


WITH valid_starts AS (
    SELECT
        fr.result_id,
        fr.lifter_id,
        fr.meet_id,
        fr.equipment,
        fr.event,
        fr.bodyweight_kg,
        fr.total_kg,
        fr.dots,
        dm.meet_date,
        EXTRACT(YEAR FROM dm.meet_date)::int AS meet_year
    FROM fact_results fr
    JOIN dim_meets dm ON dm.meet_id = fr.meet_id
    WHERE fr.dots > 0
      AND fr.total_kg > 0
      AND fr.event = 'SBD'
      AND dm.meet_date >= DATE '2011-01-01'
),
personal_bests AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY lifter_id, equipment
            ORDER BY dots DESC, total_kg DESC, meet_date ASC, result_id ASC
        ) AS pb_rank
    FROM valid_starts
),
cohort_benchmarks AS (
    SELECT
        pb.lifter_id,
        dl.name,
        dl.sex,
        dl.country,
        pb.equipment,
        pb.meet_year,
        pb.bodyweight_kg,
        pb.total_kg AS pb_total_kg,
        pb.dots AS pb_dots,
        AVG(pb.dots) OVER (
            PARTITION BY dl.sex, pb.equipment, pb.meet_year
        ) AS cohort_avg_dots,
        DENSE_RANK() OVER (
            PARTITION BY dl.sex, pb.equipment
            ORDER BY pb.dots DESC
        ) AS overall_rank
    FROM personal_bests pb
    JOIN dim_lifters dl ON dl.lifter_id = pb.lifter_id
    WHERE pb.pb_rank = 1
)
SELECT
    name,
    sex,
    country,
    equipment,
    meet_year,
    bodyweight_kg,
    pb_total_kg,
    ROUND(pb_dots, 2) AS pb_dots,
    ROUND(cohort_avg_dots, 2) AS cohort_avg_dots,
    ROUND(pb_dots - cohort_avg_dots, 2) AS diff_vs_cohort_dots,
    overall_rank
FROM cohort_benchmarks
WHERE overall_rank <= 10
ORDER BY sex, equipment, overall_rank;