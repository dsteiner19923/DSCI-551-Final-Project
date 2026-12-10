## Creates the 7 empty tables used in this database
CREATE DATABASE IF NOT EXISTS dsci551_ncaa_rebuild;
USE dsci551_ncaa_rebuild;

CREATE TABLE IF NOT EXISTS teams (
    team_id SMALLINT UNSIGNED PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    first_d1_season SMALLINT UNSIGNED NOT NULL,
    last_d1_season SMALLINT UNSIGNED NOT NULL);

CREATE TABLE IF NOT EXISTS seasons (season SMALLINT UNSIGNED PRIMARY KEY, day_zero DATE NOT NULL);

CREATE TABLE IF NOT EXISTS games (
    game_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    season SMALLINT UNSIGNED NOT NULL,
    game_type VARCHAR(15) NOT NULL,
    day_num SMALLINT UNSIGNED NOT NULL,
    winner_team_id SMALLINT UNSIGNED NOT NULL,
    loser_team_id SMALLINT UNSIGNED NOT NULL,
    winner_score SMALLINT UNSIGNED NOT NULL,
    loser_score SMALLINT UNSIGNED NOT NULL,
    winner_location CHAR(1) NOT NULL,
    num_ot TINYINT UNSIGNED NOT NULL,
    UNIQUE (season, game_type, day_num, winner_team_id, loser_team_id),
    FOREIGN KEY (season) REFERENCES seasons (season),
    FOREIGN KEY (winner_team_id) REFERENCES teams (team_id),
    FOREIGN KEY (loser_team_id) REFERENCES teams (team_id),
    CHECK (game_type IN ('regular_season', 'ncaa_tournament')),
    CHECK (winner_team_id <> loser_team_id AND winner_score > loser_score));

CREATE TABLE IF NOT EXISTS tournament_seeds (
    season SMALLINT UNSIGNED NOT NULL,
    team_id SMALLINT UNSIGNED NOT NULL,
    seed_code CHAR(4) NOT NULL,
    seed_number TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (season, team_id),
    FOREIGN KEY (season) REFERENCES seasons (season),
    FOREIGN KEY (team_id) REFERENCES teams (team_id),
    CHECK (seed_number BETWEEN 1 AND 16));

CREATE TABLE IF NOT EXISTS rankings (
    season SMALLINT UNSIGNED NOT NULL,
    ranking_day_num SMALLINT UNSIGNED NOT NULL,
    system_name VARCHAR(10) NOT NULL,
    team_id SMALLINT UNSIGNED NOT NULL,
    ordinal_rank SMALLINT UNSIGNED NOT NULL,

    PRIMARY KEY (season, ranking_day_num, system_name, team_id),
    FOREIGN KEY (season) REFERENCES seasons (season),
    FOREIGN KEY (team_id) REFERENCES teams (team_id), CHECK (ordinal_rank > 0));

CREATE TABLE IF NOT EXISTS conferences (conf_abbrev VARCHAR(20) PRIMARY KEY, description VARCHAR(150) NOT NULL);

CREATE TABLE IF NOT EXISTS team_conferences (team_id SMALLINT UNSIGNED NOT NULL, season SMALLINT UNSIGNED NOT NULL, conf_abbrev VARCHAR(20) NOT NULL,
    PRIMARY KEY (team_id, season),
    FOREIGN KEY (team_id) REFERENCES teams (team_id),
    FOREIGN KEY (season) REFERENCES seasons (season),
    FOREIGN KEY (conf_abbrev) REFERENCES conferences (conf_abbrev));

