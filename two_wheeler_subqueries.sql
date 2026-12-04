-- Session 11: Subqueries (Scalar, Row, Table)
-- Database: two_wheeler_db

DROP DATABASE IF EXISTS two_wheeler_db;
CREATE DATABASE two_wheeler_db;
USE two_wheeler_db;

-- Task 1: Create listings table and insert 20 used two-wheeler listings
CREATE TABLE listings (
    listing_id INT PRIMARY KEY,
    brand VARCHAR(60) NOT NULL,
    model VARCHAR(80) NOT NULL,
    year INT NOT NULL,
    kms_driven INT NOT NULL,
    price_inr DECIMAL(10, 2) NOT NULL,
    city VARCHAR(60) NOT NULL
);

-- 4 fictional brands: Zorba, Kinetix, Veloce, Aether
-- Years: 2016 to 2024 | Prices: 20,000 to 150,000 | 5 cities
-- Cheapest listing (Zorba, 2016 at 20,000) shares brand & year with listing_id 2
INSERT INTO listings (listing_id, brand, model, year, kms_driven, price_inr, city) VALUES
    (1,  'Zorba',   'Zorba Lite 110',   2016, 52000,  20000.00, 'Rajkot'),
    (2,  'Zorba',   'Zorba Pro 125',    2016, 41000,  26000.00, 'Ahmedabad'),
    (3,  'Zorba',   'Zorba City 125',   2018, 34000,  34000.00, 'Surat'),
    (4,  'Zorba',   'Zorba Sprint 150', 2020, 25000,  48000.00, 'Vadodara'),
    (5,  'Zorba',   'Zorba Neo 150',    2022, 14000,  62000.00, 'Gandhinagar'),
    (6,  'Kinetix', 'Kinetix Glide',    2017, 46000,  29000.00, 'Ahmedabad'),
    (7,  'Kinetix', 'Kinetix Spark',    2019, 31000,  45000.00, 'Surat'),
    (8,  'Kinetix', 'Kinetix Zoom',     2021, 19000,  68000.00, 'Rajkot'),
    (9,  'Kinetix', 'Kinetix Bolt',     2023, 11000,  89000.00, 'Vadodara'),
    (10, 'Kinetix', 'Kinetix Apex',     2024,  4500, 112000.00, 'Gandhinagar'),
    (11, 'Veloce',  'Veloce Strada',    2018, 36000,  54000.00, 'Surat'),
    (12, 'Veloce',  'Veloce Corsa',     2020, 22000,  78000.00, 'Ahmedabad'),
    (13, 'Veloce',  'Veloce Velo 200',  2022, 15000, 105000.00, 'Rajkot'),
    (14, 'Veloce',  'Veloce Aero 250',  2023,  8000, 128000.00, 'Gandhinagar'),
    (15, 'Veloce',  'Veloce GT 300',    2024,  3200, 150000.00, 'Vadodara'),
    (16, 'Aether',  'Aether Pulse',     2017, 42000,  38000.00, 'Vadodara'),
    (17, 'Aether',  'Aether Breeze',    2019, 28000,  59000.00, 'Gandhinagar'),
    (18, 'Aether',  'Aether Surge',     2021, 17500,  84000.00, 'Ahmedabad'),
    (19, 'Aether',  'Aether Volt',      2023,  9500, 118000.00, 'Surat'),
    (20, 'Aether',  'Aether Hyper',     2024,  2800, 142000.00, 'Rajkot');

-- Task 2: Listings priced above the overall average price with scalar subquery in SELECT and WHERE
SELECT
    listing_id,
    brand,
    model,
    year,
    price_inr,
    ROUND(price_inr - (SELECT AVG(price_inr) FROM listings), 2) AS gap_from_avg_inr
FROM listings
WHERE price_inr > (SELECT AVG(price_inr) FROM listings)
ORDER BY price_inr DESC;

-- Task 3: Listings sharing the same (brand, year) as the cheapest listing (row subquery; expected >= 2 rows)
SELECT
    listing_id,
    brand,
    model,
    year,
    kms_driven,
    price_inr,
    city
FROM listings
WHERE (brand, year) = (
    SELECT brand, year
    FROM listings
    ORDER BY price_inr ASC
    LIMIT 1
);

-- Task 4: Brands whose rounded average price exceeds the overall average price (derived table in FROM)
SELECT
    brand_stats.brand,
    brand_stats.avg_brand_price
FROM (
    SELECT
        brand,
        ROUND(AVG(price_inr), 2) AS avg_brand_price
    FROM listings
    GROUP BY brand
) AS brand_stats
WHERE brand_stats.avg_brand_price > (SELECT AVG(price_inr) FROM listings)
ORDER BY brand_stats.avg_brand_price DESC;
