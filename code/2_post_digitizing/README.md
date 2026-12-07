# 2_post_digitizing

R scripts that validate, standardize, and merge surface disturbance data digitized by the Yukon Government (YG) and by the BEACONs Project (BP) across a series of mapping project areas in the Yukon, Northwest Territories, and northern BC. The scripts turn per-project digitizing outputs into a single, consistent set of linear and areal disturbance layers, and track how much of the overall study region has been mapped.

Author: Pierre Vernier

## Pipeline order

The scripts are numbered to reflect the order they're meant to be run in:

1. `1_validate_revise_yg_data.R` - clean up the YG data.
2. `2.1` – `2.11` - process each digitizing project individually. These can be run in any order relative to each other, and only need to be re-run when a project's digitizing package changes.
3. `3_update_bp_mapping_extent.R` - build the combined BP mapping extent from the project boundaries.
4. `4_merge_bp_data.R` - merge all BP project features into one dataset (depends on the outputs of step 2).
5. `5_merge_yg_and_bp_data.R` - combine the YG and BP datasets (depends on the outputs of steps 1 and 4).
6. `6_update_mapping_extent.R` - build the final mapping-extent geopackage used downstream (depends on the outputs of steps 1, 3, and 5, plus some external reference layers).

## Script descriptions

### 1_validate_revise_yg_data.R

Reads YG's Surface Disturbance Mapping Extent, Linear Features, and Areal Features from their source geodatabase (`G:/Shared drives/Disturbance Mapping/gisdata/YT/YG_SurfaceDisturbance`). Recodes combinations of `TYPE_INDUSTRY` and `TYPE_DISTURBANCE` that were flagged as invalid or inconsistent during validation (e.g. mining access roads reclassified as Transportation, pipelines reclassified as Oil and Gas). Writes `yg_extent`, `yg_line`, and `yg_poly` layers to `../data/jurisdictions/yg_disturbances.gpkg`.

### 2.x_validate_update_*.R - one script per digitizing project

| Script | Project | Region |
|---|---|---|
| 2.1 | FDA_10AA_001 | YT |
| 2.2 | FDA_10AA_002 | YT |
| 2.3 | FDA_10AB | YT |
| 2.4 | FDA_10AD | YT |
| 2.5 | FDA_10BC | YT |
| 2.6 | IPCA Tu Ball | YT |
| 2.7 | IPCA Tu Cho | NT |
| 2.8 | Little Rancheria | BC/YT |
| 2.9 | Finlayson | YT |
| 2.10 | Clear Creek | YT |
| 2.11 | Klaza | YT |

Each script follows the same general pattern: read the project's `Data_package.gpkg` (produced by the digitizing team), extract the project boundary, read the BP-digitized (and, for the older FDA/IPCA projects, separately-digitized YG) linear and areal features, keep only records flagged `DATABASE == 'Most Recent'` (i.e. drop retired/superseded digitizing), apply standard attribute fixes, reproject to EPSG:3578, and write `boundary`, `bp_line`, `yg_line` (where applicable), `sd_line`, `bp_poly`, `yg_poly` (where applicable), and `sd_poly` layers to a project-specific geopackage in `../Data/projects/`.

A few things differ project to project:

- The five FDA scripts (2.1, 2.2, 2.4, 2.5) and the two IPCA scripts (2.6, 2.7) source `fix_features.R` for `fix_linear_features()` / `fix_areal_features()`. FDA_10AB (2.3) also uses these functions and additionally drops 24 specific `REF_ID`s that were found not to be visible in the imagery.
- Little Rancheria (2.8) and Finlayson (2.9) have no separate YG digitizing - they read only `sd_line`/`sd_poly` from the project package (blank/NA-filling the standard attribute columns) and, for Little Rancheria, append an extra "bits to add" geopackage before clipping to the project boundary.
- Clear Creek (2.10) and Klaza (2.11) are the newest projects and instead source `../R/fix_duplicates.R`, using `report_dup_groups()` and `dedupe_by_image_date()` to report and remove duplicate digitizing.

**Note:** `fix_features.R` and `../R/fix_duplicates.R` are sourced by relative path but are not present in this folder - they must exist one level up (or alongside these scripts, depending on the working directory) for the 2.x scripts to run.

### 3_update_bp_mapping_extent.R

Builds the overall BP mapping extent by unioning the FDA grid (`nhn_yt_grid`), Tu Ball, and Tu Cho boundaries, then adding the Little Rancheria, Finlayson, Clear Creek, and Klaza project boundaries (each tagged with `PROJECT`, `PROJECT_YEAR`, `IMAGERY_YEARS_APPROX`). Writes the `bp_mapping_extent` layer back to the source geopackage, and to `../Data/mapping_extent.gpkg` and `../data/jurisdictions/bp_disturbances.gpkg`.

### 4_merge_bp_data.R

Reads the `sd_line`/`sd_poly` layers written by each of the 2.x scripts and combines them into single `bp_line` and `bp_poly` datasets, assigning new sequential `bp#` `REF_ID`s. Newer project areas (Little Rancheria, then Finlayson) are layered on top of the older FDA/IPCA data using `st_difference` to remove overlap; Clear Creek and Klaza are appended directly since they don't overlap the others. Writes `bp_extent`, `bp_line`, and `bp_poly` to `../Data/jurisdictions/bp_disturbances.gpkg`.

### 5_merge_yg_and_bp_data.R

Combines the YG dataset (from script 1) with the merged BP dataset (from script 4). YG linear and areal features are clipped with `st_difference` to the area outside the BP mapping extent, so BP digitizing takes precedence wherever both jurisdictions mapped the same ground. Writes combined `yg_bp_extent`, `yg_bp_line`, and `yg_bp_poly` layers to `../data/jurisdictions/yg_bp_disturbances.gpkg`.

### 6_update_mapping_extent.R

Assembles the final `mapping_extent.gpkg` used downstream (e.g. by the Beacons apps): copies over the `fda`/`grid`/`bnd` reference layers, adds the YG-only and combined YG+BP mapping extents, computes the portion of the overall planning region not yet mapped by either YG or BP (`st_difference` against the full planning grid), and adds the BEAD program extent.

## Data flow

```
1_validate_revise_yg_data.R ────────────────────────────┐
                                                        │
2.1 … 2.11 (per-project scripts) ──┐                    │
                                   ▼                    │
                    4_merge_bp_data.R                   │
                    (needs 3_update_bp_mapping_extent   │
                     .R output for bp_extent)           │
                                   │                    │
                                   ▼                    ▼
                        5_merge_yg_and_bp_data.R ───────┘
                                   │
                                   ▼
                    6_update_mapping_extent.R
```

## Requirements

R packages used across these scripts: `sf`, `terra`, `dplyr` / `tidyverse`, `nngeo`, `mapview`.

## Paths and conventions

- Scripts assume the working directory is `2_post_digitizing` itself, with sibling folders `../Data` or `../data` (both are used - inconsistently - across scripts) and `../R`.
- Several scripts read directly from the Google shared drive (`G:/Shared drives/Disturbance Mapping...` and `G:/Shared drives/Disturbance Mapping (digitizing)/...`), which must be mounted/synced locally under that drive letter.
- Output geopackages are organized under `../Data/projects/` (one per digitizing project) and `../data/jurisdictions/` (jurisdiction-level YG, BP, and combined YG+BP datasets).
- All spatial data is standardized to EPSG:3578.

## Notes

- Script header comments record revision and last-run dates; these range from 2024-08 to 2026-09, reflecting that projects are added to the pipeline as digitizing for each area is completed.
- Older/superseded versions of parts of this pipeline are kept in the `archive (2023)`, `archive (2024)`, and `archive 2026-08-10` subfolders.
