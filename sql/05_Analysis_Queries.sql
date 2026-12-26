-- GMT 352 | Mamak and Çankaya | Run the whole file with F5 in gmt352_earthquake.
-- Requires files 01, 02 (three parks) and 04. No changes to permanent data.
-- Seven queries are saved as temporary views for this session.
-- The final SELECT displays all results together. See the comments for units.
-- Q1-Q3 use GeoGow's 6 August 2026 listing. Q4-Q7 use simulations.

-- Q1. How many records and distinct locations should planners show?
-- Two market entries in Mamak share one position. Keep both records.
CREATE OR REPLACE TEMP VIEW gmt_q1 AS
SELECT district, count(*) AS records, count(DISTINCT (lon,lat)) AS locations,
       count(*) FILTER (WHERE gross_m2 IS NULL) AS missing_sizes
FROM public.assembly_all_390 GROUP BY district;

-- Q2. How far is each location from the nearest other location in the two districts?
-- Use one row per coordinate. Allow the nearest point to be in the other district.
-- These are straight-line distances in EPSG 32636, not walking routes.
CREATE OR REPLACE TEMP VIEW gmt_q2 AS
WITH points AS (
 SELECT DISTINCT ON (lon,lat) id,district,geom
 FROM public.assembly_all_390 ORDER BY lon,lat,id
), nearest AS (
 SELECT a.id,a.district,min(ST_Distance(a.geom,b.geom)) AS metres
 FROM points a JOIN points b ON a.id<>b.id GROUP BY a.id,a.district
)
SELECT district,round(avg(metres)::numeric,1) AS mean_nearest_m,
       count(*) FILTER (WHERE metres>500) AS isolated_locations
FROM nearest GROUP BY district;

-- Q3. How much land do the 500 m circles cover after merging overlaps within each group?
-- Group by the district of the point. Circles can cross boundaries.
-- Do not add the two footprints or interpret them as district coverage percentages.
CREATE OR REPLACE TEMP VIEW gmt_q3 AS
SELECT district,round((ST_Area(geom)/1000000)::numeric,2) AS footprint_km2
FROM public.assembly_union_500m;

-- Q4. What share of simulated residents can walk to a site within 500 m?
-- Include unreachable residents in the denominator. Capacity is assessed separately.
CREATE OR REPLACE TEMP VIEW gmt_q4 AS
SELECT r.scenario,sum(b.residents_est) AS residents,
 sum(CASE WHEN r.distance_m<=500 THEN b.residents_est ELSE 0 END) AS served,
 round(100.0*sum(CASE WHEN r.distance_m<=500 THEN b.residents_est ELSE 0 END)
       /nullif(sum(b.residents_est),0),2) AS served_pct
FROM public.access_results r JOIN public.buildings b USING(building_id)
GROUP BY r.scenario;

-- Q5. Where does simulated demand exceed site capacity?
-- Count residents at the assigned site even if their walk exceeds 500 m.
-- Exclude unreachable buildings and unknown capacities. No reassignment.
CREATE OR REPLACE TEMP VIEW gmt_q5 AS
WITH loads AS (
 SELECT r.scenario,a.area_id,sum(b.residents_est)-a.capacity_est AS excess
 FROM public.access_results r JOIN public.buildings b USING(building_id)
 JOIN public.assembly_areas a ON a.area_id=r.area_id
 WHERE a.capacity_est IS NOT NULL
 GROUP BY r.scenario,a.area_id,a.capacity_est
)
SELECT scenario,count(*) FILTER (WHERE excess>0) AS overloaded_sites,
       sum(greatest(excess,0)) AS excess_people
FROM loads GROUP BY scenario;

-- Q6. Which simulated buildings face a detour or lose access after closures?
-- For a building with no route, the extra distance is unknown.
CREATE OR REPLACE TEMP VIEW gmt_q6 AS
SELECT count(*) FILTER (WHERE c.distance_m>b.distance_m) AS longer_routes,
       count(*) FILTER (WHERE c.status='unreachable') AS lost_access,
       count(*) FILTER (WHERE b.distance_m<=500 AND c.distance_m>500) AS crossed_500
FROM public.access_results b JOIN public.access_results c USING(building_id)
WHERE b.scenario='baseline' AND c.scenario='closure' AND b.distance_m IS NOT NULL;

-- Q7. How many simulated origins can reach each focus park within 500 m?
-- The same hypothetical grid is used at all three parks. Equal results are expected.
-- We cannot use this test to rank the real parks.
CREATE OR REPLACE TEMP VIEW gmt_q7 AS
SELECT site,max(simulated_origins) AS origins_per_run,
 max(within_500m) FILTER (WHERE scenario='baseline') AS before_closure,
 max(within_500m) FILTER (WHERE scenario='closure') AS after_closure
FROM public.park_demo_summary GROUP BY site;

-- Combined output: 14 rows. For individual results use SELECT * FROM gmt_q4; etc.
SELECT 'Q1' AS query_id,'Listed' AS dataset,district AS group_name,
 format('%s records | %s locations | %s missing sizes',records,locations,missing_sizes) AS result FROM gmt_q1
UNION ALL SELECT 'Q2','Listed',district,format('%s m mean nearest | %s locations over 500 m',mean_nearest_m,isolated_locations) FROM gmt_q2
UNION ALL SELECT 'Q3','Listed',district,format('%s km² merged buffer',footprint_km2) FROM gmt_q3
UNION ALL SELECT 'Q4','Simulation',scenario,format('%s / %s residents within 500 m (%s%%)',served,residents,served_pct) FROM gmt_q4
UNION ALL SELECT 'Q5','Simulation',scenario,format('%s overloaded sites | %s people above capacity',overloaded_sites,excess_people) FROM gmt_q5
UNION ALL SELECT 'Q6','Simulation','Road closures',format('%s longer routes | %s lost access | %s crossed 500 m',longer_routes,lost_access,crossed_500) FROM gmt_q6
UNION ALL SELECT 'Q7','Park simulation',site,format('Within 500 m: %s before, %s after | %s origins',before_closure,after_closure,origins_per_run) FROM gmt_q7
ORDER BY 1,3;
