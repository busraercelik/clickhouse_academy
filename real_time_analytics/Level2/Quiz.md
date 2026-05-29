1. Every database in ClickHouse has an engine. - True
>The default database engine is Atomic, unless you are using ClickHouse Cloud in which case the default database engine is Replicated.

2. During an INSERT, a missing column of a row is set to NULL. - False
> By default, missing values are set to the default value of the respective data type. For example, missing numbers are set to 0, and missing String columns are set to an empty string.  To set missing values to NULL, use the Nullable data type (e.g. Nullable(String)).

3. In ClickHouse, the PRIMARY KEY determines the uniqueness of a row. - False
> A primary key in ClickHouse is completely different from a primary key in other relational databases - it does not define uniqueness of a row. A primary key in ClickHouse defines the sort order of the data and is one of the most important decisions as you get started. A good rule of thumb is to pick columns that are most frequently searched on.

4. What happens if the PRIMARY KEY of a MergeTree table is not a prefix of the ORDER BY tuple?
- It results in an error message and the table is not created
> The PRIMARY KEY must be a subset of the ORDER BY tuple.

5. Which of the following statements is FALSE about ClickHouse data types?
- You should make all of your columns Nullable to improve performance
> Do not make any column Nullable unless it is necessary for your business logic. Nullable columns can be slower due to the overhead of the extra hidden column that is created for each Nullable column.

6. How does ClickHouse handle primary indexes that do not fit in memory?
- It does not start or crashes
> If your primary index does not fit in memory, ClickHouse will fail to start or crash if it is currently running.

7. Using LowCardinality for String columns that have less than 10,000 unique values will improve query performance and reduce storage costs. - True
> The encoding of the String values reduces storage and increases the performance of both writes and reads.

8. [LAB 4.1 STEP 12] Which of the following statements best explains why that query scanned over half of the table's rows?
- postcode2 is the second column of the primary key, which is helpful in skipping some granules but not as helpful as the first column of the primary key