--- create table dim_lifters - unique id and name of lifers

CREATE TABLE dim_lifters (
    lifter_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      TEXT NOT NULL UNIQUE,
    sex       TEXT,
    country   TEXT,
    state     TEXT
);


--- insert data from stg_powerlifting

insert into dim_lifters (name, sex, country, state)
select distinct on (name)
    name,
    sex,
    country,
    state
from stg_powerlifting



