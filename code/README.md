# disturbance_code

R and Google Earth Engine (GEE) scripts for the [BEACONs Project](https://beaconsproject.ca/) Yukon/NWT/northern BC surface disturbance mapping work. The code turns hand-digitized disturbance data (from Yukon Government and BEACONs Project mapping teams) into standardized, merged jurisdiction- and regional-level disturbance datasets, and packages those datasets for use in the BEACONs web apps (e.g. `disturbance_explorer`).

Author: Pierre Vernier

## Repository structure

The numbered top-level folders reflect the overall workflow, from preparing digitizing packages through to app-ready data:

| Folder | Purpose |
|---|---|
| [`1_pre_digitizing/`](1_pre_digitizing) | Builds the study grid and per-area digitizing packages (geopackages combining existing YG disturbance data, BP template layers, and ancillary layers) handed out to the digitizing team, and prioritizes which grid cells to digitize next. |
| [`2_post_digitizing/`](2_post_digitizing) | Validates, standardizes, and merges the disturbance data digitized by YG and by BP across all mapping project areas (FDAs, IPCAs, Little Rancheria, Finlayson, Clear Creek, Klaza, etc.) into single YG, BP, and combined YG+BP linear/areal disturbance layers, and tracks how much of the overall region has been mapped. |
| [`3_gen_apps_data/`](3_gen_apps_data) | Assembles the geopackages used by the BEACONs web apps from the `2_post_digitizing` outputs plus external reference data - BC disturbance/roads, fire history, protected areas, intact forest landscapes, mining claims, and species distributions. |
| [`4_gen_regional_data/`](4_gen_regional_data) | Extends the disturbance database to a broader regional scale (beyond the core Yukon mapping extent), including merging additional project areas and incorporating disturbance data for northeastern BC and Alberta. |
| [`R/`](R) | Shared R helper functions sourced by the scripts above - fixing/standardizing disturbance attributes (`fix_features.R`), finding and removing duplicate digitizing (`fix_duplicates.R`), QA on overlapping/duplicate geometries (`flag_overlapping_features.R`, `count_exact_overlaps.R`, `test_overlaps.R`), and generating a metadata summary of the layers in a folder of geopackages (`meta.R`). |
| [`gee/`](gee) | Google Earth Engine JavaScript scripts for pulling ancillary raster datasets for the study area (elevation, forest harvest and species, historical and current land cover) and exporting them to Google Drive. |

Each of the `2_post_digitizing` and `3_gen_apps_data` folders has its own README with a detailed script-by-script breakdown and suggested run order; start there when working within a given stage.

## General workflow

```
1_pre_digitizing  ──►  (digitizing by YG / BP teams, outside this repo)  ──►  2_post_digitizing  ──►  3_gen_apps_data  ──►  BEACONs web apps
                                                                                      │
                                                                                      └──►  4_gen_regional_data
```

1. **`1_pre_digitizing`** creates the digitizing packages.
2. Digitizing itself is done by the YG and BP teams in ArcGIS Pro, outside this repo.
3. **`2_post_digitizing`** validates and merges the digitized output into consistent jurisdiction-level disturbance layers.
4. **`3_gen_apps_data`** combines those layers with external reference data to build the packages consumed by the web apps.
5. **`4_gen_regional_data`** extends the merged disturbance data to a wider regional footprint.

## Requirements

- **R** with `sf`, `terra`, `dplyr`/`tidyverse`, `nngeo`, and `mapview`.
- Access to the project's Google Shared Drive(s) (mounted/synced locally, e.g. under `G:/Shared drives/Disturbance Mapping...`), which many scripts read from and write to directly.
- A [Google Earth Engine](https://earthengine.google.com/) account and access to the `projects/ee-vernier/...` assets referenced in the `gee/` scripts, to run those exports.

## Notes

- Scripts generally assume their containing folder is the R working directory, with sibling `../data` or `../Data` (folder casing is inconsistent across scripts) and `../R` folders.
- Several scripts contain machine-specific paths (e.g. `C:/Users/PIVER37/...`) that will need updating when run on a different machine.
- All spatial data is standardized to EPSG:3578 (Yukon Albers equal area).
- Older or superseded scripts are kept in `archive` subfolders within each stage rather than being deleted.
