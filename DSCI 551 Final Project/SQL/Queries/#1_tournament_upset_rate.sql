## How often does a worse-seeded team win? 
## The demo notebook has interactive choices available

USE dsci551_ncaa_rebuild;

WITH seeded_games AS (SELECT g.season, w.seed_number AS winner_seed, l.seed_number AS loser_seed
    FROM games AS g
    LEFT JOIN tournament_seeds AS w ON w.season = g.season AND w.team_id = g.winner_team_id
    LEFT JOIN tournament_seeds AS l ON l.season = g.season AND l.team_id = g.loser_team_id
    WHERE g.game_type = 'ncaa_tournament' AND g.season BETWEEN 2015 AND 2025),

season_totals AS (
    SELECT season, COUNT(*) AS tournament_games, SUM(CASE WHEN winner_seed <> loser_seed THEN 1 ELSE 0 END) AS different_seed_games,
        SUM(CASE WHEN winner_seed = loser_seed THEN 1 ELSE 0 END) AS same_seed_games, SUM(CASE WHEN winner_seed IS NULL OR loser_seed IS NULL THEN 1 ELSE 0 END) AS missing_seed_games,
        SUM(CASE WHEN winner_seed > loser_seed THEN 1 ELSE 0 END) AS upsets
    FROM seeded_games
    GROUP BY season)

SELECT season, tournament_games, different_seed_games, same_seed_games, missing_seed_games, upsets, ROUND(100.0 * upsets / NULLIF(different_seed_games, 0), 2) AS upset_pct
FROM season_totals
ORDER BY season;
