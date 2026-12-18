--- create table dim_meets - unique id and meeting name & date

CREATE TABLE dim_meets (
    meet_id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    meet_date         DATE,
    meet_name         TEXT,
    federation        TEXT,
    parent_federation TEXT,
    meet_country      TEXT,
    meet_state        TEXT,
    meet_town         TEXT,
    sanctioned        TEXT
);

--- insert values to dim_meets table

INSERT INTO dim_meets (
    meet_date,
    meet_name,
    federation,
    parent_federation,
    meet_country,
    meet_state,
    meet_town,
    sanctioned
)
SELECT DISTINCT ON (
    meet_date,
    meet_name,
    federation,
    meet_country,
    meet_state,
    meet_town
)
    meet_date,
    meet_name,
    federation,
    parent_federation,
    meet_country,
    meet_state,
    meet_town,
    sanctioned
FROM stg_powerlifting
WHERE meet_date IS NOT NULL
  AND meet_name IS NOT NULL
ORDER BY
    meet_date,
    meet_name,
    federation,
    meet_country,
    meet_state,
    meet_town,
    (parent_federation IS NOT NULL) DESC,
    (sanctioned IS NOT NULL) DESC;



