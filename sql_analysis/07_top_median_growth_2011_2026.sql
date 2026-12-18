-- Query: Top 5 (sex, equipment, age_class) segments by median Dots % growth (2011 vs. 2026):
-- Query: Top 5 (sex, equipment, age_class) segments by median Dots % growth (2011 vs. 2026)
-- Grain: 1 row per (sex, equipment, age_class) segment, limited to Top 5 fastest-growing cohorts

with yearly_stats as (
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
    order by 1,2,3,4  
)
select 
    sex,
    equipment,
    age_class,
    median_2011_dots,
    median_2026_dots,
    round((median_2026_dots-median_2011_dots)/median_2011_dots*100 ,1) as pct_growth_2011_2026
from (
    select 
        sex,
        equipment,
        age_class,
        max(case when meet_year = 2011 then median_dots end) as median_2011_dots,
        max(case when meet_year = 2026 then median_dots end) as median_2026_dots
    from yearly_stats
    where meet_year in (2011, 2026)
    group by 1,2,3
)
where median_2011_dots is not null
and median_2026_dots is not null
order by pct_growth_2011_2026 desc
limit 5; 