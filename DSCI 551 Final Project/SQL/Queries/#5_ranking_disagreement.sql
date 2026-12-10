## Which teams have the largest ranking spreads across systems on one day?
## The demo notebook has interactive choices available

USE dsci551_ncaa_rebuild;

SELECT t.team_id, t.team_name, COUNT(*) AS systems_reporting, MIN(r.ordinal_rank) AS best_rank, MAX(r.ordinal_rank) AS worst_rank, 
    ROUND(AVG(r.ordinal_rank), 2) AS mean_rank,
    MAX(r.ordinal_rank) - MIN(r.ordinal_rank) AS rank_spread
FROM rankings AS r
JOIN teams AS t ON t.team_id = r.team_id
WHERE r.season = 2025 AND r.ranking_day_num = 133
GROUP BY t.team_id, t.team_name
HAVING COUNT(*) >= 5
ORDER BY rank_spread DESC, systems_reporting DESC, t.team_name, t.team_id
LIMIT 20;
