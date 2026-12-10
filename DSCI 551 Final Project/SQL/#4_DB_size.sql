## Checking the size of each table and index in MB.
SELECT table_name, table_rows AS estimated_rows, ROUND(data_length / 1000000, 2) AS data_mb,
ROUND(index_length / 1000000, 2) AS indexes_mb, ROUND((data_length + index_length) / 1000000, 2) AS total_mb
FROM information_schema.tables
WHERE table_schema = 'dsci551_ncaa_rebuild'
  AND table_type = 'BASE TABLE'
ORDER BY data_length + index_length DESC;