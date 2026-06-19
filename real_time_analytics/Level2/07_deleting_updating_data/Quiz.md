1. 2.42

2. 2.6

3. In ClickHouse, parts are immutable files, which means changing or deleting a value in a column is not immediately applied to the underlying column files in the part.[True]

4. Which of the following are different techniques to deal with updates and deletes in ClickHouse. (Select all that apply)
[x] ReplacingMergeTree
[x] CollapsingMergeTree
[x] Lightweight deletes and updates (Async `delete from` which flags rows as deleted instantly without waiting for a full merge, as well as the `alter table .. update` mutations)

5. The only way to delete or update rows in ClickHouse is by using heavyweight mutations [False]
(You can bypass mutations by using specialized engines like ReplacingMergeTree or CollapsingMergeTree, additionaly CH supports lightweight deletes)

6. Which of the following is the most effective and efficient way to update rows in ClickHouse?
[x] Use lightweight updates (patch parts)

7. How do lightweight deletes work in ClickHouse?
[x] It marks deleted rows using a special hidden column and filters them at query time  

8. How does ReplacingMergeTree handle duplicate records?
[x] It removes duplicate rows (rows with the same sort key), keeping the last row inserted

9. Which command is used to force a merge in ClickHouse and should be rarely used?
[x] OPTIMIZE TABLE ...

10. Which of the following SQL commands is used to view the status of mutations in ClickHouse?
[x] SELECT * FROM system.mutations