## How did a team’s rank change during a season?
## The demo notebook has interactive choices available
USE dsci551_ncaa_rebuild;

SELECT ranking_day_num, ordinal_rank
FROM rankings
WHERE season = 2025 AND team_id = 1181 AND system_name = 'BAR'
ORDER BY ranking_day_num;
