## How often did the better-ranked team win? 
## ## The demo notebook has interactive choices available

USE dsci551_ncaa_rebuild;

WITH chosen AS (SELECT 2025 AS season, 'BAR' AS system_name),

tournament_start AS (
    SELECT MIN(g.day_num) AS first_tournament_day
    FROM games AS g
    JOIN chosen AS c ON c.season = g.season
    WHERE g.game_type = 'ncaa_tournament'),

ranking_snapshot AS (
    SELECT MAX(r.ranking_day_num) AS snapshot_day
    FROM rankings AS r
    JOIN chosen AS c ON c.season = r.season AND c.system_name = r.system_name
    CROSS JOIN tournament_start AS t
    WHERE r.ranking_day_num < t.first_tournament_day),
    
pre_tournament_rankings AS (
    SELECT r.team_id, r.ordinal_rank
    FROM rankings AS r
    JOIN chosen AS c ON c.season = r.season AND c.system_name = r.system_name
    JOIN ranking_snapshot AS s ON s.snapshot_day = r.ranking_day_num),

game_comparisons AS (
    SELECT w.ordinal_rank AS winner_rank, l.ordinal_rank AS loser_rank
    FROM games AS g
    JOIN chosen AS c ON c.season = g.season
    LEFT JOIN pre_tournament_rankings AS w ON w.team_id = g.winner_team_id
    LEFT JOIN pre_tournament_rankings AS l ON l.team_id = g.loser_team_id
    WHERE g.game_type = 'ncaa_tournament'),

totals AS ( SELECT COUNT(*) AS tournament_games,
           COALESCE(SUM(CASE WHEN winner_rank IS NULL OR loser_rank IS NULL THEN 1 ELSE 0 END), 0) AS missing_rank_games,
           COALESCE(SUM(CASE WHEN winner_rank = loser_rank THEN 1 ELSE 0 END), 0) AS tied_rank_games,
           COALESCE(SUM(CASE WHEN winner_rank <> loser_rank THEN 1 ELSE 0 END), 0) AS comparable_games,
           COALESCE(SUM(CASE WHEN winner_rank < loser_rank THEN 1 ELSE 0 END), 0) AS better_ranked_wins
    FROM game_comparisons
)
SELECT s.snapshot_day, t.*, ROUND(100.0 * t.better_ranked_wins / NULLIF(t.comparable_games, 0), 2) AS better_ranked_win_pct
FROM totals AS t CROSS JOIN ranking_snapshot AS s;
