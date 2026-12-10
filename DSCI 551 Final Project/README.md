# NCAA Division I Men's Basketball Database

Daniel Steiner | DSCI 551 Final Project

This project uses MySQL and an interactive Jupyter notebook to explore NCAA tournament results, conference performance, and team rankings. The database contains seven tables built from eight CSV files in Kaggle's March Machine Learning Mania 2026 dataset.

## Files

| Folder or file | Contents |
| `SQL/` | Table definitions, indexes, row-count validation, and database size query |
| `SQL/Queries/` | 7 queries used for application and in the demo | 
| `SQL/Index Experiments/` | Before-and-after index execution plans for comparison | 
| `python loaders/` | Two scripts that transform and load the CSV data |
| `data/Raw Files.zip` | Contains all the CSV files used to make the relational database |
| `rebuild_evidence/Testing_rebuild.ipynb` | Runs the two python data loaders in order |
| `notebooks/NCAA_Database_Demo.ipynb` | Interactive queries and index comparisons used for the project demo|
| `images/Final_ER_diagram.png` | ER diagram of the final database |
| `reports/` | Recorded index experiment results |
| `requirements.txt` | Python packages needed to run the project |

## Build the database

1. In MySQL Workbench, run `SQL/#1_Schema builder.sql` to create the database and seven empty tables.
2. Open `rebuild_evidence/Testing_rebuild.ipynb` in Jupyter and run both loader cells in order. Keep the two Python loader files together and leave `data/Raw Files.zip` zipped. The destination tables must be empty before loading.
3. Run `SQL/#2_Indexes.sql` once to add the two composite indexes.
4. Run `SQL/#3_Validation.sql` to compare the loaded row counts with the expected counts below. Each table should show "pass".
5. Run `SQL/#4_DB_size.sql` to view the size of each table/index in MB.

The first loader loads teams, seasons, tournament seeds, and games. The second loads conferences, team memberships, and rankings. Rankings may take several minutes to load.

The loaders combine regular-season and tournament results into one games table, preserve tournament seed codes while extracting numeric seeds, and convert fields to their SQL data types.

The validation script checks row counts. Primary keys, foreign keys, and CHECK constraints enforce the rules defined in the schema during loading.

## Run the application

From the project folder:

```bash
jupyter notebook
```

Open `notebooks/NCAA_Database_Demo.ipynb`, run the cells in order, and enter your MySQL password. Use the dropdowns and Run query buttons to explore:

- Tournament upset rates
- Conference tournament records
- Team ranking history
- Pre-tournament rankings and outcomes
- Ranking disagreement across systems
- Biggest ranking movers
- Conference ranking strength

Run the index-comparison buttons to compare access counts and execution times. After running the comparisons, run the final Save results cell and save the notebook to retain the outputs.

The SQL files in `SQL/Queries/` can also be run directly in Workbench with their example inputs.