# Create data for the Geopackage Creator app

Updated: July 26, 2026

This folder contains all the scripts needed to create the 3 datasets required by the Geopackage Creator app:

- bp_datasets.gpkg
- projected.gpkg
- species.gpks

## Step 1 - Create BP area of interest

- Objective: Create a geopackage containing the FDAs, SBFI grids (10x10 km), and AOI boundary for the area of interest (which is defined by the extent of the FDAs that were selected manually).
- Script: create_bp1_aoi.R
- Input: 
  - planning_region_extent.gpkg (layers: fda)
  - canada_sbfi_grids.gpkg (layers: SBFI_10x10k)
- Output:
  - bp_aoi.gpkg (layers: fda, grd, bnd)

## Step 2 - Create BC linear and areal disturbances

- Objective: Create a geopackage containing linear and areal disturbances for BC.
- Script: create_bp2_bc.R
- Input: 
  - dgtl_road_atlas.gdb (layers: TRANSPORT_LINE)
  - BC_CEF_Human_Disturbance_2021.gdb
- Output:
  - bc_disturbances.gpkg (layers: bc_line, bc_poly)

## Step 3 - Create data package (bp_datasets.gpkg) for the disturbance_explorer app

- Objective: Create a geopackage with aoi, grid, FDAs, disturbances, protected areas
- Script: create_bp3_main.R
- Input: 
  - bp_aoi.gpkg (layers: fda, grid, bnd)
  - yg_bp_disturbances.gpkg (layers: sd_line, sd_poly)
  - bc_disturbances.gpkg (layers: bp_line, bp_poly)
  - ca_datasets.gdb (layers: CPCAD_Dec2021)
- Output:
  - bp_datasets.gpkg (layers: sd_line, sd_poly, fires)

## Step 4 - Add fires (nfdb, nbac, mixed?)

- Objective: Create "fires" layer defined by nbac 1972-2025 and nfdb 19XX-1971
- Script: Create_bp4_fire.R
- Input:
  - NFDB_poly_1972to2024_20250630_large_fires.shp (not used)
  - NBAC_merged_1972_to_2025_20260513.shp (primary data)
  - geoyukon/Fire_History.gdb (secondary data; adds older fires (<1972) for yukon)
- Output:
  - bp_datasets.gpkg (layers: fires)

## Step 5 - Create projected mines geopackage

## Step 6 - Create species distributions geopackage