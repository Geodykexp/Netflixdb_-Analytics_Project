# Netflix Database Analytics Project

This project analyzes Netflix content and viewing-performance data using MySQL, Python, and Tableau. It includes a relational database schema, raw and cleaned datasets, SQL analysis queries, a data-cleaning notebook, and Tableau dashboards.

The Netflix database ERD below:
![Netflix database entity relationship diagram](Netflix%20ERD.png)

## Project Contents

- **MySQL database**
  - `netflixdb-mysql.sql` creates the four-table schema and loads the database records.
  - `netflixdb.sql` contains example analysis queries for movies, TV shows, seasons, and viewing summaries.
- **Python cleaning and preparation**
  - `Cleaned_dataset.ipynb` loads the raw CSV files, examines data quality, cleans fields, and creates separate movie and TV-season view tables.
- **Raw datasets**
  - `Dataset/` contains the original movie, season, TV show, and view-summary CSV files.
- **Prepared datasets**
  - `Cleaned_dataset/` contains cleaned copies plus split `movie_views.csv` and `season_views.csv` tables.
- **Tableau**
  - `Netflix_Portfolio.twb` and `Netflix_visualz.twb` contain portfolio visualizations.
  - `Cleaned_dataset/Netflix_3_Dashboards.twb` and `Netflix_3_Dashboards.twbx` contain three dashboards built from `netflix_dashboard_data.csv`.
- **Documentation**
  - `Netflix ERD.png` shows the database relationships.
  - `Netflixdb.docx`, `Tableau_Insights.docx`, and `References.docx` contains analysis notes and references.

## Dataset Overview

The raw data has the following sizes:

| CSV | Rows | Columns |
| --- | ---: | ---: |
| `Dataset/movie.csv` | 12,133 | 9 |
| `Dataset/season.csv` | 8,782 | 10 |
| `Dataset/tv_show.csv` | 4,810 | 9 |
| `Dataset/view_summary.csv` | 38,265 | 12 |

The prepared folder also contains:

- `movie_views.csv` — viewing rows where `movie_id` is populated.
- `season_views.csv` — viewing rows where `season_id` is populated.
- `netflix_dashboard_data.csv` — a consolidated weekly dataset used by the three-dashboard Tableau workbook.

## Database Model

The MySQL database uses four related tables:

- `movie` — movie metadata, including title, original title, release date, runtime, locale, and global availability.
- `tv_show` — TV-show metadata and global availability.
- `season` — season metadata, season number, runtime, release date, and the owning `tv_show_id`.
- `view_summary` — viewing results for a period, including duration, dates, hours viewed, views, rank, and cumulative weeks in the top 10.

`view_summary` uses a *mutually exclusive relationship*:

- Movie records have a populated `movie_id` and a null `season_id`.
- TV-season records have a populated `season_id` and a null `movie_id`.
- `season.tv_show_id` links a season to its TV show.

This structure is why the cleaning notebook creates separate movie and season view tables instead of relying on one table with two mostly empty foreign-key columns.

## SQL Analysis Areas

`netflixdb.sql` includes queries covering:

- Top movies and TV shows by hours viewed and views.
- Movie and season runtime compared with viewing performance.
- Global availability and its relationship to viewership.
- Season 1-to-season retention patterns.
- Release year and month performance.
- Weekly versus semi-annual viewing duration.
- Rankings using window functions.
- Long-tail content and recent high-performing releases.
- Data-type, null, and relationship checks.

The query file uses MySQL syntax, including `YEAR()`, `MONTH()`, `RANK()`, and `INFORMATION_SCHEMA`.

## MySQL Setup

1. Install MySQL and ensure the MySQL server is running.
2. Create the database:

   ```sql
   CREATE DATABASE netflixdb;
   ```

3. Import the generated schema and data:

   ```bash
   mysql -u root -p netflixdb < netflixdb-mysql.sql
   ```

4. Run the analysis queries in MySQL Workbench or through the CLI:

   ```bash
   mysql -u root -p netflixdb < netflixdb.sql
   ```

The generated SQL file includes table creation, indexes, foreign keys, and insert statements. If the database already exists, use a new database name or remove existing tables before importing. 

The sql is used to analyze the dataset and understand the performance metrics that is in the data. Also, this sql code can be connected to the Tableau visualization that is also present in this project to help with understanding the ERD and the overall relationshoip in the schema. 

## Python Cleaning Workflow

The notebook is designed to:

- Load the four CSV files from `Dataset/`.
- Inspect column types and missing values.
- Convert dates and nullable integer columns.
- Create `movie_views.csv` and `season_views.csv`.
- Optionally upload the prepared tables to MySQL using SQLAlchemy.

The notebook currently contains absolute Windows paths. Update these paths to match your local project location before running it.

For a local Python environment, install the core packages:

```bash
pip install pandas numpy matplotlib seaborn scikit-learn jupyter
```

For optional MySQL upload through the notebook, also install:

```bash
pip install sqlalchemy pymysql python-dotenv
```

Store database credentials in a local `.env` file and keep it out of version control. The project `.gitignore` excludes `.env`.

Example `.env` variables:

```text
DB_USER=root
DB_PASSWORD=your_password
DB_HOST=localhost
DB_NAME=netflixdb
```

Real credentials were not commited were passwords printed in the notebook for security reasons.

## Tableau Workflow

Open the `.twb` files in Tableau Desktop or use the packaged `.twbx` file for the three-dashboard workbook.

The Tableau workbooks use:

- `netflix_dashboard_data.csv` for weekly viewing trends and title performance.
- Raw or prepared CSV data for movie, TV-show, season, and view-summary relationships.

The `Cleaned_dataset/Netflix_3_Dashboards.twb` file contains three dashboards:

1. **01 Weekly Viewing Trends** — weekly hours viewed, views, and content-type trends.
2. **02 Title Performance** — average rank and hours viewed by title.
3. **03 Movie and TV Season Mix** — comparison of movie and TV-season viewing.

When moving a workbook to another computer, update its CSV data-source paths in Tableau.

## Suggested Analysis Flow

1. Import `netflixdb-mysql.sql` into MySQL.
2. Review the relationships in `Netflix ERD.png`.
3. Run the queries in `netflixdb.sql`.
4. Use `Cleaned_dataset.ipynb` to examine or regenerate the prepared CSV files.
5. Open the Tableau workbooks and refresh the data sources.
6. Compare SQL findings with Tableau visualizations.

## Notes

- `available_globally` is represented by `0`/`1` in the CSV and MySQL `BIT` values in the schema.
- `duration` values include `WEEKLY` and `SEMI_ANNUALLY`.
- Some fields, including release dates and locale, are missing for some titles.
- The raw and cleaned CSV folders contain overlapping copies; use `Dataset/` as the source and `Cleaned_dataset/` as the prepared-data location.

## Analysis
- From the analysis that was done, it can be deduced that many Netflix Tv_shows are canceled after the 1st season due to poor viewership and the few successful ones usually get more than 3 seasons. That is why the number of Seasons is just 2 times the total number of Tv_Shows which is quite suprising at first glance.



