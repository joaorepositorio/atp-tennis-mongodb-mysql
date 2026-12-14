# ATP Tennis Database – MongoDB & MySQL

Data cleaning and relational modelling of a large tennis dataset: every match played by players who were in the ATP top 500 between 1953 and 2021.

Group project for **Big Data Management**, MSc in Data Science, ISCTE – University Institute of Lisbon (2026/27).
Authors: Inês Batista, João Martins, Luiza Ávila.

## Approach

1. **MongoDB** (`mongodb_cleaning.js`)
   - Imported the raw JSON collection.
   - Used aggregation pipelines to profile field types and clean inconsistent data.
   - Exported the result to CSV.
2. **MySQL** (`mysql_model_and_queries.sql`)
   - Loaded the CSV with `LOAD DATA INFILE`. The raw table is never changed, so every correction can be traced back.
   - Cleaned the data:
     - removed duplicates
     - standardised tournament names
     - split city and country
     - standardised country names, including countries that no longer exist
     - fixed cities assigned to the wrong country
     - handled Futures tournaments and Davis Cup qualifiers
   - Designed the **relational model** and created the tables, with primary and foreign keys:
     - `Player`
     - `Tournament`
     - `Game`
     - `Country`
3. **Analysis queries** (joins, aggregations, views):
   - players, tournaments and rounds by country
   - top 10 players by win % (minimum 100 matches)
   - top 10 left-handed players by win % in Grand Slams
   - top 5 players with the most wins on hard courts

## Tools

MongoDB (aggregation framework), MySQL, phpMyAdmin, Docker.

> Code comments are in Portuguese. The raw dataset (~390 MB) is not included because of GitHub's file size limits.
