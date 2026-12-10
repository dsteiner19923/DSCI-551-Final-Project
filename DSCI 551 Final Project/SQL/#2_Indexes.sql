## Run only once after loaders have implemented data into the tables

USE dsci551_ncaa_rebuild;
CREATE INDEX idx_rankings_team_season_system_day ON rankings (team_id, season, system_name, ranking_day_num);

CREATE INDEX idx_games_type_season_teams ON games (game_type, season, winner_team_id, loser_team_id);

SHOW INDEX FROM rankings;
SHOW INDEX FROM games;
