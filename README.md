# GIS-Based Accessibility Analysis of Emergency Assembly Areas After Earthquakes in Ankara

## Course Information

- University: Hacettepe University
- Department: Geomatics Engineering
- Course: GMT 352 - Geographical Information Systems
- Project Type: Final Project
- Instructor: Dr. Berk Anbaroğlu
- Student: Taha Gökhan Kahraman

[Final report (9 pages)](report/GMT352_Final_Report.pdf) · [SQL setup](sql/README.md) · [Query results](results/05_Query_Results.csv) · [Findings](results/06_Query_Analysis.md)

## Study area and findings

We studied how emergency assembly areas are distributed in Mamak and Çankaya. We used the [GeoGow Ankara listing](https://geogow.net/dusuk/ankara), which gives 6 August 2026 as its AFAD/e-Devlet data date. The [GeoJSON](data/Ankara_Assembly_390.geojson) contains 390 records at 389 locations. Two Mamak records share a coordinate.

| Measure | Mamak | Çankaya |
|---|---:|---:|
| Listed records | 204 | 186 |
| Different locations | 203 | 186 |
| Mean distance to the nearest other location | 256.6 m | 417.1 m |
| Locations with no other point within 500 m | 15 | 30 |
| Merged 500 m buffer area | 52.65 km² | 78.48 km² |

We measured straight-line distances across the two districts. We merged buffers within each district. The two footprints may overlap. They cannot tell us how many residents can walk to a site.

## QGIS maps

[Map 1 • Assembly areas (PDF)](maps/Map_01_Assembly_Areas.pdf)

![Assembly points in Çankaya and Mamak](maps/Map_01_Assembly_Areas.webp)

[Map 2 • 500 m buffers (PDF)](maps/Map_02_Buffer_Analysis.pdf)

![Merged straight-line buffers by district](maps/Map_02_Buffer_Analysis.webp)

Basemap © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

## Walking and capacity tests

We generated 4,540 records across six tables. In our simulated street network, closures reduced the share of residents within a 500 m walk from 100% to 89.79%. The number of sites above test capacity rose from 88 to 103. The three park examples use identical artificial grids. These tests cannot estimate real walking access or provide emergency directions.

## Reproduce the work

Use PostgreSQL 17, PostGIS 3.6.2 and pgRouting 4.0.1. Follow the [setup instructions](sql/README.md) in an empty database. Run scripts 01–05 in order and compare the 14 rows from [seven queries](sql/05_Analysis_Queries.sql) with the saved results. In QGIS, display assembly_all_390 above assembly_union_500m in EPSG 32636.

## Project design

- [Problem, SDG and ethics](docs/01_Project_Definition.md) · [Literature review](docs/02_Literature_Review.md) · [Requirements](docs/03_Requirements_II.md)
- [ER diagram](docs/04_ER_Diagram.png) · [Class diagram](docs/05_Class_Diagram.png) · [Use cases](docs/06_Use_Case_Diagram.png) · [Sequence diagram](docs/07_Sequence_Diagram.png)
