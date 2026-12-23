DROP TABLE IF EXISTS population_raw;
CREATE TABLE population_raw (
    pref_code CHAR(2),
    pref_name VARCHAR(10),
    age_group VARCHAR(100),
    era VARCHAR(3),
    wareki_year INT,
    year INT,
    pop_total INT,
    pop_male INT,
    pop_female INT

);