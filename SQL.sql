use pandemic;
CREATE TABLE countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(10)
);
INSERT INTO countries (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

CREATE TABLE pandemic_stats (
    stat_id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    year INT NOT NULL,

    number_yaws INT,
    polio_cases INT,
    cases_guinea_worm INT,
    number_rabies INT,
    number_malaria INT,
    number_hiv INT,
    number_tuberculosis INT,
    number_smallpox INT,
    number_cholera_cases INT,

    FOREIGN KEY (country_id) REFERENCES countries(country_id)
);

INSERT INTO pandemic_stats (
    country_id,
    year,
    number_yaws,
    polio_cases,
    cases_guinea_worm,
    number_rabies,
    number_malaria,
    number_hiv,
    number_tuberculosis,
    number_smallpox,
    number_cholera_cases
)
SELECT
    c.country_id,
    r.Year,
    NULLIF(r.Number_yaws, ''),
    NULLIF(r.polio_cases, ''),
    NULLIF(r.cases_guinea_worm, ''),
    NULLIF(r.Number_rabies, ''),
    NULLIF(r.Number_malaria, ''),
    NULLIF(r.Number_hiv, ''),
    NULLIF(r.Number_tuberculosis, ''),
    NULLIF(r.Number_smallpox, ''),
    NULLIF(r.Number_cholera_cases, '')
FROM infectious_cases r
JOIN countries c
    ON r.Entity = c.entity
   AND r.Code = c.code;
   
   
SELECT
    c.country_id,
    c.entity,
    c.code,
    AVG(p.number_rabies) AS avg_rabies,
    MIN(p.number_rabies) AS min_rabies,
    MAX(p.number_rabies) AS max_rabies,
    SUM(p.number_rabies) AS sum_rabies
FROM pandemic_stats p
JOIN countries c
    ON p.country_id = c.country_id
WHERE p.number_rabies IS NOT NULL
GROUP BY c.country_id, c.entity, c.code
ORDER BY avg_rabies DESC
LIMIT 10;


SELECT
    year,
    STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d') AS year_start_date,
    CURDATE() AS today_date,
    TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    ) AS year_diff
FROM pandemic_stats;

DELIMITER //

CREATE FUNCTION year_diff_from_now(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    );
END //

DELIMITER ;
SELECT
    year,
    year_diff_from_now(year) AS year_diff
FROM pandemic_stats;


