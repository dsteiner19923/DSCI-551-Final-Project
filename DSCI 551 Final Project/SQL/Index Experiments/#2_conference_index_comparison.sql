USE dsci551_ncaa_rebuild;

## Added index excluded --> MySQL primary path only (no index)
EXPLAIN ANALYZE
WITH team_results AS (
    SELECT season, winner_team_id AS team_id, 1 AS win
    FROM games IGNORE INDEX (idx_games_type_season_teams)
    WHERE game_type = 'ncaa_tournament'
      AND season BETWEEN 2015 AND 2025
    UNION ALL
    SELECT season, loser_team_id AS team_id, 0 AS win
    FROM games IGNORE INDEX (idx_games_type_season_teams)
    WHERE game_type = 'ncaa_tournament'
      AND season BETWEEN 2015 AND 2025
)
SELECT c.description AS conference,
       COUNT(*) AS team_game_appearances,
       SUM(r.win) AS wins,
       COUNT(*) - SUM(r.win) AS losses,
       ROUND(100.0 * SUM(r.win) / COUNT(*), 2) AS win_pct
FROM team_results AS r
JOIN team_conferences AS tc
  ON tc.team_id = r.team_id AND tc.season = r.season
JOIN conferences AS c ON c.conf_abbrev = tc.conf_abbrev
GROUP BY c.conf_abbrev, c.description
ORDER BY win_pct DESC, wins DESC, conference;

## Added index available --> MySQL chooses best path 
EXPLAIN ANALYZE
WITH team_results AS (
    SELECT season, winner_team_id AS team_id, 1 AS win
    FROM games
    WHERE game_type = 'ncaa_tournament'
      AND season BETWEEN 2015 AND 2025
    UNION ALL
    SELECT season, loser_team_id AS team_id, 0 AS win
    FROM games
    WHERE game_type = 'ncaa_tournament'
      AND season BETWEEN 2015 AND 2025
)
SELECT c.description AS conference,
       COUNT(*) AS team_game_appearances,
       SUM(r.win) AS wins,
       COUNT(*) - SUM(r.win) AS losses,
       ROUND(100.0 * SUM(r.win) / COUNT(*), 2) AS win_pct
FROM team_results AS r
JOIN team_conferences AS tc
  ON tc.team_id = r.team_id AND tc.season = r.season
JOIN conferences AS c ON c.conf_abbrev = tc.conf_abbrev
GROUP BY c.conf_abbrev, c.description
ORDER BY win_pct DESC, wins DESC, conference;
