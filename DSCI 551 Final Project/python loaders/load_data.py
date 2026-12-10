"""
Script populates: teams, seasons, tournament_seeds, and games tables
ALL tables must exists and be empty for it to work. 

How to use: python load_data.py "/path/to/Raw Files.zip"
"""

import argparse
import csv
from datetime import datetime
from getpass import getpass
from io import TextIOWrapper
from itertools import islice
from pathlib import PurePosixPath
import re
from zipfile import ZipFile


def read_rows(archive, filename):
    matches = [
        name for name in archive.namelist()
        if PurePosixPath(name).name == filename
        and "__MACOSX" not in PurePosixPath(name).parts
    ]
    if len(matches) != 1:
        raise ValueError(f"Expected one {filename} in the ZIP, found {len(matches)}.")
    with archive.open(matches[0]) as raw:
        yield from csv.DictReader(TextIOWrapper(raw, encoding="utf-8-sig"))


def game_rows(archive, filename, game_type):
    for row in read_rows(archive, filename):
        yield (
            int(row["Season"]), game_type, int(row["DayNum"]),
            int(row["WTeamID"]), int(row["LTeamID"]), int(row["WScore"]),
            int(row["LScore"]), row["WLoc"], int(row["NumOT"]),
        )


def seed_rows(archive):
    for row in read_rows(archive, "MNCAATourneySeeds.csv"):
        code = row["Seed"]
        if not re.fullmatch(r"[WXYZ](?:0[1-9]|1[0-6])[ab]?", code):
            raise ValueError(f"Unexpected seed code: {code!r}")
        yield int(row["Season"]), int(row["TeamID"]), code, int(code[1:3])


def sources(archive):
    yield (
        "teams", "team_id, team_name, first_d1_season, last_d1_season",
        ((int(r["TeamID"]), r["TeamName"], int(r["FirstD1Season"]),
          int(r["LastD1Season"])) for r in read_rows(archive, "MTeams.csv")),
    )
    yield (
        "seasons", "season, day_zero",
        ((int(r["Season"]), datetime.strptime(r["DayZero"], "%m/%d/%Y").date())
         for r in read_rows(archive, "MSeasons.csv")),
    )
    yield "tournament_seeds", "season, team_id, seed_code, seed_number", seed_rows(archive)
    columns = (
        "season, game_type, day_num, winner_team_id, loser_team_id, "
        "winner_score, loser_score, winner_location, num_ot"
    )
    yield "games", columns, game_rows(
        archive, "MRegularSeasonDetailedResults.csv", "regular_season"
    )
    yield "games", columns, game_rows(
        archive, "MNCAATourneyCompactResults.csv", "ncaa_tournament"
    )


def main():
    import mysql.connector

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip_file", help="Path to the original Kaggle ZIP")
    parser.add_argument("--user", default="root")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=3306)
    parser.add_argument("--database", default="dsci551_ncaa_rebuild",
                        help="Destination database (default: dsci551_ncaa_rebuild)")
    args = parser.parse_args()
    print(f"Destination database: {args.database}", flush=True)

    with ZipFile(args.zip_file) as archive, mysql.connector.connect(
        user=args.user, host=args.host, port=args.port,
        password=getpass("MySQL password: "), database=args.database,
        autocommit=False,
    ) as connection:
        try:
            with connection.cursor() as cursor:
                for table in ("teams", "seasons", "tournament_seeds", "games"):
                    cursor.execute(f"SELECT EXISTS (SELECT 1 FROM {table})")
                    if cursor.fetchone()[0]:
                        raise ValueError(f"{table} already contains rows. Use an empty schema.")

                counts = {}
                for table, columns, rows in sources(archive):
                    placeholders = ", ".join(["%s"] * len(columns.split(",")))
                    sql = f"INSERT INTO {table} ({columns}) VALUES ({placeholders})"
                    for batch in iter(lambda: list(islice(rows, 2000)), []):
                        cursor.executemany(sql, batch)
                        counts[table] = counts.get(table, 0) + len(batch)
            connection.commit()
        except Exception:
            connection.rollback()
            raise
        for table, count in counts.items():
            print(f"{table}: {count:,} rows loaded")


if __name__ == "__main__":
    main()
