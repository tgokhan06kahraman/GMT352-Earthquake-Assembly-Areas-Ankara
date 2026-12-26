# Reproduce the analysis

We used PostgreSQL 17 with PostGIS 3.6.2 and pgRouting 4.0.1. Start with an empty database named `gmt352_earthquake`. Enable both extensions in this database.

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgrouting;
```

Run the SQL files in numerical order in pgAdmin. Run each file as a whole.

1. Create six tables in the public schema.
2. Generate 4,540 test records and run the closure scenarios. This step requires empty tables. The three park examples use identical simulated street grids.
3. Create the 14-site pilot views.
4. Create the full point and buffer views for Mamak and Çankaya. We count the 14 sites only once in the full dataset.
5. Run seven queries. Compare the 14 output rows with [the CSV](../results/05_Query_Results.csv) and [our findings](../results/06_Query_Analysis.md).

For QGIS, use assembly_all_390 and assembly_union_500m in EPSG 32636. The [GeoJSON](../data/Ankara_Assembly_390.geojson) is a WGS 84 copy for display. Do not import it again for the queries.

The [GeoGow Ankara listing](https://geogow.net/dusuk/ankara) reports 6 August 2026 as its AFAD/e-Devlet data date. We kept 390 entries at 389 positions. Each row includes its source page. Circles show straight-line distances. We use synthetic data for walking and capacity tests. This project cannot provide emergency directions.
