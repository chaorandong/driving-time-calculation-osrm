# Drive Time Calculation
This repository contains R scripts for calculating driving time and distance using the Open Source Routing Machine (OSRM).

## Workflow

### Set-Up
Before running the scripts, the following steps need to be completed:

1. Download OpenStreetMap data.
There're several ways to obtain OpenStreetMap data. In this project, the `.osm.pbf` file for Ontario was downloaded directly from Geofabrik:  
https://download.geofabrik.de/

2. Set up the OSRM backend using Docker.
Several tutorials are available online that describe how to build an OSRM server using Docker. One example is:  
https://blog.afi.io/blog/introduction-to-osrm-setting-up-osrm-backend-using-docker/

In this project, the OSRM server was built using the contraction hierarchies (CH) routing algorithm rather than the multi level Dijkstra approach.

### Data Preparation

The OSRM computation requires the longitude and latitude of both origin and destination locations. In this study, the coordinates of origins (residential postal codes) were derived using PCCF+ through the following steps:

1. Download all postal codes from PCCF.

2. Run the postal code datasets through PCCF+ SAS programs.

   - Two sets of postal codes were prepared and processed using different PCCF and PCCF+ versions.
   - For data from 2015 to 2018, PCCF 7B (Released Aug 2018) and PCCF+ 7B (Released Nov 2018) were used.
   - For data from 2019 to 2023, PCCF 8B (Released Dec 2023) and PCCF+ 8B (Released Dec 2023) were used.
   - For both conversions, the random seed was set to 20250331.

The original PCCF file is provided in `.txt` format.  
`01_pccf_conversion.R` contains the code used to clean the PCCF data, filter province specific records, convert the data into the format required for PCCF+, and export the file in `.csv` format.

`02_pccf_clean.R` contains code to clean the PCCF+ output. Records with error or warning link types are removed.

For destination coordinates, Google Maps was used to identify the geographic locations of the facilities. The coordinates of the five tertiary hospitals and eight Satellite Centres are stored in `on_cp_coord_fac.xlsx`.

### Travel Statistics Calculation

`03_osrm_analysis.R` contains the code used to run the OSRM analysis. The script first performs data cleaning and then sends routing requests to the OSRM server in batches. The resulting travel distance and duration are stored in a long format dataset.