## How often does a worse-seeded team win? 
## The demo notebook has interactive choices available

USE dsci551_ncaa_rebuild;

SELECT c.description AS conference, COUNT(*) AS member_teams, COUNT(r.team_id) AS ranked_teams, COUNT(*) - COUNT(r.team_id) AS unranked_teams,
  ROUND(100.0 * COUNT(r.team_id) / COUNT(*), 2) AS coverage_pct, ROUND(AVG(r.ordinal_rank), 2) AS mean_rank, MIN(r.ordinal_rank) AS best_rank, MAX(r.ordinal_rank) AS worst_rank
FROM team_conferences AS tc
JOIN conferences AS c ON c.conf_abbrev = tc.conf_abbrev
LEFT JOIN rankings AS r ON r.team_id = tc.team_id AND r.season = tc.season AND r.system_name = 'BAR' AND r.ranking_day_num = 133
WHERE tc.season = 2025
GROUP BY c.conf_abbrev, c.description
HAVING COUNT(r.team_id) >= 1
ORDER BY mean_rank ASC, ranked_teams DESC, c.description, c.conf_abbrev;
