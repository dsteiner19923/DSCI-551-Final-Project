USE dsci551_ncaa_rebuild;

## Checks to see if the loaders populated the tables correctly
WITH counts AS (
    SELECT 'teams' AS table_name, COUNT(*) AS actual_rows, 381 AS expected_rows FROM teams
    UNION ALL SELECT 'seasons', COUNT(*), 42 FROM seasons
    UNION ALL SELECT 'games', COUNT(*), 127114 FROM games
    UNION ALL SELECT 'tournament_seeds', COUNT(*), 2694 FROM tournament_seeds
    UNION ALL SELECT 'conferences', COUNT(*), 51 FROM conferences
    UNION ALL SELECT 'team_conferences', COUNT(*), 13753 FROM team_conferences
    UNION ALL SELECT 'rankings', COUNT(*), 5865001 FROM rankings
)
SELECT *, IF(actual_rows = expected_rows, 'Pass', 'Review/Wrong') AS status
FROM counts;
