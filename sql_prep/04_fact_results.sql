--- create table fact_results - fact table containing results and lifter more specific details


CREATE TABLE fact_results (
    result_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lifter_id         INTEGER NOT NULL REFERENCES dim_lifters(lifter_id),
    meet_id           INTEGER NOT NULL REFERENCES dim_meets(meet_id),


    event             TEXT,
    equipment         TEXT,
    age               NUMERIC,
    age_class         TEXT,
    birth_year_class  TEXT,
    division          TEXT,
    weight_class_kg   TEXT,
    bodyweight_kg     NUMERIC,
    tested            TEXT,

    -- squat
    squat1_kg         NUMERIC,
    squat2_kg         NUMERIC,
    squat3_kg         NUMERIC,
    squat4_kg         NUMERIC,
    best3_squat_kg    NUMERIC,

    -- bench
    bench1_kg         NUMERIC,
    bench2_kg         NUMERIC,
    bench3_kg         NUMERIC,
    bench4_kg         NUMERIC,
    best3_bench_kg    NUMERIC,

    -- deadlift
    deadlift1_kg      NUMERIC,
    deadlift2_kg      NUMERIC,
    deadlift3_kg      NUMERIC,
    deadlift4_kg      NUMERIC,
    best3_deadlift_kg NUMERIC,

    -- total result and points
    total_kg          NUMERIC,
    place             TEXT,
    dots              NUMERIC,
    wilks             NUMERIC,
    glossbrenner      NUMERIC,
    goodlift          NUMERIC
);



--- insert data to fact_results table


INSERT INTO fact_results (
    lifter_id,
    meet_id,
    event,
    equipment,
    age,
    age_class,
    birth_year_class,
    division,
    weight_class_kg,
    bodyweight_kg,
    tested,
    squat1_kg,
    squat2_kg,
    squat3_kg,
    squat4_kg,
    best3_squat_kg,
    bench1_kg,
    bench2_kg,
    bench3_kg,
    bench4_kg,
    best3_bench_kg,
    deadlift1_kg,
    deadlift2_kg,
    deadlift3_kg,
    deadlift4_kg,
    best3_deadlift_kg,
    total_kg,
    place,
    dots,
    wilks,
    glossbrenner,
    goodlift
)
SELECT
    dl.lifter_id,
    dm.meet_id,
    s.event,
    s.equipment,
    s.age,
    s.age_class,
    s.birth_year_class,
    s.division,
    s.weight_class_kg,
    s.bodyweight_kg,
    s.tested,
    s.squat1_kg,
    s.squat2_kg,
    s.squat3_kg,
    s.squat4_kg,
    s.best3_squat_kg,
    s.bench1_kg,
    s.bench2_kg,
    s.bench3_kg,
    s.bench4_kg,
    s.best3_bench_kg,
    s.deadlift1_kg,
    s.deadlift2_kg,
    s.deadlift3_kg,
    s.deadlift4_kg,
    s.best3_deadlift_kg,
    s.total_kg,
    s.place,
    s.dots,
    s.wilks,
    s.glossbrenner,
    s.goodlift
FROM stg_powerlifting s
JOIN dim_lifters dl
    ON dl.name = s.name
JOIN dim_meets dm
    ON dm.meet_date         IS NOT DISTINCT FROM s.meet_date
   AND dm.meet_name         IS NOT DISTINCT FROM s.meet_name
   AND dm.federation        IS NOT DISTINCT FROM s.federation
   AND dm.meet_country      IS NOT DISTINCT FROM s.meet_country
   AND dm.meet_state        IS NOT DISTINCT FROM s.meet_state
   AND dm.meet_town         IS NOT DISTINCT FROM s.meet_town;



--- insert values to fact_results table

INSERT INTO fact_results (
    lifter_id,
    meet_id,
    event,
    equipment,
    age,
    age_class,
    birth_year_class,
    division,
    weight_class_kg,
    bodyweight_kg,
    tested,
    squat1_kg,
    squat2_kg,
    squat3_kg,
    squat4_kg,
    best3_squat_kg,
    bench1_kg,
    bench2_kg,
    bench3_kg,
    bench4_kg,
    best3_bench_kg,
    deadlift1_kg,
    deadlift2_kg,
    deadlift3_kg,
    deadlift4_kg,
    best3_deadlift_kg,
    total_kg,
    place,
    dots,
    wilks,
    glossbrenner,
    goodlift
)
SELECT
    dl.lifter_id,
    dm.meet_id,
    s.event,
    s.equipment,
    s.age,
    s.age_class,
    s.birth_year_class,
    s.division,
    s.weight_class_kg,
    s.bodyweight_kg,
    s.tested,
    s.squat1_kg,
    s.squat2_kg,
    s.squat3_kg,
    s.squat4_kg,
    s.best3_squat_kg,
    s.bench1_kg,
    s.bench2_kg,
    s.bench3_kg,
    s.bench4_kg,
    s.best3_bench_kg,
    s.deadlift1_kg,
    s.deadlift2_kg,
    s.deadlift3_kg,
    s.deadlift4_kg,
    s.best3_deadlift_kg,
    s.total_kg,
    s.place,
    s.dots,
    s.wilks,
    s.glossbrenner,
    s.goodlift
FROM stg_powerlifting s
JOIN dim_lifters dl
    ON dl.name = s.name
JOIN dim_meets dm
    ON dm.meet_date                  = s.meet_date
   AND dm.meet_name                  = s.meet_name
   AND dm.federation                 = s.federation
   AND dm.meet_country               = s.meet_country
   AND COALESCE(dm.meet_state, '')   = COALESCE(s.meet_state, '')
   AND COALESCE(dm.meet_town, '')    = COALESCE(s.meet_town, '');



--- create indexes on lifter_id, meet_id, equipment and event columns

CREATE INDEX IF NOT EXISTS idx_fact_results_lifter_id
    ON fact_results (lifter_id);

CREATE INDEX IF NOT EXISTS idx_fact_results_meet_id
    ON fact_results (meet_id);

CREATE INDEX IF NOT EXISTS idx_fact_results_equipment_event
    ON fact_results (equipment, event);