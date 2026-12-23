-- CREATE DATABASE netflixdb;
USE netflixdb;

SET GLOBAL max_allowed_packet = 104857600; -- Increases to 100MB
SET GLOBAL wait_timeout = 28800;


SELECT * FROM tv_show;
SELECT * FROM season;
SELECT * FROM view_summary;
SELECT * FROM movie;

 
select
COUNT(DISTINCT m.title) AS no_of_videos
from
view_summary vs
join movie m on vs.movie_id = m.id
where vs.duration = 'SEMI_ANNUALLY';

-- categorizing movies based on a duration
SELECT
    vs.duration,
    count(vs.duration) as no_of_movies,
    COUNT(DISTINCT m.title) AS title_count
FROM view_summary vs
JOIN movie m ON vs.movie_id = m.id
GROUP BY vs.duration;

select * from view_summary;
select * from movie;

-- selecting movies based on their hours_viewed 
select
m.title,
sum(vs.hours_viewed) as total_hours_viewed
from 
view_summary vs
join movie m on vs.movie_id = m.id
group by m.title 
order by total_hours_viewed desc
limit 20;

-- OR

-- selecting movies based on their hours_viewed
-- (nested subqueries or a deeply nested subquery)  WONT WORK!


-- select movies based on the total viewership
select
m.title,
sum(vs.views) as total_viewership,
sum(vs.hours_viewed) as total_hours_viewed
from
view_summary vs
join movie m on vs.movie_id = m.id
group by m.title
order by total_viewership desc
limit 20; 

select * from season;

-- runtime in relationship to viewership for season
select
s.title,
sum(s.season_number) as season_number,
sum(s.runtime) as runtime_hours,
sum(vs.hours_viewed) as total_hours_viewed
from
season s 
join view_summary vs on s.id = vs.season_id
group by s.title
order by runtime_hours desc
limit 20;

-- runtime in relationship to viewership for TV show
-- Top performing TV shows by total hours viewed
select
tv.title as show_title,
-- s.title as seasonal_title,
sum(s.season_number) as season_number,
sum(s.runtime) as runtime_hours,
sum(vs.hours_viewed) as total_hours_viewed
from
tv_show tv
join season s on tv.id = s.tv_show_id
join view_summary vs on s.id = vs.season_id
group by tv.title
order by total_hours_viewed desc
limit 20;
    

SELECT * FROM tv_show;
SELECT * FROM season;
SELECT * FROM view_summary;
SELECT * FROM movie;

-- selecting movies based on their hours_viewed and duration
SELECT
    m.title,
    vs.duration,
    SUM(vs.hours_viewed) AS total_hours_viewed
FROM view_summary vs
JOIN movie m ON vs.movie_id = m.id
GROUP BY m.title, vs.duration
ORDER BY total_hours_viewed DESC
LIMIT 20;


-- Movies with RANK = 1 (highest hours viewed per movie) - Complex
select
*
from (
select
m.title,
vs.duration,
sum(vs.hours_viewed) as total_hours_viewed,
rank() over( partition by m.title
order by sum(vs.hours_viewed) desc
) as view_rank
from view_summary vs
join movie m on vs.movie_id = m.id
group by m.title, vs.duration
) ranked
where view_rank = 1
order by total_hours_viewed desc
limit 20;


-- Relationship b/w global availability and views for tv_shows (One row per TV show)
-- Cumulative
select
tv.title,
tv.available_globally,
min(s.release_date) as first_release_date,
sum(s.runtime) as total_runtime_hours,
sum(vs.hours_viewed) as total_hours_viewed
from tv_show tv
join season s on tv.id = s.tv_show_id
join view_summary vs on s.id = vs.season_id
group by tv.title, tv.available_globally
order by total_hours_viewed desc
limit 15;


-- Relationship b/w global availability and views for tv_shows (change season_number)
select
tv.title,
tv.available_globally,
min(s.release_date) as first_release_date,
sum(s.runtime) as runtime_hours,
s.season_number,
vs.duration,
sum(vs.hours_viewed) as total_hours_viewed
from
tv_show tv
join season s on tv.id = s.tv_show_id
join view_summary vs on s.id = vs.season_id
where season_number = 2
group by tv.title, tv.available_globally, s.season_number, vs.duration
order by total_hours_viewed desc
limit 15;


-- number of unique elements in the column
select 
count(distinct available_globally) 
from tv_show;


-- Number of tv shows that are available globally
select 
count(available_globally) 
from tv_show
where available_globally = 1;


-- Relationship b/w global availability and views for movies
select
m.title,
m.available_globally,
min(m.release_date) as first_release_date,
avg(m.runtime) as average_runtime_hours,
sum(vs.hours_viewed) as total_hours_viewed
from
movie m
join view_summary vs on m.id = vs.movie_id
group by m.title, m.available_globally
order by total_hours_viewed desc
limit 15;


-- Relationship of Average movie runtime to views
select
m.title,
avg(m.runtime) as avg_runtime_hours,
sum(vs.hours_viewed) as total_hours_viewed
from
movie m
join view_summary vs on m.id = vs.movie_id
group by m.title
order by total_hours_viewed desc
limit 15;


-- number of movies released after 2025 that have more than 500000 views (include runtime)
select
title,
release_date
from
movie
where id in (
select
movie_id
from 
view_summary
where release_date >= '2024-01-01'
and hours_viewed > 500000)
limit 15;

-- or

SELECT
    m.title,
    m.release_date
FROM movie m
WHERE m.release_date >= '2024-01-01'
  AND m.id IN (
        SELECT movie_id
        FROM view_summary
        WHERE hours_viewed > 500000
  )
LIMIT 15;


-- Top viewed movies after 2024 and their release date
SELECT
    m.title,
    m.release_date
FROM movie m
WHERE m.id IN (
    SELECT movie_id
    FROM view_summary
    WHERE release_date >= '2024-01-01'
      AND hours_viewed > 500000
)
ORDER BY m.release_date DESC
LIMIT 15;


SELECT * FROM tv_show;
SELECT * FROM season;
SELECT * FROM view_summary;
SELECT * FROM movie;


-- Top seasons (Season 1 vs Season 2 vs Season 3)
select
s.season_number,
sum(vs.hours_viewed) as total_hours_viewed
from
season s
join view_summary vs on s.id = vs.season_id
group by s.season_number
order by total_hours_viewed desc;


-- No of unique elements in season_number
select 
count(distinct season_number) 
from season;


-- average views per season (global retention curve)
select
s.season_number,
avg(vs.hours_viewed) as average_hours_viewed
from
season s
join view_summary vs on s.id = vs.season_id
group by s.season_number
order by average_hours_viewed desc;


-- Most-watched duration type (DAILY, WEEKLY, SEMI_ANNUALLY)
select
duration,
sum(hours_viewed) as total_hours_viewed,
avg(hours_viewed) as average_hours_viewed
from
view_summary
group by duration
order by total_hours_viewed desc; 


-- Trending content (recent release + high view hours)
select
tv.title,
min(s.release_date) as release_day,
sum(vs.views) as total_views
from tv_show tv 
join season s on tv.id = s.tv_show_id
join view_summary vs on s.id = vs.season_id
where s.release_date >= '2024-01-01'
group by tv.title
order by total_views desc;


-- Long tail content (low view hours but many titles)
select
m.title,
sum(vs.hours_viewed) as total_hours_viewed
from movie m
join view_summary vs on m.id = vs.movie_id
group by m.title
having total_hours_viewed > 50000
order by total_hours_viewed asc
limit 20;


-- Longtail content by duration type
select
vs.duration,
count(*) as long_tail_titles
from movie m
join view_summary vs on m.id = vs.movie_id
group by vs.duration
having sum(vs.hours_viewed) < 5000000
order by long_tail_titles desc;


-- Do newer releases get more views?
select
year(s.release_date) as release_year,
avg(vs.views) as average_views,
sum(vs.views) as total_views
from season s 
join view_summary vs on s.id = vs.season_id
group by release_year  # tv.title, (
order by release_year desc
limit 15;


SELECT * FROM tv_show;
SELECT * FROM season;
SELECT * FROM view_summary;
SELECT * FROM movie;


-- Which month produces the highest-performing releases
select
month(s.release_date) as release_month,
sum(vs.hours_viewed) as total_hours_viewed,
avg(vs.hours_viewed) as average_hours_viewed
from season s
join view_summary vs on s.id = vs.season_id
group by release_month
order by total_hours_viewed desc;


-- Difference between SUM and AVG in SQL syntax

-- SUM is biased
-- Years with more seasons will always look stronger, even if each season performs poorly.
-- eg. SUM(vs.views): Total views for all seasons released in that year.

-- AVG removes bias
-- Years with many seasons no longer dominate the ranking.
-- eg. AVG(vs.views): Average views per season released in that year.


-- Which year had the strongest content slate?
select
year(s.release_date) as release_year,
count(*) AS season_count,
sum(vs.views) AS total_views,
avg(vs.views) as average_views,
avg(vs.view_rank) as average_ranking
from season s
join view_summary vs on s.id = vs.season_id
where s.release_date is not null 		# removes shows with null values
group by release_year  # tv.title, (
order by average_ranking desc
limit 15;


select count(distinct duration) from view_summary;


select 
duration,
count(*) as count
from view_summary
group by duration;


SELECT * FROM tv_show;
SELECT * FROM season;
SELECT * FROM view_summary;
SELECT * FROM movie;


-- Which movies perform best in WEEKLY vs DAILY vs SEMI_ANNUALLY
SELECT 
    m.title,
    vs.duration,
    SUM(vs.hours_viewed) AS total_hours_viewed
FROM movie m
JOIN view_summary vs ON m.id = vs.movie_id
GROUP BY m.title, vs.duration
ORDER BY total_hours_viewed DESC
LIMIT 15;


-- Duration ranking per movie (your RANK = 1 query)
SELECT
	ranked.title,
    ranked.duration,
    ranked.total_hours_viewed
FROM (
SELECT 
	m.title,
    vs.duration,
    SUM(vs.hours_viewed) AS total_hours_viewed,
    rank() over( partition by m.title
order by sum(vs.view_rank) desc
) as views
FROM movie m
JOIN view_summary vs ON m.id = vs.movie_id
GROUP BY m.title, vs.duration
 ) RANKED
WHERE views = 1
ORDER BY total_hours_viewed DESC
LIMIT 15;


-- Do globally available shows perform better?
-- (Compares global vs non-global content)
select
tv.available_globally,
COUNT(*) AS season_count,
sum(vs.hours_viewed) as total_hours_of_views,
sum(vs.views) as total_views,
avg(vs.view_rank) as ranking
from tv_show tv
join season s on tv.id = s.tv_show_id
join view_summary vs on s.id = vs.season_id
where tv.available_globally is not null 		# removes tv_shows with null values
group by tv.available_globally
order by avg(vs.view_rank) desc
limit 15;


-- b: Using Averages
SELECT
    tv.available_globally,
    COUNT(*) AS season_count,
    AVG(vs.hours_viewed) AS avg_hours_viewed,
    AVG(vs.views) AS avg_views,
    AVG(vs.view_rank) AS avg_rank
FROM tv_show tv
JOIN season s ON tv.id = s.tv_show_id
JOIN view_summary vs ON s.id = vs.season_id
WHERE tv.available_globally IS NOT NULL
GROUP BY tv.available_globally
ORDER BY avg_rank DESC;


-- Which globally available shows dominate viewership?
SELECT
	tv.title,
    tv.available_globally,
    AVG(vs.hours_viewed) AS avg_hours_viewed,
    AVG(vs.views) AS avg_views,
    AVG(vs.view_rank) AS avg_rank
FROM tv_show tv
JOIN season s ON tv.id = s.tv_show_id
JOIN view_summary vs ON s.id = vs.season_id
WHERE tv.available_globally IS NOT NULL AND tv.available_globally = 1
GROUP BY tv.title
ORDER BY avg_views DESC
LIMIT 10;


select * from view_summary;
select * from season;

SELECT COUNT(*) FROM view_summary
WHERE season_id IS NOT NULL;

SELECT * FROM view_summary
WHERE season_id IS NOT NULL
LIMIT 10;
-- reviewing the data type info of the tables
DESCRIBE season;
DESCRIBE view_summary;
-- Showing rows that aree null and not-null
SELECT
	COUNT(*) AS total_rows,
    COUNT(season_id) AS non_null_rows
FROM view_summary;

-- Checking the column's datatypeview_summary
SELECT
	DATA_TYPE,
    COLUMN_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'netflixdb'
	AND TABLE_NAME = 'view_summary'
    AND COLUMN_NAME = 'season_id';


-- Checking key metrics for Tableau
-- N/B: COUNT(id) excludes NULL values.

select COUNT(hours_viewed)
from view_summary vs;

select COUNT(views) 
from view_summary vs;

select COUNT(id) from season;

select count(id) from tv_show;

select COUNT(id) from movie;

-- KPI Card				Measure
-- Total Movies			COUNTD(movie.id)
-- Total TV Shows		COUNTD(tv_show.id)
-- Total Viewing Hours	SUM(hours_viewed)
-- Total Views			SUM(views)
-- Total Seasons		COUNTD(season.id)


-- KPI For Movies
select count(*) as total_movies
from movie;

select sum(hours_viewed) as total_viewing_hours
from view_summary where movie_id is not null;

select sum(views) as total_views
from view_summary where movie_id is not null;

select avg(hours_viewed) as avg_viewing_hours
from view_summary where movie_id is not null;

select avg(views) as avg_views
from view_summary where movie_id is not null;

select 
sum(vs.hours_viewed) as total_viewing_hours,
sum(vs.views) as total_views,
count(distinct m.id) as total_movies
from 
movie m
join view_summary vs on vs.movie_id = m.id
order by total_viewing_hours;


-- KPI For TV_Shows using Join
select count(*) as total_tv_shows
from tv_show;

select 
sum(vs.hours_viewed) as total_viewing_hours,
sum(vs.views) as total_views,
count(distinct tv.id) as total_tv_shows
from 
view_summary vs
join season s on vs.season_id = s.id
join tv_show tv on s.tv_show_id = tv.id
order by total_viewing_hours;


-- KPI For seasons using Join
select count(*) as total_seasons
from season;

select 
sum(vs.hours_viewed) as total_viewing_hours,
sum(vs.views) as total_views,
count(distinct s.id) as total_seasons
from view_summary vs
join season s on vs.season_id = s.id 
order by total_viewing_hours;

-- Shows tv_shows and their number of season
select
	s.title,
    s.tv_show_id,
    COUNT(*) AS total_seasons
FROM season s
GROUP BY s.tv_show_id, s.title
ORDER BY total_seasons DESC;


-- nof of tv_show with no season
SELECT
    COUNT(*) AS shows_without_seasons
FROM tv_show t
LEFT JOIN season s
    ON t.id = s.tv_show_id
WHERE s.tv_show_id IS NULL;


-- Viewing tv_shows with only one season.
select count(
select
	s.tv_show_id,
	COUNT(*) AS total_seasons
FROM season s
GROUP BY s.tv_show_id
HAVING COUNT(*) = 1
)


-- Using Common Table Expression (CTE) to find tv_shows with one season
with season_counts as(
select 
tv_show_id,
count(*) as
total_seasons
from season
group by tv_show_id
)
select count(*) as
tv_shows_with_one_season
from season_counts
where total_seasons = 1;


-- Using Common Table Expression (CTE) to find how many tv_shows have various season numbers
with season_counts as(
select 
tv_show_id,
count(*) as
total_seasons
from season
)
select count(*) as
tv_shows_with_one_season
from season_counts
group by total_seasons 
order by total_seasons;




