------- DATA SOURCE -------
-- create a table to store the s3 data
CREATE TABLE tmp ENGINE = Memory AS
SELECT *
FROM s3(
    'https://learn-clickhouse.s3.us-east-2.amazonaws.com/uk_property_prices/uk_prices.csv.zst',
    'CSV'
);

-- show the structure of the table, now you can create a new table (uk_prices_1) with the correct data types
SHOW CREATE TABLE tmp;


-- read data from S3 and insert into the uk_prices_1 table
INSERT INTO uk_prices_1
SELECT
    id,
    price,
    parseDateTimeBestEffort(date),
    postcode,
    type,
    is_new,
    duration,
    addr1,
    addr2,
    street,
    locality,
    town,
    district,
    county,
    column15,
    column16
FROM s3(
    'https://learn-clickhouse.s3.us-east-2.amazonaws.com/uk_property_prices/uk_prices.csv.zst',
    'CSV',
    '
    id Nullable(String),
    price Nullable(String),
    date String,
    postcode Nullable(String),
    type Nullable(String),
    is_new Nullable(String),
    duration Nullable(String),
    addr1 Nullable(String),
    addr2 Nullable(String),
    street Nullable(String),
    locality Nullable(String),
    town Nullable(String),
    district Nullable(String),
    county Nullable(String),
    column15 Nullable(String),
    column16 Nullable(String)
    '
);


CREATE TABLE uk_prices_2
(
    `id` Nullable(String),
    `price` Nullable(String),
    `date` DateTime,
    `postcode` String,
    `type` Nullable(String),
    `is_new` Nullable(String),
    `duration` Nullable(String),
    `addr1` Nullable(String),
    `addr2` Nullable(String),
    `street` Nullable(String),
    `locality` Nullable(String),
    `town` Nullable(String),
    `district` Nullable(String),
    `county` Nullable(String),
    `column15` Nullable(String),
    `column16` Nullable(String)
)
ENGINE = MergeTree
PRIMARY KEY (postcode, date);

INSERT INTO uk_prices_2
    SELECT * FROM uk_prices_1;


-- remove the curly braces from the id column
SELECT 
    id,
    replaceRegexpAll(id,'[{}]','')
FROM uk_prices_2
LIMIT 100;


-- split the postcode column into two columns using the space as a delimiter
WITH
    splitByChar(' ', postcode) AS postcodes
SELECT
    postcodes[1] AS postcode1,
    postcodes[2] AS postcode2
FROM uk_prices_2
WHERE postcode != ''
LIMIT 100;


-- count the unique values in the two new postcode columns (LowCardinality can be used here)
SELECT
    uniq(postcode1),
    uniq(postcode2)
FROM (
    WITH
    splitByChar(' ', postcode) AS postcodes
    SELECT
        postcodes[1] AS postcode1,
        postcodes[2] AS postcode2
    FROM uk_prices_2
    WHERE postcode != ''
);


-- run the uniq function on the columns where you want to check if those can be LowCardinality data type
-- town, district and county can be LowCardinality data types (less than 10,000 unique values)
SELECT 
    uniq(postcode),
    uniq(addr1),
    uniq(addr2),
    uniq(street),
    uniq(locality),
    uniq(town),
    uniq(district),
    uniq(county) 
FROM uk_prices_2;


-- create table uk_prices_3
-- ClickHouse primary keys are for skipping, not uniqueness
-- queries filter on both columns
-- composite key reduces scanned granules drastically
CREATE TABLE default.uk_prices_3
(
    `id` UUID,
    `price` UInt32,
    `date` DateTime,
    `postcode1` LowCardinality(String),
    `postcode2` LowCardinality(String),
    `type` Enum8('terraced' = 1, 'semi-detached' = 2, 'detached' = 3, 'flat' = 4, 'other' = 0),
    `is_new` UInt8,
    `duration` Enum8('freehold' = 1, 'leasehold' = 2, 'unknown' = 0),
    `addr1` String,
    `addr2` String,
    `street` String,
    `locality` String,
    `town` LowCardinality(String),
    `district` LowCardinality(String),
    `county` LowCardinality(String)
)
ENGINE = MergeTree
PRIMARY KEY (postcode1, postcode2)
SETTINGS index_granularity = 8192


-- transform the data and insert into the new table (uk_prices_3)
INSERT INTO uk_prices_3
    WITH
        splitByChar(' ', postcode) AS postcodes
    SELECT
        replaceRegexpAll(id,'[{}]','') AS id,
        toUInt32(price) AS price,
        date,
        postcodes[1] AS postcode1,
        postcodes[2] AS postcode2,
        transform(type, ['T', 'S', 'D', 'F', 'O'], ['terraced', 'semi-detached', 'detached', 'flat', 'other'],'other') AS type,
        is_new = 'Y' AS is_new,
        transform(duration, ['F', 'L', 'U'], ['freehold', 'leasehold', 'unknown'],'unknown') AS duration,
        addr1,
        addr2,
        street,
        locality,
        town,
        district,
        county
    FROM uk_prices_2;


-- should have 30M rows
SELECT count() FROM uk_prices_3;


-- disk space comparison between the tables
SELECT
    table,
    formatReadableSize(sum(data_compressed_bytes)) AS compressed_size,
    formatReadableSize(sum(data_uncompressed_bytes)) AS uncompressed_size
FROM system.parts
WHERE table ilike 'uk_prices_%' AND active = 1
GROUP BY table
ORDER BY table;

-- most expensive properties in 25 towns. Notice it requires a full table scan
SELECT 
    town,
    max(price)
FROM uk_prices_3
GROUP BY town 
ORDER BY 2 DESC
LIMIT 25;


-- This query computes the average and maximum price of all properties within the given postcode1 and postcode2. 
-- Notice it only processes 1 - 6 granules (reduced scanned granules - bunch of rows)
EXPLAIN indexes = 1
SELECT
    avg(price),
    max(price) 
FROM uk_prices_3 
WHERE postcode1 = 'BD16'
AND postcode2 = '1AE';

-- Notice how many rows need to be processed when only the second column of the primary key is used in the WHERE clause (it is over half the dataset):
SELECT
    avg(price),
    max(price) 
FROM uk_prices_3 
WHERE postcode2 = '1AE';
