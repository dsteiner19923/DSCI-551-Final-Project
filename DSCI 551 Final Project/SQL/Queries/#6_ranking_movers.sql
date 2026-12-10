## Which teams changed most between two days within one system? 
## The demo notebook has interactive choices available

USE dsci551_ncaa_rebuild;

SELECT t.team_id, t.team_name, a.ordinal_rank AS earlier_rank, b.ordinal_rank AS later_rank, CAST(a.ordinal_rank AS SIGNED) - CAST(b.ordinal_rank AS SIGNED) AS places_gained
FROM rankings AS a
JOIN rankings AS b ON b.season = a.season AND b.system_name = a.system_name AND b.team_id = a.team_id
JOIN teams AS t ON t.team_id = a.team_id
WHERE a.season = 2025 AND a.system_name = 'BAR' AND a.ranking_day_num = 79 AND b.ranking_day_num = 133
ORDER BY ABS(CAST(a.ordinal_rank AS SIGNED) - CAST(b.ordinal_rank AS SIGNED)) DESC, places_gained DESC, t.team_name, t.team_id
LIMIT 20;
