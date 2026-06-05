1. SELECT toYYYYMM(toDate('2025-04-15));
Answer : 202504

2. CH supports Common Table Expressions (CTEs)
Answer: True

3. What is the function to find position of a substring within a string in CH
Answer: position()

```sql
SELECT position('Manchester City Centre', 'City'); -- 12
```
4. What does topK function returns? 
Answer: The approximate top K most frequently occuring values of a column

5. What function is used to calculate the 90th percentile of a dataset in CH?
Answer: quantile()

```sql
SELECT quantile(0.9)(price) AS p90_price
FROM uk_prices_3;
```

6. What function is used to unfold an array into multiple rows in CH?
Answer: arrayJoin()

```sql
SELECT arrayJoin([1, 2, 3]) AS value;
```