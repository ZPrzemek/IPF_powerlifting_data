-- Query: Yearly Dots score distribution (mean, median, P90, max) per sex, equipment & age class
-- Grain: 1 row per (sex, equipment, age_class, meet_year) for SBD events
-- Key assumptions:
--   * Uses all valid competition starts (dots > 0, total_kg > 0, age_class IS NOT NULL).
--   * Pairs mean with median (P50) and P90 to separate overall community level from elite outliers.

select 
    sex,
    equipment,
    age_class,
    meet_year,
    round(avg(dots),1) as avg_dots,
    round(percentile_cont(0.5) within group (order by dots)::numeric,1) as median_dots,
    round(percentile_cont(0.9) within group (order by dots)::numeric,1) as p90_dots,
    round(max(dots),1) as max_dots
from (
    select 
      fr.meet_id,
      fr.age_class,
      EXTRACT(YEAR FROM dm.meet_date)::int AS meet_year,
      dl.sex,
      fr.equipment,
      fr.dots
    from fact_results fr 
    join dim_meets dm
    on fr.meet_id = dm.meet_id
    join dim_lifters dl     
    on fr.lifter_id = dl.lifter_id
    where fr.dots > 0
    and fr.total_kg > 0
    and fr.event = 'SBD'
    and fr.age_class is not null
) 
group by 1,2,3,4
order by 1,2,3,4;








