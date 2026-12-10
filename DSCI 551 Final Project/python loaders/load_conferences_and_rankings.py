"""
Run this after running load_data.py
Script populates the conferences, team_conferences, and rankings tables
The three tables must exists and be empty for it to work. 

How to use: python load_conferences_and_rankings.py "/path/to/Raw Files.zip"
"""

import argparse
from getpass import getpass
from itertools import islice
from zipfile import ZipFile
from load_data import read_rows


def additional_sources(archive):
    yield (
        "conferences",
        "conf_abbrev, description",
        ((row["ConfAbbrev"], row["Description"])
         for row in read_rows(archive, "Conferences.csv")),
    )
    yield (
        "team_conferences",
        "team_id, season, conf_abbrev",
        ((int(row["TeamID"]), int(row["Season"]), row["ConfAbbrev"])
         for row in read_rows(archive, "MTeamConferences.csv")),
    )
    yield (
        "rankings",
        "season, ranking_day_num, system_name, team_id, ordinal_rank",
        ((int(row["Season"]), int(row["RankingDayNum"]), row["SystemName"],
          int(row["TeamID"]), int(row["OrdinalRank"]))
         for row in read_rows(archive, "MMasseyOrdinals.csv")),
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip_file", help="Path to the original Kaggle ZIP")
    parser.add_argument("--user", default="root")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=3306)
    parser.add_argument("--database", default="dsci551_ncaa_rebuild",
                        help="Destination database (default: dsci551_ncaa_rebuild)")
    args = parser.parse_args()
    print(f"Destination database: {args.database}", flush=True)

    import mysql.connector

    with ZipFile(args.zip_file) as archive, mysql.connector.connect(
        user=args.user, host=args.host, port=args.port,
        password=getpass("MySQL password: "), database=args.database,
        autocommit=False,
    ) as connection:
        counts = {}
        try:
            with connection.cursor() as cursor:
                for table in ("conferences", "team_conferences", "rankings"):
                    cursor.execute(f"SELECT EXISTS (SELECT 1 FROM {table})")
                    if cursor.fetchone()[0]:
                        raise ValueError(
                            f"{table} already contains rows. This loader requires "
                            "empty destination tables."
                        )
                for table, columns, rows in additional_sources(archive):
                    placeholders = ", ".join(["%s"] * len(columns.split(",")))
                    sql = f"INSERT INTO {table} ({columns}) VALUES ({placeholders})"
                    total = 0
                    print(f"Loading {table}...", flush=True)
                    for batch in iter(lambda: list(islice(rows, 5000)), []):
                        cursor.executemany(sql, batch)
                        total += len(batch)
                        if total % 100000 == 0:
                            print(f"{table}: {total:,} rows processed", flush=True)
                    counts[table] = total
            print("Committing all three tables...", flush=True)
            connection.commit()
        except Exception:
            connection.rollback()
            print("Load failed. Changes from this attempt were rolled back.", flush=True)
            raise

        for table, count in counts.items():
            print(f"{table}: {count:,} rows loaded", flush=True)


if __name__ == "__main__":
    main()
