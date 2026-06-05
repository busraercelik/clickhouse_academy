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


-- 7. What is the address of the most expensive property in the dataset?
SELECT
    addr1,
    addr2,
    street,
    town
FROM uk_prices_3
ORDER BY price DESC 
LIMIT 1;


-- 8. average price of properties for each type, distinct values of type : detached, semi-detached, terraced, flat, other,
SELECT
    type,
    avg(price) AS avg_price
FROM uk_prices_3
GROUP BY type;

SELECT
    avgIf(price, type = 'detached') AS detached_avg_price,
    avgIf(price, type = 'semi-detached') AS semi_detached_avg_price,
    avgIf(price, type = 'terraced') AS terraced_avg_price,
    avgIf(price, type = 'flat') AS flat_avg_price,
    avgIf(price, type = 'other') AS other_avg_price
FROM uk_prices_3;


-- 9.Sum of the price of all properties sold in conties of Avon, Essex, Devon, Kent and Cornwall in the year 2024?
SELECT
    sum(price) AS total
FROM uk_prices_3
WHERE
    county IN ['AVON','ESSEX','DEVON','KENT','CORNWALL']
    AND
    date >= toDate('2024-01-01') AND date <= toDate('2024-12-31');


-- 10. Average price of properties sold per month from 2005 to 2010?
SELECT
    toStartOfMonth(date) AS month,
    avg(price) AS avg_price
FROM uk_prices_3
WHERE date >= '2005-01-01'
  AND date < '2011-01-01'
GROUP BY month
ORDER BY month;


-- 11. How many properties are sold in Liverpool each day in 2020?
SELECT
    toStartOfDay(date) AS day,
    count()
FROM uk_prices_3
WHERE
    town = 'LIVERPOOL'
    AND date >= toDate('2020-01-01') AND date <= toDate('2020-12-31')
GROUP BY day
ORDER BY day ASC;

-- 12. most expensive property in each town divided by the price of the most expensive property in entire dataset.
WITH (
    SELECT max(price)
    FROM uk_prices_3
) AS overall_max
SELECT
    town,
    max(price) / overall_max
FROM uk_prices_3
GROUP BY town
ORDER BY 2 DESC;
