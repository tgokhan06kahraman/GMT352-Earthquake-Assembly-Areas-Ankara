-- GMT 352 | Week 3 | Run once after 01_Create_Tables.sql, in a fresh Query Tool.
-- All six tables are synthetic. The selected parks are in separate views.
-- No deletion. Roll back the transaction on any error.
BEGIN;
SET LOCAL search_path = public;
DO $guard$
BEGIN
 IF current_database() <> 'gmt352_earthquake' THEN RAISE EXCEPTION 'Wrong database'; END IF;
 IF EXISTS (SELECT 1 FROM neighbourhoods UNION ALL SELECT 1 FROM walk_nodes
   UNION ALL SELECT 1 FROM buildings UNION ALL SELECT 1 FROM assembly_areas
   UNION ALL SELECT 1 FROM road_segments UNION ALL SELECT 1 FROM access_results)
 THEN RAISE EXCEPTION 'Project tables must be empty. No rows added.'; END IF;
END;
$guard$;

-- Grid spacing 225 m. Every cell has one site and three residential buildings.
CREATE TEMP TABLE grid_test ON COMMIT DROP AS
SELECT x,y,1+x+40*y AS nid,1+x/2+20*(y/2) AS cell_id,
       480000+225*x AS east,4400000+225*y AS north
FROM generate_series(0,39) AS u(x) CROSS JOIN generate_series(0,19) AS v(y);

INSERT INTO neighbourhoods(neighbourhood_id,district,name,geom,source_ref)
SELECT cell_id,'Synthetic district','Test cell '||cell_id,
 ST_Multi(ST_MakeEnvelope(east-112.5,north-112.5,east+337.5,north+337.5,32636)),
 'synthetic:grid-v1' FROM grid_test WHERE x%2=0 AND y%2=0;

INSERT INTO walk_nodes(node_id,geom,source_ref)
SELECT nid,ST_SetSRID(ST_MakePoint(east,north),32636),'synthetic:grid-v1' FROM grid_test;

INSERT INTO buildings(neighbourhood_id,node_id,residents_est,access_m,geom,source_ref)
SELECT cell_id,nid,10+(nid*17)%81,20,ST_SetSRID(ST_MakePoint(east+12,north+16),32636),
 'synthetic:grid-v1' FROM grid_test WHERE x%2=1 OR y%2=1 ORDER BY nid;

INSERT INTO assembly_areas(area_id,neighbourhood_id,node_id,area_m2,capacity_est,access_m,geom,source_ref)
SELECT cell_id,cell_id,nid,300+cell_id%40*10,90+(cell_id*13)%141,15,
 ST_SetSRID(ST_MakePoint(east-9,north-12),32636),'synthetic:grid-v1'
FROM grid_test WHERE x%2=0 AND y%2=0;

-- Close paths touching every fifth site and isolate the last corner in the test.
INSERT INTO road_segments(start_node_id,end_node_id,length_m,closed_in_test,geom,source_ref)
SELECT a.node_id,b.node_id,225,
 b.node_id=800 OR EXISTS (SELECT 1 FROM assembly_areas s
 WHERE s.area_id%5=0 AND s.node_id IN (a.node_id,b.node_id)),
 ST_MakeLine(a.geom,b.geom),'synthetic:grid-v1'
FROM walk_nodes a JOIN walk_nodes b ON b.node_id=a.node_id+40
 OR (b.node_id=a.node_id+1 AND a.node_id%40<>0)
ORDER BY a.node_id,b.node_id;

-- Keep the three identity sequences in sync with explicitly numbered rows.
SELECT setval(pg_get_serial_sequence('neighbourhoods','neighbourhood_id'),200),
 setval(pg_get_serial_sequence('walk_nodes','node_id'),800),
 setval(pg_get_serial_sequence('assembly_areas','area_id'),200);

-- Each building and site has its own distinct node. Undirected edges.
DO $routes$
DECLARE
 mode_name text;
 edges_sql text;
BEGIN
 FOREACH mode_name IN ARRAY ARRAY['baseline','closure'] LOOP
  edges_sql := 'SELECT segment_id AS id,start_node_id AS source,end_node_id AS target,
  length_m::float8 AS cost FROM public.road_segments';
  IF mode_name='closure' THEN edges_sql := edges_sql || ' WHERE NOT closed_in_test'; END IF;

  WITH best AS MATERIALIZED (
   SELECT DISTINCT ON (b.building_id) b.building_id,a.area_id,a.node_id AS dest,a.geom AS entrance,
          c.agg_cost::numeric+b.access_m+a.access_m AS metres
   FROM pgr_dijkstraCost(edges_sql,
     ARRAY(SELECT node_id::bigint FROM buildings),
     ARRAY(SELECT node_id::bigint FROM assembly_areas),false) c
   JOIN buildings b ON b.node_id=c.start_vid
   JOIN assembly_areas a ON a.node_id=c.end_vid
   WHERE c.agg_cost < 'Infinity'::float8
   ORDER BY b.building_id,metres,a.area_id
  )
  INSERT INTO access_results(building_id,area_id,scenario,distance_m,status,route)
  SELECT b.building_id,k.area_id,mode_name,k.metres,
    CASE WHEN k.area_id IS NULL THEN 'unreachable'
         WHEN k.metres<=500 THEN 'within_500' ELSE 'over_500' END,
    CASE WHEN k.area_id IS NOT NULL THEN (
      SELECT ST_AddPoint(ST_AddPoint(ST_MakeLine(n.geom ORDER BY p.path_seq),b.geom,0),k.entrance)
      FROM pgr_dijkstra(edges_sql,b.node_id::bigint,k.dest::bigint,false) p
      JOIN walk_nodes n ON n.node_id=p.node
    ) END
  FROM buildings b LEFT JOIN best k ON k.building_id=b.building_id;
 END LOOP;
 IF (SELECT count(*) FROM access_results)<>1200 OR
    (SELECT count(*) FROM road_segments)<>1540 OR
    EXISTS (SELECT 1 FROM access_results WHERE status<>'unreachable'
     AND (route IS NULL OR abs(ST_Length(route)-distance_m::float8)>0.001)) OR
    EXISTS (SELECT 1 FROM access_results WHERE scenario='baseline' AND status<>'within_500') OR
    NOT EXISTS (SELECT 1 FROM access_results WHERE scenario='closure' AND status='unreachable')
 THEN RAISE EXCEPTION 'Test network validation failed'; END IF;
END;
$routes$;

-- Ankara park case study. Approximate reference locations only.
-- Park entrances, official assembly status and capacity have not been verified.
-- Mapcarta points include OpenStreetMap data, (c) OpenStreetMap contributors.
-- https://www.openstreetmap.org/copyright
CREATE VIEW selected_parks AS
SELECT id,site,district,lat,lon,source_ref,'unverified'::text AS assembly_status,
 ST_Transform(ST_SetSRID(ST_MakePoint(lon::float8,lat::float8),4326),32636)::geometry(Point,32636) AS geom
FROM (VALUES
 (1,'50. Yıl Parkı','Çankaya',39.92380,32.87630,'https://ilceler.org/ankara/cankaya/park/50-yil-parki-59-park'),
 (2,'100. Yıl Cumhuriyet Millet Bahçesi','Mamak',39.90433,32.91431,'https://mapcarta.com/tr/N13988742801'),
 (3,'Kurtuluş Parkı','Çankaya',39.92676,32.86366,'https://mapcarta.com/28200398')
) AS p(id,site,district,lat,lon,source_ref);

-- QGIS reference circles. These are not walkable service areas.
CREATE VIEW park_radius_500m AS
SELECT id,site,ST_Buffer(geom,500,32)::geometry(Polygon,32636) AS geom FROM selected_parks;

CREATE VIEW park_spacing AS
SELECT a.id AS pair_from,b.id AS pair_to,a.site AS park_a,b.site AS park_b,
 round(ST_Distance(a.geom,b.geom)::numeric,1) AS straight_line_m,
 ST_DWithin(a.geom,b.geom,1000) AS circles_touch_or_overlap
FROM selected_parks a JOIN selected_parks b ON a.id<b.id;

-- Separate experiment for each park. Use the same hypothetical street pattern
-- to compare scenarios. These are neither surveyed streets nor real buildings.
-- The park point is local node 61. Each block is 100 m. All edges are undirected.
CREATE VIEW park_demo_edges AS
WITH nodes AS (
 SELECT p.id AS park_id, 1+11*y+x AS nid, x,y,
 ST_Translate(p.geom,(x-5)*100,(y-5)*100) AS pt
 FROM selected_parks p CROSS JOIN generate_series(0,10) AS i(x)
 CROSS JOIN generate_series(0,10) AS j(y)
)
SELECT a.park_id*10000+a.nid*2+(b.nid-a.nid=11)::int AS id,
 a.park_id,a.nid AS source,b.nid AS target,100::float8 AS cost,
 (a.x=5 AND b.x=6 AND a.y BETWEEN 2 AND 8) AS closed_in_test,
 ST_MakeLine(a.pt,b.pt)::geometry(LineString,32636) AS geom
FROM nodes a JOIN nodes b ON a.park_id=b.park_id AND
 ((a.x+1=b.x AND a.y=b.y) OR (a.y+1=b.y AND a.x=b.x));

-- 120 simulated origins per park, excluding the park itself.
CREATE VIEW park_demo_access AS
SELECT (p.id*1000+sc.k*200+r.end_vid)::int AS id,p.site,sc.scenario,
 r.end_vid AS origin_id,r.agg_cost AS walk_m,r.agg_cost<=500 AS within_500,
 ST_Translate(p.geom,(((r.end_vid-1)%11)-5)*100,(((r.end_vid-1)/11)-5)*100)::geometry(Point,32636) AS geom
FROM selected_parks p CROSS JOIN (VALUES (0,'baseline'),(1,'closure')) AS sc(k,scenario)
CROSS JOIN LATERAL pgr_dijkstraCost(
 format('SELECT id,source,target,cost FROM public.park_demo_edges WHERE park_id=%s %s',
 p.id,CASE WHEN sc.k=1 THEN 'AND NOT closed_in_test' ELSE '' END),
 61::bigint,ARRAY(SELECT g::bigint FROM generate_series(1,121) AS origins(g) WHERE g<>61),false) r;

CREATE VIEW park_demo_summary AS
SELECT site,scenario,count(*) AS simulated_origins,
 count(*) FILTER (WHERE within_500) AS within_500m
FROM park_demo_access GROUP BY site,scenario;
DO $check$
BEGIN
 IF (SELECT count(*) FROM park_demo_access)<>720 THEN
 RAISE EXCEPTION 'Park demo validation failed'; END IF;
END;
$check$;
COMMIT;

SELECT 'neighbourhoods' AS table_name,count(*) AS synthetic_rows FROM public.neighbourhoods
UNION ALL SELECT 'walk_nodes',count(*) FROM public.walk_nodes
UNION ALL SELECT 'buildings',count(*) FROM public.buildings
UNION ALL SELECT 'assembly_areas',count(*) FROM public.assembly_areas
UNION ALL SELECT 'road_segments',count(*) FROM public.road_segments
UNION ALL SELECT 'access_results',count(*) FROM public.access_results
ORDER BY table_name;
