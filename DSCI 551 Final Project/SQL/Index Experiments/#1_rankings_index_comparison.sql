USE dsci551_ncaa_rebuild;

## Added index excluded --> MySQL primary path only (no index available)
EXPLAIN ANALYZE
SELECT ranking_day_num, ordinal_rank
FROM rankings IGNORE INDEX (idx_rankings_team_season_system_day)
WHERE season = 2025 AND team_id = 1181 AND system_name = 'BAR'
ORDER BY ranking_day_num;

## Added index available --> MySWL chooses best path
EXPLAIN ANALYZE
SELECT ranking_day_num, ordinal_rank
FROM rankings
WHERE season = 2025 AND team_id = 1181 AND system_name = 'BAR'
ORDER BY ranking_day_num;
