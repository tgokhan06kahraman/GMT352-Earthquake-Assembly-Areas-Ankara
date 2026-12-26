# 3. System requirements and database design

GMT 352 · Ankara · Week 2

## What we want to measure

We want to find out how many residents can walk to an assembly area within 500 m. We also want to see what changes when some streets close. We will report results only for the part of Ankara covered by our data. This model is for planning exercises. It cannot confirm that a route is safe after an earthquake.

![Logical ER diagram with six tables](04_ER_Diagram.png)

## Who uses the system?

| User | Task | Output |
|---|---|---|
| Resident | Check access from a building in the example map | Walking distance and a possible route |
| Municipal planner | Find neighbourhoods with poor access | Population coverage and estimated capacity gaps |
| Disaster management team | Compare the two scenarios | Buildings that lose access and longer routes |
| GIS specialist | Check entrances, paths and boundaries | Map of data errors to fix before analysis |
| Database administrator | Check keys, permissions and record counts | Validation report |

## How the six tables work

- **neighbourhoods** stores district names and boundaries. Each building and assembly area belongs to one neighbourhood. We check points on boundaries before we assign them.
- **buildings** stores one entrance point per residential building and an estimated number of residents. We use no personal records.
- **assembly_areas** stores one entrance point per site, its size and its estimated capacity. We document the source or calculation for each estimate. Unknown capacity stays NULL.
- **walk_nodes** stores junctions and access points. Several entrances can connect to the same node. We check that connections do not cross walls or other barriers.
- **road_segments** connects two different nodes. We use paths that people can walk in both directions. Each segment has a positive length in metres and a flag for the closure test.
- **access_results** stores one result per building and scenario. The pair (building_id, scenario) must be unique. A building can reach a site in another neighbourhood.

## Rules for the analysis

1. We use PostgreSQL and PostGIS. We measure lengths in metres using WGS 84 / UTM zone 36N (EPSG 32636) for our Ankara study area. We check geometry and network connections before routing.
2. In **baseline**, we use all eligible walking paths. In **closure**, we remove segments with closed_in_test set to true. We keep the same population and sites in both runs.
3. We add the distance from the building entrance to its node, the shortest path between nodes and the distance to the site entrance. Both entrance distances are stored as access_m. We choose the nearest reachable site. If distances are equal, we choose the smaller area_id.
4. We use **within_500** for distances up to and including 500 m and **over_500** for longer routes. If there is no path, we record **unreachable** and leave area_id, distance_m and route NULL. We investigate missing or invalid input before running the model.
5. We count the residents of each building once per scenario. Coverage is 100 times the number of residents within 500 m divided by all residents in the study area. Unreachable buildings stay in the denominator. If the population is zero, we report no percentage.
6. We compare all residents assigned to each site with its estimated capacity. We report excess demand separately. We do not move people to another site when the nearest site is full. We report missing capacities as unknown.
7. We use 500 m as a comparison distance. Bektaş and Doğan (2024) used a radius. We use walking routes, so the results may differ. See [our literature review](02_Literature_Review.md).

## Tests for the database stage

| Test | Expected result |
|---|---|
| A route has 20 m, 450 m and 30 m sections | The total is 500 m and the building is within_500. |
| A closure increases this route to 650 m | The building moves to over_500. The increase is 150 m. |
| A closure removes every possible route | The building stays in the results as unreachable. |
| Two buildings with 80 and 60 residents use a site with capacity 120 | Excess demand is 20 people. |
| A second result uses the same building and scenario | The database rejects the duplicate. |
| We analyse 200 buildings in both scenarios | We get 400 results, including any unreachable buildings. |

## Data and quality checks

We plan to test each table with at least 200 artificial records and integrate a real geographic dataset. These are targets for Week 3. We will keep test data separate from the real study and record sources, dates, licences and any estimated fields. We use source_ref to link each input row to its source notes. Results inherit the data origin of their input network and sites. We will label maps that use simulated inputs.

We will check five outputs with SQL. These are the nearest site per building, coverage by neighbourhood, sites with excess demand, buildings that lose access and changes in walking distance for buildings with routes in both scenarios.
