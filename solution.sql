/*
ФІНАЛЬНИЙ ПРОЄКТ: АНАЛІЗ ПАНДЕМІЙНИХ ДАНИХ
Студент: Стручкова Анастасія

*/

-- 1. ПІДГОТОВКА ТА ЗАВАНТАЖЕННЯ (Виконано через термінал)
-- Створення схеми та вибір її за замовчуванням
CREATE DATABASE IF NOT EXISTS pandemic;
USE pandemic;

/* Зауваження: Таблиця infectious_cases була успішно завантажена 
через LOAD DATA LOCAL INFILE (10,521 записів). 
*/


-- 2. НОРМАЛІЗАЦІЯ ТАБЛИЦІ ДО 3-Ї НОРМАЛЬНОЇ ФОРМИ (3NF)

-- Створюємо таблицю-довідник країн
DROP TABLE IF EXISTS countries;
CREATE TABLE countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(10)
);
-- Наповнюємо таблицю унікальними комбінаціями Entity та Code
INSERT INTO countries (entity, code)
SELECT DISTINCT Entity, Code FROM infectious_cases;

-- Створюємо нормалізовану таблицю з даними (Infectious Cases)
DROP TABLE IF EXISTS normalized_infectious_cases;
CREATE TABLE normalized_infectious_cases AS
SELECT 
    c.id AS country_id,
    ic.Year,
    NULLIF(ic.Number_rabies, '') AS Number_rabies
FROM infectious_cases ic
JOIN countries c ON ic.Entity = c.entity;

-- Перевірка кількості записів для звіту
SELECT COUNT(*) AS total_records_imported FROM infectious_cases;


-- 3. АНАЛІЗ ДАНИХ: СТАТИСТИКА ПО RABIES (СКАЗ)

SELECT 
    c.entity,
    AVG(CAST(nic.Number_rabies AS DOUBLE)) AS avg_rabies,
    MIN(CAST(nic.Number_rabies AS DOUBLE)) AS min_rabies,
    MAX(CAST(nic.Number_rabies AS DOUBLE)) AS max_rabies,
    SUM(CAST(nic.Number_rabies AS DOUBLE)) AS total_sum_rabies
FROM normalized_infectious_cases nic
JOIN countries c ON nic.country_id = c.id
WHERE nic.Number_rabies IS NOT NULL
GROUP BY c.id, c.entity
ORDER BY avg_rabies DESC
LIMIT 10;


-- 4. ПОБУДОВА КОЛОНКИ РІЗНИЦІ В РОКАХ

SELECT 
    Year,
    STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS first_january_date,
    CURDATE() AS current_date_val,
    TIMESTAMPDIFF(YEAR, STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d'), CURDATE()) AS year_difference
FROM normalized_infectious_cases
GROUP BY Year
ORDER BY Year ASC
LIMIT 10;


-- 5. ПОБУДОВА ВЛАСНОЇ ФУНКЦІЇ

DROP FUNCTION IF EXISTS GetYearDiff;

DELIMITER //

CREATE FUNCTION GetYearDiff(input_year INT) 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE result_diff INT;
    SET result_diff = TIMESTAMPDIFF(YEAR, STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'), CURDATE());
    RETURN result_diff;
END //

DELIMITER ;

-- Використання власної функції на даних
SELECT 
    Year, 
    GetYearDiff(Year) AS years_ago 
FROM normalized_infectious_cases 
WHERE Number_rabies IS NOT NULL 
LIMIT 10;