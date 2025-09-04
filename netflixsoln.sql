-- Netflix project
CREATE TABLE netflix(
	show_id VARCHAR(6),
	type VARCHAR(10),	
	title VARCHAR(150),	
	director VARCHAR(208),
	casts VARCHAR(1000),	
	country VARCHAR(150),	
	date_added VARCHAR(50),
	release_year INT,
	rating VARCHAR(10),	
	duration VARCHAR(15),	
	listed_in VARCHAR(100),	
	description VARCHAR(250)
);
select * from netflix;
--1.Count the number of movies and tv shows
select
	type,
	count(*) as total_content
from netflix 
group by type
--2.Find the most common rating for movies and TV shows 
select
	type,
	rating
from 
(	select
		type,
		rating,count(*),
		RANK()over (PARTITION BY type ORDER BY COUNT(*) DESC)as ranking
	from netflix
	group by 1,2
) as t1
where 
	ranking=1

--3.Find the top 5 countries with the most content on Netflix
SELECT
	UNNEST(STRING_TO_ARRAY(country,','))as new_country,
	COUNT(show_id) as total_content
from netflix
group by 1
order by 2 desc
limit 5

--4.Identify the longest movie
select * from netflix
where type='Movie' and duration=(select MAX(duration) from netflix)

--5. Find content added in the last 5 years
select * from netflix
where TO_DATE(date_added, 'Month DD,YYYY') >= current_date - INTERVAL '5 years'

--6.Find all contents directed by director 'Toshiya Shinohara'
select * from netflix
where director ilike '%Toshiya Shinohara%'

--7.List all TV shows with more than 5 seasons
SELECT *
FROM netflix
WHERE type = 'TV Show'
  AND SPLIT_PART(duration, ' ', 1)::numeric > 5;


--8.count the number of content items in each genre
select unnest(STRING_TO_ARRAY(listed_in,',')) as genre,
count(show_id) as total_content
from netflix
group by 1

--9.Find each year and the average numbers of content release in india on netflix.
--return top 5 year with highest avg content release
select extract(year from TO_DATE(date_added,'Month DD,YYYY')) as year, 
count(*) as yearly_content, round( count(*)::numeric/(select count(*) 
from netflix where country='India')::numeric*100,2) as avg_content 
from netflix where country='India' group by 1

--10.List all movies that are documentaries
select * from netflix 
where 
listed_in ilike '%documentaries%'

--11.Find all contents without a director
select * from netflix
where director is null

--12.Find how many movies actor 'Salman Khan' appeared in last 10 years
select * from netflix
where casts ilike '%Salman Khan%'
and
release_year > EXTRACT(YEAR FROM CURRENT_DATE)-10

--13.Find the top 10 actors who have appearedin the highest number of movies produced in india
select 
unnest(STRING_TO_ARRAY(casts,',')) as actors,
count(*) as total_content
from netflix
where country ilike '%india'
group by 1
order by 2 desc
limit 10

--14.categorize the content based on the presence of the keywords 'kill' and 'violence'
--in the description field.Label content containing these keywords as 'bad' and all other
--content as 'good'.Count how many items fall into each category.
with new_table 
as(
select *,
	case
		when
		description ilike '% kill%' or
		description ilike '%violence%' then 'Bad_content'
		else 'Good Content'
	end category
from netflix
)
select category ,count(*)as total_content
from new_table
group by 1

--15.Show all titles where description mentions “based on a true story”.
SELECT title, description
FROM netflix
WHERE description ILIKE '%based on a true story%';

--16.Find the oldest title available on Netflix
SELECT title, release_year
FROM netflix
ORDER BY release_year
LIMIT 1;



		