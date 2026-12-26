-- GMT352 | 03 | Mamak and Çankaya, Ankara | UTF-8
-- Use after 02_Ankara_Three_Parks.sql. Adds views only. Existing data is unchanged.
-- GeoGow reports an AFAD/e-Devlet snapshot from 6 August 2026.
-- https://geogow.net/dusuk/ankara  |  Full source URLs in source_ref
-- Illustrative sample. Points are not verified entrances. Gross areas are not capacities.
-- We retain the original three points for the separate network demo in file 02.
-- This overview uses the source coordinates for all 14 records, including the first three.
-- ID 2 is an approximate match to EGE MILLET BAHCESI, about 19 m from the original point.
-- For planning exercises only. Always check current official designations separately.
BEGIN;
SET LOCAL search_path = public;
DO $guard$
BEGIN
 IF current_database() <> 'gmt352_earthquake' THEN RAISE EXCEPTION 'Wrong database'; END IF;
END;
$guard$;

CREATE OR REPLACE VIEW study_parks_14 AS
SELECT id,site,district,lat,lon,gross_m2,
 CASE WHEN id=2 THEN 'EGE MİLLET BAHÇESİ' ELSE site END AS listing_label,
 CASE WHEN id=2 THEN 'possible alias' ELSE 'listed park' END AS match_note,
 id<=3 AS focus_park,
 'https://geogow.net/dusuk/ankara/'||path AS source_ref,
 ST_Transform(ST_SetSRID(ST_MakePoint(lon::float8,lat::float8),4326),32636)::geometry(Point,32636) AS geom
FROM (VALUES
(1,'50. Yıl Parkı','Çankaya',39.92399,32.87666,148314,'cankaya/dilekler'),
(2,'100. Yıl Cumhuriyet Millet Bahçesi','Mamak',39.90418,32.91442,85941,'mamak/ege'),
(3,'Kurtuluş Parkı','Çankaya',39.92668,32.86365,119257,'cankaya/fidanlik'),
(4,'Konservatuarlar Parkı','Çankaya',39.93383,32.87672,8166,'cankaya/cebeci'),
(5,'Milli Egemenlik Parkı','Çankaya',39.91171,32.85385,57181,'cankaya/kavaklidere'),
(6,'Cemal Süreyya Parkı','Çankaya',39.90398,32.84621,9798,'cankaya/ayranci'),
(7,'Seğmenler Parkı','Çankaya',39.89485,32.86302,75186,'cankaya/cankaya'),
(8,'Botanik Parkı','Çankaya',39.88794,32.85653,71586,'cankaya/cankaya'),
(9,'Aşık Mahsuni Şerif Parkı','Mamak',39.89642,32.91744,4826,'mamak/ege'),
(10,'Kanuni Parkı','Mamak',39.90694,32.90081,4766,'mamak/mutlu'),
(11,'Bağlarbaşı Parkı','Mamak',39.92588,32.88774,812,'mamak/abidinpasa'),
(12,'Şehit Cihan Bayık Parkı','Mamak',39.92178,32.88812,6991,'mamak/akdere'),
(13,'Şafaktepe Parkı','Mamak',39.93701,32.88895,44339,'mamak/safaktepe'),
(14,'Feyzullah Çınar Parkı','Mamak',39.92454,32.90476,3966,'mamak/tuzlucayir')
) AS p(id,site,district,lat,lon,gross_m2,path);

CREATE OR REPLACE VIEW study_buffers_500m AS
SELECT id,site,district,focus_park,
 ST_Buffer(geom,500,64)::geometry(Polygon,32636) AS geom
FROM study_parks_14;

-- Nearest other sampled site, including those across district boundaries.
CREATE OR REPLACE VIEW study_nearest_park AS
SELECT a.id,a.site,a.district,b.site AS nearest_site,
 round(ST_Distance(a.geom,b.geom)::numeric,1) AS straight_line_m
FROM study_parks_14 a CROSS JOIN LATERAL
 (SELECT c.site,c.geom FROM study_parks_14 c WHERE c.id<>a.id
 ORDER BY ST_Distance(a.geom,c.geom),c.id LIMIT 1) b;

-- Pairs whose reference circles overlap. No walking distance is implied.
CREATE OR REPLACE VIEW study_overlaps AS
SELECT a.id AS id_a,b.id AS id_b,a.site AS site_a,b.site AS site_b,
 round(ST_Distance(a.geom,b.geom)::numeric,1) AS distance_m,
 round(ST_Area(ST_Intersection(x.geom,y.geom))::numeric,1) AS overlap_m2
FROM study_buffers_500m x JOIN study_buffers_500m y ON x.id<y.id
JOIN study_parks_14 a ON a.id=x.id JOIN study_parks_14 b ON b.id=y.id
WHERE ST_Intersects(x.geom,y.geom);

DO $check$
BEGIN
 IF (SELECT count(*) FROM study_parks_14)<>14 OR
    (SELECT count(DISTINCT id) FROM study_parks_14)<>14 OR
    (SELECT count(*) FROM study_buffers_500m WHERE ST_IsValid(geom))<>14 OR
    (SELECT count(*) FROM study_parks_14 WHERE district='Mamak')<>7 OR
    (SELECT count(*) FROM study_parks_14 WHERE district='Çankaya')<>7
 THEN RAISE EXCEPTION 'Check the study sample'; END IF;
END;
$check$;
COMMIT;

-- Expected: two districts, seven sites each. Counts refer to the sample only.
SELECT district,count(*) AS park_count,count(*) FILTER (WHERE focus_park) AS original_three
FROM public.study_parks_14 GROUP BY district ORDER BY district;
