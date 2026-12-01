-- AMAZON PRIME VIDEO CONTENT ANALYSIS

-- Workflow:
-- 1. Create database and import raw data
-- 2. Perform initial data-quality checks
-- 3. Create and clean a working table
-- 4. Validate release years and standardize duration
-- 5. Perform final data-quality checks
-- 6. Conduct exploratory data analysis (EDA)
-- ============================================================


-- ============================================================
-- 1. DATABASE SETUP AND DATA IMPORT
-- ============================================================

CREATE DATABASE IF NOT EXISTS amazon_prime_db;
USE amazon_prime_db;

CREATE TABLE amazon_prime (
    show_id VARCHAR(10),
    content_type VARCHAR(20),
    title VARCHAR(255),
    director TEXT,
    cast_members TEXT,
    country VARCHAR(255),
    date_added VARCHAR(255),
    release_year INT,
    rating VARCHAR(20),
    duration VARCHAR(50),
    listed_in VARCHAR(255),
    content_description TEXT
);

-- Enable local file import if required by your MySQL configuration
SET GLOBAL local_infile = 1;

-- Replace the file path below with your own CSV file location
LOAD DATA LOCAL INFILE 'D:/Prime Video/amazon_prime_titles.csv'
INTO TABLE amazon_prime
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    show_id,
    content_type,
    title,
    director,
    cast_members,
    country,
    date_added,
    release_year,
    rating,
    duration,
    listed_in,
    content_description
);


-- ============================================================
-- 2. INITIAL DATA QUALITY CHECKS
-- ============================================================

-- Confirm import and total row count
SELECT COUNT(*) AS total_rows
FROM amazon_prime;

-- Check table structure
DESCRIBE amazon_prime;

-- Check missing values across the dataset
SELECT
    SUM(CASE WHEN show_id IS NULL OR TRIM(show_id) = '' THEN 1 ELSE 0 END) AS missing_show_id,
    SUM(CASE WHEN content_type IS NULL OR TRIM(content_type) = '' THEN 1 ELSE 0 END) AS missing_content_type,
    SUM(CASE WHEN title IS NULL OR TRIM(title) = '' THEN 1 ELSE 0 END) AS missing_title,
    SUM(CASE WHEN director IS NULL OR TRIM(director) = '' THEN 1 ELSE 0 END) AS missing_director,
    SUM(CASE WHEN cast_members IS NULL OR TRIM(cast_members) = '' THEN 1 ELSE 0 END) AS missing_cast,
    SUM(CASE WHEN country IS NULL OR TRIM(country) = '' THEN 1 ELSE 0 END) AS missing_country,
    SUM(CASE WHEN date_added IS NULL OR TRIM(date_added) = '' THEN 1 ELSE 0 END) AS missing_date_added,
    SUM(CASE WHEN release_year IS NULL THEN 1 ELSE 0 END) AS missing_release_year,
    SUM(CASE WHEN rating IS NULL OR TRIM(rating) = '' THEN 1 ELSE 0 END) AS missing_rating,
    SUM(CASE WHEN duration IS NULL OR TRIM(duration) = '' THEN 1 ELSE 0 END) AS missing_duration,
    SUM(CASE WHEN listed_in IS NULL OR TRIM(listed_in) = '' THEN 1 ELSE 0 END) AS missing_genre,
    SUM(CASE WHEN content_description IS NULL OR TRIM(content_description) = '' THEN 1 ELSE 0 END) AS missing_description
FROM amazon_prime;

-- Check duplicate show IDs
SELECT show_id, COUNT(*) AS duplicate_count
FROM amazon_prime
GROUP BY show_id
HAVING COUNT(*) > 1;

-- Check completely identical records
SELECT
    show_id, content_type, title, director, cast_members, country,
    date_added, release_year, rating, duration, listed_in,
    content_description,
    COUNT(*) AS duplicate_count
FROM amazon_prime
GROUP BY
    show_id, content_type, title, director, cast_members, country,
    date_added, release_year, rating, duration, listed_in,
    content_description
HAVING COUNT(*) > 1;

-- Validate release year range
SELECT
    MIN(release_year) AS earliest_release_year,
    MAX(release_year) AS latest_release_year
FROM amazon_prime;

SELECT show_id, title, release_year
FROM amazon_prime
WHERE release_year < 1900
   OR release_year > YEAR(CURDATE());

-- Check content types
SELECT content_type, COUNT(*) AS total_titles
FROM amazon_prime
GROUP BY content_type;


-- ============================================================
-- 3. CREATE CLEANED WORKING TABLE
-- ============================================================

CREATE TABLE amazon_prime_cleaned AS
SELECT *
FROM amazon_prime;

SELECT * FROM amazon_prime_cleaned;

-- Confirm row count matches raw data
SELECT
    (SELECT COUNT(*) FROM amazon_prime) AS raw_rows,
    (SELECT COUNT(*) FROM amazon_prime_cleaned) AS cleaned_rows;


-- ============================================================
-- 4. BASIC TEXT CLEANING
-- ============================================================

SET SQL_SAFE_UPDATES = 0;

-- Remove leading and trailing spaces from important text columns
UPDATE amazon_prime_cleaned
SET
    show_id = TRIM(show_id),
    content_type = TRIM(content_type),
    title = TRIM(title),
    director = TRIM(director),
    cast_members = TRIM(cast_members),
    country = TRIM(country),
    rating = TRIM(rating),
    duration = TRIM(duration),
    listed_in = TRIM(listed_in);

-- Replace missing categorical values with Unknown
-- date_added and content_description are intentionally left unchanged
UPDATE amazon_prime_cleaned
SET director = 'Unknown'
WHERE director IS NULL OR director = '';

UPDATE amazon_prime_cleaned
SET cast_members = 'Unknown'
WHERE cast_members IS NULL OR cast_members = '';

UPDATE amazon_prime_cleaned
SET country = 'Unknown'
WHERE country IS NULL OR country = '';

UPDATE amazon_prime_cleaned
SET rating = 'Unknown'
WHERE rating IS NULL OR rating = '';

-- Check possible encoding issues without modifying the source values
SELECT show_id, title, director, cast_members
FROM amazon_prime_cleaned
WHERE title LIKE '%Ã%'
   OR title LIKE '%â%'
   OR director LIKE '%Ã%'
   OR director LIKE '%â%'
   OR cast_members LIKE '%Ã%'
   OR cast_members LIKE '%â%';


-- ============================================================
-- 5. RELEASE YEAR VALIDATION
-- ============================================================

SELECT COUNT(*) AS missing_release_year
FROM amazon_prime_cleaned
WHERE release_year IS NULL OR release_year = 0;

SELECT
    content_type,
    MIN(release_year) AS earliest_year,
    MAX(release_year) AS latest_year
FROM amazon_prime_cleaned
GROUP BY content_type;


-- ============================================================
-- 6. DURATION STANDARDIZATION
-- ============================================================

-- Inspect duration consistency by content type
SELECT
    content_type,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE duration IS NULL OR duration = '' OR duration = '0 min'
GROUP BY content_type;

-- Add numeric duration and duration unit columns
ALTER TABLE amazon_prime_cleaned
ADD COLUMN duration_value INT,
ADD COLUMN duration_unit VARCHAR(20);

-- Extract numeric duration only when a valid duration exists
UPDATE amazon_prime_cleaned
SET duration_value =
    CASE
        WHEN duration REGEXP '^[0-9]+ ' THEN
            CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED)
        ELSE NULL
    END;

-- Standardize duration unit
UPDATE amazon_prime_cleaned
SET duration_unit =
    CASE
        WHEN duration LIKE '%min%' THEN 'Minutes'
        WHEN duration LIKE '%Season%' THEN 'Seasons'
        ELSE NULL
    END;

-- Validate Movie and TV Show duration logic
SELECT show_id, title, content_type, duration
FROM amazon_prime_cleaned
WHERE (content_type = 'Movie' AND duration LIKE '%Season%')
   OR (content_type = 'TV Show' AND duration LIKE '%min%');

-- Check unreasonable duration values
SELECT show_id, title, duration, duration_value
FROM amazon_prime_cleaned
WHERE (content_type = 'Movie'
       AND duration_unit = 'Minutes'
       AND (duration_value <= 0 OR duration_value > 1000))
   OR (content_type = 'TV Show'
       AND duration_unit = 'Seasons'
       AND (duration_value <= 0 OR duration_value > 50));


-- ============================================================
-- 7. FINAL DATA QUALITY CHECK
-- ============================================================

-- Check for duplicate IDs
SELECT show_id, COUNT(*) AS duplicate_count
FROM amazon_prime_cleaned
GROUP BY show_id
HAVING COUNT(*) > 1;

-- Final missing-value summary
SELECT
    SUM(CASE WHEN show_id IS NULL OR show_id = '' THEN 1 ELSE 0 END) AS missing_show_id,
    SUM(CASE WHEN content_type IS NULL OR content_type = '' THEN 1 ELSE 0 END) AS missing_content_type,
    SUM(CASE WHEN title IS NULL OR title = '' THEN 1 ELSE 0 END) AS missing_title,
    SUM(CASE WHEN director = 'Unknown' THEN 1 ELSE 0 END) AS unknown_director,
    SUM(CASE WHEN cast_members = 'Unknown' THEN 1 ELSE 0 END) AS unknown_cast,
    SUM(CASE WHEN country = 'Unknown' THEN 1 ELSE 0 END) AS unknown_country,
    SUM(CASE WHEN rating = 'Unknown' THEN 1 ELSE 0 END) AS unknown_rating,
    SUM(CASE WHEN release_year IS NULL THEN 1 ELSE 0 END) AS missing_release_year
FROM amazon_prime_cleaned;

-- Final row count
SELECT COUNT(*) AS final_cleaned_rows
FROM amazon_prime_cleaned;


-- ============================================================
-- 8. EXPLORATORY DATA ANALYSIS
-- ============================================================

-- 8.1 Movies vs TV Shows
SELECT
    content_type,
    COUNT(*) AS total_titles,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM amazon_prime_cleaned),
        2
    ) AS percentage
FROM amazon_prime_cleaned
GROUP BY content_type
ORDER BY total_titles DESC;


-- 8.2 Content released by year
SELECT
    release_year,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
GROUP BY release_year
ORDER BY release_year DESC;


-- 8.3 Movies and TV Shows by release year
SELECT
    release_year,
    content_type,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
GROUP BY release_year, content_type
ORDER BY release_year DESC, content_type;


-- 8.4 Movie duration statistics
SELECT
    MIN(duration_value) AS shortest_movie_minutes,
    MAX(duration_value) AS longest_movie_minutes,
    ROUND(AVG(duration_value), 2) AS average_movie_duration
FROM amazon_prime_cleaned
WHERE content_type = 'Movie'
  AND duration_unit = 'Minutes'
  AND duration_value > 0;


-- 8.5 TV Show season statistics
SELECT
    MIN(duration_value) AS minimum_seasons,
    MAX(duration_value) AS maximum_seasons,
    ROUND(AVG(duration_value), 2) AS average_seasons
FROM amazon_prime_cleaned
WHERE content_type = 'TV Show'
  AND duration_unit = 'Seasons'
  AND duration_value > 0;


-- 8.6 TV Show season distribution
SELECT
    duration_value AS seasons,
    COUNT(*) AS total_tv_shows
FROM amazon_prime_cleaned
WHERE content_type = 'TV Show'
  AND duration_unit = 'Seasons'
  AND duration_value > 0
GROUP BY duration_value
ORDER BY duration_value;


-- 8.7 Rating distribution
SELECT
    rating,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
GROUP BY rating
ORDER BY total_titles DESC;


-- 8.8 Rating distribution by content type
SELECT
    content_type,
    rating,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
GROUP BY content_type, rating
ORDER BY content_type, total_titles DESC;


-- 8.9 Top country entries
-- Note: multi-country entries remain grouped as stored in the original dataset.
SELECT
    country,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE country <> 'Unknown'
GROUP BY country
ORDER BY total_titles DESC
LIMIT 10;


-- 8.10 Count titles with multiple countries
SELECT COUNT(*) AS multi_country_titles
FROM amazon_prime_cleaned
WHERE country LIKE '%,%';


-- 8.11 Top genre combinations
-- Note: listed_in contains multiple genres for many titles, so this
-- analysis uses the original genre combinations.
SELECT
    listed_in,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE listed_in IS NOT NULL
  AND listed_in <> ''
GROUP BY listed_in
ORDER BY total_titles DESC
LIMIT 10;


-- 8.12 Count titles with multiple genres
SELECT COUNT(*) AS multi_genre_titles
FROM amazon_prime_cleaned
WHERE listed_in LIKE '%,%';


-- 8.13 Top directors by number of titles
-- Multiple-director records are treated as stored in the dataset.
SELECT
    director,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE director <> 'Unknown'
GROUP BY director
ORDER BY total_titles DESC
LIMIT 10;


-- 8.14 Top country entries by content type
SELECT
    content_type,
    country,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE country <> 'Unknown'
GROUP BY content_type, country
ORDER BY content_type, total_titles DESC;


-- 8.15 Top genre combinations by content type
SELECT
    content_type,
    listed_in,
    COUNT(*) AS total_titles
FROM amazon_prime_cleaned
WHERE listed_in IS NOT NULL
  AND listed_in <> ''
GROUP BY content_type, listed_in
ORDER BY content_type, total_titles DESC;

