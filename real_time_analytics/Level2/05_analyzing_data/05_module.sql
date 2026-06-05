-- 1. Find all properties that sold more than 100,000,000 pounds, sorted by descending price.
SELECT *
FROM default.uk_prices_3
WHERE price > 100_000_000
ORDER BY price DESC;

DESCRIBE TABLE default.uk_prices_3;


-- 2. Properties sold over £1M in 2024
SELECT count() AS properties_over_1m_2024
FROM uk_prices_3
WHERE price > 1_000_000
  AND date >= '2024-01-01'
  AND date < '2025-01-01';


-- 3. Number of unique towns
SELECT countDistinct(town) AS no_of_towns
FROM uk_prices_3;

SELECT uniqExact(town)
FROM uk_prices_3;

-- 4. Town with highest number of properties sold
SELECT
    town,
    count() AS total_sales
FROM uk_prices_3
GROUP BY town
ORDER BY total_sales DESC
LIMIT 1;

-- 5. Top 10 towns (excluding London) by sales volume
SELECT
    town,
    count() AS total_sales
FROM uk_prices_3
WHERE town != 'LONDON'
GROUP BY town
ORDER BY total_sales DESC
LIMIT 10;

SELECT topKIf(10)(town, town != 'LONDON')
FROM uk_prices_3;


-- 6. Top 10 most expensive towns (average price)
SELECT
    town,
    formatReadableQuantity(avg(price)) AS avg_price
FROM uk_prices_3
GROUP BY town
ORDER BY avg_price DESC
LIMIT 10;


-- 