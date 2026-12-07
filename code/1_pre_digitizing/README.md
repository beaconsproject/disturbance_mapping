Preparing datasets for digitizing
Pierre Vernier
2023-12-06

## Digitizing (2022)
  - Maegan, Hugues, and Marc all digitized a portion of FDA 10AB
  - Separate shapefiles for linear and areal disturbances were used to digitize new disturbances (6 shapefiles)
  - The existing YG disturbance file was edited in turn by each person (1 shapefile)
  - The 7 input files were used in the above scripts to created an up-to-date disturbance geopackage for FDA 10AB

## Digitizing (2023)
  - Maegan, Hugues, Kim, Mary, and Ingrid digitized portions of FDAs or caribou ranges
  - Geopackages were used instead of shapefiles, with each geopackage containing existing
    YG disturbance layers, template BP disturbance layers, and ancillary layers

## Scripts to create digitizing packages

### 1_gen_100k_grid.R
  - Create Yukon-wide 100-km2 grid
  
### 2_fix_fda10ab_and_merge.R
  - This is the same script as merge_10ab_v3.R in the "merging" folder; it can be deleted eventually

### 2_fix_klaza.R
  - Convert linear and areal disturbance shapefiles to GPKG layers and rename fields to be consistent with YG

### 3_gen_data_packages.R
  - Create data packages for digitizing
  
### 4_id_priority_grids.R
  - Prioritizing 1-km grids to digitize based on YG and SPOT years

