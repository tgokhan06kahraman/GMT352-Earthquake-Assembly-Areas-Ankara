# SQL results and discussion

GMT 352 | Mamak and Çankaya, Ankara | Taha Gökhan Kahraman

We ran seven queries and obtained 14 result rows. Q1–Q3 use listed assembly areas. Q4–Q7 test how the system works on simulated walking networks.

## Q1–Q3. Distribution of listed assembly areas

| Measure | Mamak | Çankaya |
|---|---:|---:|
| Listed areas | 204 | 186 |
| Distinct locations | 203 | 186 |
| Missing area sizes | 0 | 1 |
| Mean distance to the nearest other location | 256.6 m | 417.1 m |
| Locations with no other point within 500 m | 15 | 30 |
| Area of merged 500 m buffers | 52.65 km² | 78.48 km² |

We found 390 records at 389 locations. Two market areas in Mamak share the same coordinates. We kept both records and counted that point once in the distance analysis. We left one missing area size in Çankaya blank.

We measured straight-line distances to the nearest other point in either district. In Çankaya, 30 of 186 locations (16.1%) had no other point within 500 m. In Mamak, the figure was 15 of 203 (7.4%). Planners can check these locations first when looking for alternative sites.

We merged overlapping circles separately for each district. Çankaya had a larger combined buffer area even though it had fewer sites. Circles can cross district boundaries. These figures do not tell us how many residents can walk to a site.

## Q4–Q6. Simulated road closures

| Measure | Baseline | After closures |
|---|---:|---:|
| Residents within 500 m by walking route | 30,043 | 26,975 |
| Share of all simulated residents | 100.00% | 89.79% |
| Sites above estimated capacity | 88 | 103 |
| People above capacity across overloaded sites | 3,506 | 7,379 |

We used 600 buildings and 200 sites on a test network. After closures, 3,068 fewer residents could reach a site within 500 m. The share fell by 10.21 percentage points. Routes became longer than 500 m for 59 buildings. One more building lost access completely.

We assigned residents to the nearest reachable site before checking capacity. Total excess demand increased by 3,873 people. Even in the baseline, 88 sites were overloaded despite full access within 500 m. A short route alone does not guarantee enough space.

## Q7. Three park scenarios

We tested 50. Yıl Parkı, 100. Yıl Cumhuriyet Millet Bahçesi and Kurtuluş Parkı. At each park, 60 of 120 test points (50.00%) were within a 500 m walk before closures. This fell to 37 of 120 (30.83%). We used the same artificial street grid and closure pattern at all three parks, so the results were identical.

## Limits and sources

We used the [GeoGow Ankara list](https://geogow.net/dusuk/ankara), which reports an AFAD/e-Devlet data date of 6 August 2026. The points are reference locations. We did not verify current entrances or safe routes. The simulation cannot rank the real parks or estimate access for the actual population of Ankara. For that, we would need local pedestrian routes, verified entrances, population data and usable site capacities.

The project files 05_Analysis_Queries.sql and 05_Query_Results.csv contain the queries and their output.
