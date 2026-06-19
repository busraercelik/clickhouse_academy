-- 1
SELECT * 
FROM s3('https://learnclickhouse.s3.us-east-2.amazonaws.com/datasets/mortgage_rates.csv','CSV');

/*
Define a Dictionary that satisfies the following requirements:

a. The name is uk_mortgage_rates
b. Use DateTime64 for the date column
c. Use Decimal32(2) for variable, fixed and bank columns
d. Use the date as the PRIMARY KEY
e. Use COMPLEX_KEY_HASHED for the layout
f. Set the lifetime to one month (2628000000 seconds)
g. If you are not using ClickHouse Cloud, use the following setting: date_time_input_format = 'best_effort'
*/
-- DDL IMPLEMENTATION
-- 2
CREATE DICTIONARY uk_mortgage_rates (
    date DateTime64,
    variable Decimal32(2),
    fixed Decimal32(2),
    bank Decimal32(2)
)
PRIMARY KEY date
SOURCE(
  HTTP(
   url 'https://learnclickhouse.s3.us-east-2.amazonaws.com/datasets/mortgage_rates.csv'
   format 'CSVWithNames'
  )
)
LAYOUT(COMPLEX_KEY_HASHED())
LIFETIME(2628000000)
SETTINGS(date_time_input_format = 'best_effort');

-- QUERY DICTIONARIES
--Check the rows in your dictionary to see if it worke
-- 3 
SELECT * FROM uk_mortgage_rates;


/*
Let's try to find a correlation between the volume of properties sold and the interest rate. Using the uk_prices_3 table, write a query that returns the number of properties sold per month along with the variable interest rate for that month. You should get back 220 rows - one for each month in the dictionary.

1. Count properties sold per month from uk_prices_3.
2. Look up the variable mortgage rate for that month from the dictionary uk_mortgage_rates.
3. Return one row per month (220 rows).
*/
-- This creates an alias named month
-- 4
WITH
    toStartOfMonth(uk_prices_3.date) AS month
SELECT
    month,
    count(),
    any(variable),
FROM uk_prices_3
JOIN uk_mortgage_rates
ON month = toStartOfMonth(uk_mortgage_rates.date)
GROUP BY month;



/*
It's not obvious if there is a correlation or not. Try running the previous query again, but sort the results by the volume of property sold descending. Which date had the highest volume of properties sold?
*/
-- 5
WITH
    toStartOfMonth(uk_prices_3.date) AS month
SELECT
    month,
    count(),
    any(variable),
FROM uk_prices_3
JOIN uk_mortgage_rates
ON month = toStartOfMonth(uk_mortgage_rates.date)
GROUP BY month
ORDER BY 2 DESC;

/*
It is hard to tell just by looking at the numbers, so let's use a more scientific approach. Using the query from step 4 as a subquery, use the corr function on the count() and variable columns returned from that query in step 4. (You will have to convert the Decimal32 values to Float32.)
*/
-- 6
SELECT
    corr(toFloat32(count),toFloat32(variable))
FROM (
    WITH
        toStartOfMonth(uk_prices_3.date) AS month
    SELECT
        month,
        count() AS count,
        any(variable) AS variable
    FROM uk_prices_3
    JOIN uk_mortgage_rates
    ON month = toStartOfMonth(uk_mortgage_rates.date)
    GROUP BY month
);


-- 7 
SELECT
    corr(toFloat32(count),toFloat32(fixed))
FROM (
    WITH
        toStartOfMonth(uk_prices_3.date) AS month
    SELECT
        month,
        count() AS count,
        any(fixed) AS fixed
    FROM uk_prices_3
    JOIN uk_mortgage_rates
    ON month = toStartOfMonth(uk_mortgage_rates.date)
    WHERE month >= toDate('2000-01-01')
    GROUP BY month
);