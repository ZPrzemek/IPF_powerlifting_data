--- create RAW (stage) table stg_powerlifting

CREATE TABLE stg_powerlifting (
    name TEXT,
    sex TEXT,
    event TEXT,
    equipment TEXT,
    age NUMERIC(5, 1),
    age_class TEXT,
    birth_year_class TEXT,
    division TEXT,
    bodyweight_kg NUMERIC(6, 2),
    weight_class_kg TEXT,
    squat1_kg NUMERIC(6, 2),
    squat2_kg NUMERIC(6, 2),
    squat3_kg NUMERIC(6, 2),
    squat4_kg NUMERIC(6, 2),
    best3_squat_kg NUMERIC(6, 2),
    bench1_kg NUMERIC(6, 2),
    bench2_kg NUMERIC(6, 2),
    bench3_kg NUMERIC(6, 2),
    bench4_kg NUMERIC(6, 2),
    best3_bench_kg NUMERIC(6, 2),
    deadlift1_kg NUMERIC(6, 2),
    deadlift2_kg NUMERIC(6, 2),
    deadlift3_kg NUMERIC(6, 2),
    deadlift4_kg NUMERIC(6, 2),
    best3_deadlift_kg NUMERIC(6, 2),
    total_kg NUMERIC(7, 2),
    place TEXT,
    dots NUMERIC(7, 2),
    wilks NUMERIC(7, 2),
    glossbrenner NUMERIC(7, 2),
    goodlift NUMERIC(7, 2),
    tested TEXT,
    country TEXT,
    state TEXT,
    federation TEXT,
    parent_federation TEXT,
    meet_date DATE,
    meet_country TEXT,
    meet_state TEXT,
    meet_town TEXT,
    meet_name TEXT,
    sanctioned TEXT
)


--- import data from csv file powerlifting_2011.csv to stg_powerlifting

COPY stg_powerlifting (
    name, sex, event, equipment, age, age_class, birth_year_class, division,
    bodyweight_kg, weight_class_kg, squat1_kg, squat2_kg, squat3_kg, squat4_kg,
    best3_squat_kg, bench1_kg, bench2_kg, bench3_kg, bench4_kg, best3_bench_kg,
    deadlift1_kg, deadlift2_kg, deadlift3_kg, deadlift4_kg, best3_deadlift_kg,
    total_kg, place, dots, wilks, glossbrenner, goodlift, tested, country,
    state, federation, parent_federation, meet_date, meet_country, meet_state,
    meet_town, meet_name, sanctioned
)
FROM '/Users/user/Desktop/powerlifting_project/powerlifting_2011.csv'
WITH (FORMAT csv, HEADER true, NULL '');


---- data import werification 
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT name) AS distinct_names,
    COUNT(DISTINCT meet_name || '|' || meet_date::TEXT || '|' || COALESCE(meet_town, '')) AS distinct_meets,
    COUNT(*) FILTER (WHERE name IS NULL OR TRIM(name) = '') AS missing_name,
    COUNT(*) FILTER (WHERE meet_date IS NULL) AS missing_meet_date,
    COUNT(*) FILTER (WHERE total_kg IS NULL) AS null_total_kg,
    MIN(meet_date) AS min_date,
    MAX(meet_date) AS max_date
FROM stg_powerlifting;


---- all rows from csv file imported




