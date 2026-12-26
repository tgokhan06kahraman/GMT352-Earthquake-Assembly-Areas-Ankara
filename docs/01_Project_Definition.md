# 1. Project Definition

## 1.1 Introduction

Earthquakes are natural disasters that can cause serious
damage to buildings, roads and infrastructure. After an
earthquake, people need to reach emergency assembly areas.

In this project, we aim to develop a GIS-based system to
analyse the accessibility of emergency assembly areas in
Ankara, Türkiye.

We plan to use spatial data, database management systems
and network analysis methods.

## 1.2 Problem Definition

Emergency assembly areas are important for disaster
preparedness. However, their locations and capacities may
not meet the needs of all residents.

Some residential buildings may be far from assembly areas.
In addition, some roads may become unavailable after an
earthquake.

The nearest assembly area by straight-line distance may
not be the nearest one by walking distance.

In this project, we aim to answer the following questions:

- How are emergency assembly areas distributed in Ankara?
- Which assembly area is closest to each residential building
  by walking distance?
- Which residential buildings have limited accessibility?
- Is the estimated capacity of each assembly area sufficient
  for the assigned population?
- How do simulated road closures affect accessibility?

## 1.3 Sustainable Development Goals

Our project is related to the United Nations Sustainable
Development Goals (SDGs).

### SDG 11 - Sustainable Cities and Communities

SDG 11 aims to make cities inclusive, safe, resilient and
sustainable.

Our project mainly focuses on Target 11.5, which aims to
reduce deaths, affected populations and economic losses
caused by disasters.

### Indicator 11.5.1

This indicator measures the number of deaths, missing
persons and directly affected persons caused by disasters
per 100,000 people.

Our system supports disaster preparedness by identifying
areas with limited access to emergency assembly areas.

We plan to calculate the following local indicators:

- Percentage of residents within 500 metres of walking
  distance from an assembly area.
- Average walking distance to the nearest assembly area.
- Percentage of residents with limited accessibility.
- Number of assembly areas with insufficient estimated
  capacity.

We use 500 metres as a project scenario for comparison.

These local indicators do not directly measure the official
UN indicator. However, they can help planners identify
areas that may need improvements before a disaster.

## 1.4 Legal Aspects

We will consider the Turkish Personal Data Protection
Law No. 6698 (KVKK).

We will not collect personal information such as names,
identification numbers or personal phone numbers.

We will use aggregated population data and artificial
records when necessary.

We will check the licences and usage conditions of all
datasets before using or sharing them.

We will provide references for the original data sources.

## 1.5 Ethical Aspects

We will consider the following ethical principles:

- Protecting personal privacy.
- Providing clear information about data sources.
- Considering people with limited mobility.
- Avoiding discrimination between neighbourhoods.
- Explaining the limitations of our analysis.
- Separating artificial data from real data.

Our system is designed for academic analysis and planning.
It should not be used as an official emergency navigation
system.

## 1.6 Mini-world

Our mini-world represents a simplified part of Ankara
that includes residential buildings, neighbourhoods,
emergency assembly areas and pedestrian roads.

Each residential building belongs to a neighbourhood
and has an estimated population.

Each emergency assembly area has a location and may
have a known or estimated capacity.

Road segments form a network that people can use
to reach emergency assembly areas.

We calculate walking distances between residential
buildings and assembly areas.

We also create road closure scenarios to investigate
possible accessibility problems after an earthquake.

## 1.7 Actors and Stakeholders

### Residents

Residents can view nearby assembly areas and compare
walking distances.

### Municipal Authorities

Municipal authorities can identify neighbourhoods
with limited accessibility and plan new assembly areas.

### Disaster Management Authorities

Disaster management authorities can evaluate accessibility
and capacity under different road closure scenarios.

### GIS Specialists

GIS specialists can manage spatial data, perform network
analysis and prepare accessibility maps.

### Database Administrator

The database administrator can manage database tables,
user permissions and data integrity.

## 1.8 Functional Requirements

- FR01: The system shall store neighbourhood boundaries.
- FR02: The system shall store residential building locations.
- FR03: The system shall store assembly area locations
  and capacity information.
- FR04: The system shall store pedestrian road segments.
- FR05: The system shall calculate the shortest available
  walking route.
- FR06: The system shall identify buildings outside
  the selected walking distance.
- FR07: The system shall compare estimated population
  and assembly area capacity.
- FR08: The system shall display analysis results on maps.
- FR09: The system shall support simulated road closures.
- FR10: The system shall compare accessibility results
  before and after simulated road closures.

## 1.9 Non-Functional Requirements

- NFR01: The system shall protect personal privacy.
- NFR02: The database shall prevent invalid relationships
  between records.
- NFR03: The system shall use a suitable projected
  coordinate system for distance calculations.
- NFR04: The maps shall be clear and easy to understand.
- NFR05: The system shall distinguish real and artificial
  data.
- NFR06: The analysis shall be reproducible using
  documented SQL queries and input datasets.

## 1.10 References

- United Nations, Sustainable Development Goal 11.
  https://sdgs.un.org/goals/goal11

- United Nations, Indicator 11.5.1 Metadata.
  https://unstats.un.org/sdgs/metadata/files/Metadata-11-05-01.pdf

- Ankara Metropolitan Municipality.
  https://www.ankara.bel.tr/toplanma-alanlari

- Ankara Provincial Disaster and Emergency Directorate.
  https://ankara.afad.gov.tr/toplanma-alanina-erisim

- Turkish Personal Data Protection Authority.
  https://www.kvkk.gov.tr/
