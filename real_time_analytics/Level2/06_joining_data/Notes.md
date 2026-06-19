> In CH joins, you put the smaller table on the right.
Table on the right get mapped into memory.
So, it is going to be easier to do with the smaller table.

```sql
SELECT 
    m.name AS nae,
    g.genre AS genre
FROM movies AS m
INNER JOIN genres AS g ON m.id = g.movie_id
ORDER BY
    m.year DESC,
    m.name ASC,
    m.genre ASC;
```

- movies -> is the left table
- genres -> is the right table 

### What if my tables have billions of rows? 
CH has 6 different join algorithms.

### How to specify the JOIN algorithm?
```sql
SELECT *
FROM actors AS a
JOIN roles AS r ON a.id = r.actor_id
SETTINGS join_algorithm = 'grace_hash'
```

### HASH JOINS
Right hand table is hashed into memory.
Lookups can be very fast.
`hash` and `parallel_hash` has to fit into memory.

- hash
- parallel_hash
- grace_hash

### SORT-MERGE JOINS
They require the joined data to be sorted first. 
- full_sorting_merge: both tables are sorted before joining
- partial_merge: right-hand table is sorted before joining



