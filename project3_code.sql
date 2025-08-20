create database SQLPROJECT3;
use SQLPROJECT3;
/* Artist	Track	Album	Album_type	Danceability	Energy	
Loudness	Speechiness	Acousticness	Instrumentalness	Liveness	
Valence	Tempo	Duration_min	Title	Channel	Views	Likes	Comments	
Licensed	official_video	Stream	EnergyLiveness	most_playedon */

show tables;

DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Spotify_Dataset.csv'
INTO TABLE spotify
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '\"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(@artist,@track,@album,@album_type,@danceability,@energy,@loudness,@speechiness,@acousticness,@instrumentalness,@liveness,
 @valence,@tempo,@duration_min,@title,@channel,@views,@likes,@comments,@licensed,@official_video,@stream,@energy_liveness,@most_played_on)
SET
  artist           = NULLIF(@artist,''),
  track            = NULLIF(@track,''),
  album            = NULLIF(@album,''),
  album_type       = NULLIF(@album_type,''),
  danceability     = NULLIF(@danceability,''),
  energy           = NULLIF(@energy,''),
  loudness         = NULLIF(@loudness,''),
  speechiness      = NULLIF(@speechiness,''),
  acousticness     = NULLIF(@acousticness,''),
  instrumentalness = NULLIF(@instrumentalness,''),
  liveness         = NULLIF(@liveness,''),
  valence          = NULLIF(@valence,''),
  tempo            = NULLIF(@tempo,''),
  duration_min     = NULLIF(@duration_min,''),
  title            = NULLIF(@title,''),
  channel          = NULLIF(@channel,''),
  views            = NULLIF(@views,''),
  likes            = NULLIF(@likes,''),
  comments         = NULLIF(@comments,''),
  licensed         = CASE LOWER(TRIM(@licensed)) WHEN 'true' THEN TRUE WHEN '1' THEN TRUE ELSE FALSE END,
  official_video   = CASE LOWER(TRIM(@official_video)) WHEN 'true' THEN TRUE WHEN '1' THEN TRUE ELSE FALSE END,
  stream           = NULLIF(@stream,''),
  energy_liveness  = NULLIF(@energy_liveness,''),
  most_played_on   = NULLIF(@most_played_on,'');



# EDA
# Sample colunms
select * from spotify limit 5;
# Artists 2074
select count(distinct artist) as Artists from spotify;
# Albumtypes: album, single, compilation
select distinct album_type as Albumtypes from spotify;
# modify_played_on: Spotify, Youtube
select distinct most_played_on from spotify;
# maximum duration is 77.9mins
select max(duration_min) from spotify;
# average duration is 3.74mins
select avg(duration_min) from spotify;


# CLEANING
select count(*) 
from spotify	where artist = '' or 
					  track            = '' or
					  album            = '' or
					  album_type       = '' or
					  danceability     = '' or
					  energy           = '' or
					  loudness         = '' or
					  speechiness      = '' or
					  acousticness     = '' or
					  instrumentalness = '' or
					  liveness         = '' or
					  valence          = '' or
					  tempo            = '' or
					  duration_min     = '' or
					  title            = '' or
					  channel          = '' or
					  views            = '' or
					  likes            = '' or
					  comments         = '' or
					  licensed         = '' or
					  official_video   = '' or
					  stream           = '' or
					  energy_liveness  = '' or
					  most_played_on   = '' ;
                      
					
# Findings
# Easy Level
	# Q1. Retrieve the names of all tracks that have more than 1 billion streams.
		select track as Track, stream/1000000000 as Streams_in_Billion
        from spotify
        where stream>1000000000
        order by StreamsinBillion desc;
	# Q2. List all albums along with their respective artists.
		select distinct album,artist
        from spotify;
	# Q3. Get the total number of comments for tracks where licensed = TRUE.
		select track as Track, sum(comments) as TotalComments
        from spotify
        where licensed=1
        group by track
        order by TotalComments desc;
	# Q4. Find all tracks that belong to the album type single.
		select distinct track as Tracks
        from spotify
        where album_type='single';
	# Q5. Count the total number of tracks by each artist.
		select artist as Artist, count(track) as No_Of_Tracks
        from spotify
        group by artist
        order by No_Of_Tracks desc;
# Medium Level
	# Q1. Calculate the average danceability of tracks in each album.
		select track as Track,album as Album,round(avg(danceability) over(partition by album),2) as Avg_Danceability
        from spotify;
	# Q2. Find the top 5 tracks with the highest energy values.
		select distinct track as Track, energy as Energy
        from spotify
        order by energy desc
        limit 5;
	# Q3. List all tracks along with their views and likes where official_video = TRUE.
		select track as Tracks, views as Views, likes as Likes
        from spotify
        where official_video=1;
	# Q4. For each album, calculate the total views of all associated tracks.
		select album as Album, round(sum(views)/1000000000,2) as TotalViewsBillion
        from spotify
        group by album
        order by TotalViewsBillion desc;
	# Q5. Retrieve the track names that have been streamed on Spotify more than YouTube.
		select track,sum(case when most_played_on='Spotify' then stream else 0 end) as SpotifyTotal, sum(case when most_played_on='Youtube' then stream else 0 end) as YoutubeTotal
        from spotify
        group by track
        having SpotifyTotal>YoutubeTotal
        order by SpotifyTotal desc
# Advanced Level
	# Q1. Find the top 3 most-viewed tracks for each artist using window functions.
		with cte as (
			select artist, track,dense_rank() over(partition by artist order by views desc) as ranks
            from spotify
        )
        select artist as Artist, track as Track
        from cte
        where ranks<=3;
	# Q2. Write a query to find tracks where the liveness score is above the average.
		select track as Track, liveness as Liveness
        from spotify
        where liveness>(select avg(liveness) from spotify)
        order by Liveness desc;
	# Q3. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
		WITH energy_diff AS (
			SELECT  album,
					MAX(energy) AS max_energy,
					MIN(energy) AS min_energy
				FROM spotify
				GROUP BY album
			)
			SELECT 
				album,
				(max_energy - min_energy) AS energy_difference
			FROM energy_diff;

	# Q4. Find tracks where the energy-to-liveness ratio is greater than 1.2.
		select track
        from spotify
        where energy/liveness>1.2;
	# Q5. Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.
		select track, likes, sum(likes) over(order by views rows between unbounded preceding and current row) as cumulativeSum
        from spotify;
        