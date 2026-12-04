-- Session 12: Common Table Expressions (CTEs)
-- Database: two_wheeler_db

USE two_wheeler_db;

-- Task 1: Create yearly_resales table with 21 rows (3 fictional brands x 7 years: 2019-2025)
DROP TABLE IF EXISTS yearly_resales;
CREATE TABLE yearly_resales (
    sale_year INT NOT NULL,
    brand VARCHAR(60) NOT NULL,
    units_sold INT NOT NULL,
    PRIMARY KEY (sale_year, brand)
);

INSERT INTO yearly_resales (sale_year, brand, units_sold) VALUES
    (2019, 'Zorba',   120),
    (2019, 'Kinetix',  95),
    (2019, 'Veloce',   70),
    (2020, 'Zorba',   135),
    (2020, 'Kinetix', 110),
    (2020, 'Veloce',   85),
    (2021, 'Zorba',   160),
    (2021, 'Kinetix', 140),
    (2021, 'Veloce',  115),
    (2022, 'Zorba',   190),
    (2022, 'Kinetix', 175),
    (2022, 'Veloce',  150),
    (2023, 'Zorba',   240),
    (2023, 'Kinetix', 210),
    (2023, 'Veloce',  195),
    (2024, 'Zorba',   295),
    (2024, 'Kinetix', 260),
    (2024, 'Veloce',  235),
    (2025, 'Zorba',   340),
    (2025, 'Kinetix', 310),
    (2025, 'Veloce',  280);

-- Task 1 query: CTE yearly_totals returning total units_sold per year, sorted by year (7 rows)
WITH yearly_totals AS (
    SELECT
        sale_year,
        SUM(units_sold) AS total_units
    FROM yearly_resales
    GROUP BY sale_year
)
SELECT sale_year, total_units
FROM yearly_totals
ORDER BY sale_year ASC;

-- Task 2: Self-join on yearly_totals to compute YoY growth % rounded to 1 decimal (6 rows)
WITH yearly_totals AS (
    SELECT
        sale_year,
        SUM(units_sold) AS total_units
    FROM yearly_resales
    GROUP BY sale_year
)
SELECT
    cur.sale_year,
    cur.total_units AS current_units,
    prev.total_units AS prev_year_units,
    ROUND(((cur.total_units - prev.total_units) / prev.total_units) * 100, 1) AS yoy_growth_pct
FROM yearly_totals cur
INNER JOIN yearly_totals prev
    ON cur.sale_year = prev.sale_year + 1
ORDER BY cur.sale_year ASC;

-- Task 3: Two CTEs (brand_totals and top_brand) joined to calculate top brand share %
WITH brand_totals AS (
    SELECT
        brand,
        SUM(units_sold) AS total_units
    FROM yearly_resales
    GROUP BY brand
),
top_brand AS (
    SELECT
        brand,
        total_units
    FROM brand_totals
    ORDER BY total_units DESC
    LIMIT 1
)
SELECT
    tb.brand AS top_brand,
    tb.total_units AS top_brand_units,
    SUM(bt.total_units) AS all_brands_units,
    ROUND((tb.total_units / SUM(bt.total_units)) * 100, 2) AS share_pct
FROM top_brand tb
CROSS JOIN brand_totals bt
GROUP BY tb.brand, tb.total_units;

-- Task 4: Recursive CTE for 6-year depreciation table (12% annual drop from 80,000.00; 7 rows)
WITH RECURSIVE depreciation AS (
    SELECT
        0 AS age_years,
        CAST(80000 AS DECIMAL(10, 2)) AS value_inr
    UNION ALL
    SELECT
        age_years + 1,
        CAST(ROUND(value_inr * 0.88, 2) AS DECIMAL(10, 2))
    FROM depreciation
    WHERE age_years < 6
)
SELECT age_years, value_inr
FROM depreciation;
