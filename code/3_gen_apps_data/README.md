# 3_gen_apps_data

R scripts that assemble the geopackages used by the Beacons web apps (e.g. the disturbance_explorer app) from the outputs of the digitizing pipeline (`2_post_digitizing`) plus a range of external reference datasets - BC disturbance/roads data, fire history, protected areas, intact forest landscapes, mining claims, and species distributions.

Author: Pierre Vernier

## Suggested run order

The `bp1`–`bp6` prefixes reflect the intended order, though not every script needs to be re-run every time:

1. `create_bp1_aoi.R` - build the study area boundary/grid. Only re-run if the overall extent changes.
2. `create_bp2_bc.R` - prepare BC disturbance data.
3. `create_bp3_main.R` - assemble the main app data package (depends on `bp1`, `bp2`, and on `yg_bp_disturbances.gpkg` / `mapping_extent.gpkg` from `2_post_digitizing`).
4. `create_bp5_proj.R` - build the supplementary mining-claims package (independent of the others).
5. `create_bp6_spp.R` - build the supplementary species package (independent of the others).

`create_bp2_bead.R`, `create_bp3_buf500.R`, `create_bp4_fire.R`, and `create_bp4_fire_nfdb.R` are auxiliary/exploratory scripts - see the notes on each below.

## Script descriptions

### create_bp1_aoi.R

Builds the overall study area of interest. Reads a manually-created FDA boundary and the Canada SBFI 10x10 km grid, clips the grid to the FDA boundary (adding five extra cells needed to fit the Little Rancheria home range boundary), and unions the grid into a single boundary polygon. Writes `fda`, `grid`, and `bnd` layers to `../data/geopackage_creator/bp_aoi.gpkg`. The header comment notes this should only be re-run if the overall extent (`bnd`) changes.

### create_bp2_bc.R

Prepares BC surface disturbance data for the area of interest. Reads BC's Human Disturbance 2025 polygons and the BC CE Integrated Roads 2026 line dataset, clips both to the study boundary, and recodes BC's `DISTURB_GROUP_RANK` into the project's standard `TYPE_INDUSTRY`/`TYPE_DISTURBANCE` categories. Writes `bc_extent`, `bc_poly`, and `bc_line` layers to `../data/jurisdictions/bc_disturbances.gpkg`.

### create_bp2_bead.R

**Currently empty (0 bytes).** Presumably a placeholder for BEAD (NWT) data preparation - that logic currently lives inline in `create_bp3_main.R` instead (see below).

### create_bp3_buf500.R

Builds `footprint_500m` (a 500 m buffer around all linear and areal disturbances) and `human_access_where_no_data` layers. The header comment flags a known issue: subtracting the buffered footprint from human access outside the mapped extent leaves a lot of small sliver polygons. Writes to `../../Beacons data/Public/geopackage_creator/bp_datasets.gpkg` - a different path than `create_bp3_main.R` uses, and the `footprint_500m` step is commented out in `create_bp3_main.R`, so this script looks like an earlier, currently-unused pass at the same problem.

### create_bp3_main.R

The main script in this folder - creates the full data package for the disturbance_explorer app (Yukon + BC version). Pulls together:

- Study boundary layers (`fda`, `grid`, `bnd`) from `bp_aoi.gpkg`.
- Protected areas from CPCAD.
- Fire history: NBAC fires for 1972–2025 plus NFDB fires pre-1972, merged into one `fires` layer.
- Intact Forest Landscapes for 2000 and 2025 (clipped to the study grid).
- BEAD 2020 (NWT) extent, linear, and areal disturbances, intersected with the area not yet mapped by YG/BP.
- Surface disturbances: YG+BP linear/areal data (`yg_bp_disturbances.gpkg`, produced by `2_post_digitizing`) combined with BC linear/areal data (from `create_bp2_bc.R`'s output), with BC disturbances inside the Little Rancheria digitizing extent removed to avoid duplication.
- Human access (StatsCan 2010) for the portion of YT/NT not yet mapped by YG or BP.

Writes `bnd`, `fda`, `grid`, `linear_disturbances`, `areal_disturbances`, `fires`, `ifl_2000`, `ifl_2025`, `protected_areas`, and `human_access_where_no_data` to `../data/bp_datasets.gpkg`, and updates the `bead_extent` layer back in `yg_bp_disturbances.gpkg`. The header comment log shows this script gets small updates over time as new datasets are swapped in (protected areas and fires updated 2026-07-21; paths updated 2026-06-05).

### create_bp4_fire_nfdb.R

An auxiliary fire-processing script. Builds a fire layer from three NFDB shapefiles (pre-1972, 1972–2020, 2021–2024), standardizes the `CAUSE` codes (`H`/`N`/`U`/`H-PB`/`Re` → Human/Natural/Unknown), and separately processes NBAC 1972–2025 fires. Writes `fires_nfdb`, `fires_nbac`, `fires_old`, and `fires` layers to a standalone `bp_fires.gpkg`. Reads `bnd` from, and appears to post-date, an existing `bp_datasets.gpkg` on the shared drive - looks like a diagnostic/comparison script rather than one that feeds directly into `create_bp3_main.R`.

### create_bp4_fire.R

An earlier version of fire processing: merges NBAC 1972–2025 with pre-1972 fires from GeoYukon's `Fire_History` geodatabase (rather than NFDB - the header comment notes "NFDB doesn't add anything"). Writes `fires` to both `bp_datasets.gpkg` and a standalone `fires.gpkg`. `create_bp3_main.R` now does its own equivalent fire merge inline (using NFDB rather than GeoYukon for pre-1972 fires), so this script looks superseded.

### create_bp5_proj.R

Builds a small package of "projected" reference datasets - currently active, expired, and pending mining claims. Writes Yukon Quartz Claims and Placer Claims to `../Data/geopackage_creator/projected.gpkg`, and a combined BC+YT claims dataset (prepared by a collaborator, "Kim", with no CRS/`.prj` file) to `../Data/geopackage_creator/projected_kdtt.gpkg`.

**Note:** line 24 (`st_layers(fo_kdtt)`) runs before `fo_kdtt` is defined on line 28 - as written, the script will error at that point. The `fo_kdtt` package is still written out further down, so this looks like a leftover debug line that should be moved (or deleted).

### create_bp6_spp.R

Builds a species reference package: Yukon caribou herds, key wetlands, Thinhorn sheep, elk, salmon spawning sites (major/minor), and caribou ranges for Little Rancheria (BC and YT), Clear Creek, and Finlayson. All layers reprojected to EPSG:3578 and written to `../Data/geopackage_creator/species.gpkg`.

## Requirements

R packages used across these scripts: `sf`, `terra`, `dplyr` / `tidyverse`, `mapview`.

## Paths and conventions

- Scripts assume the working directory is `3_gen_apps_data` itself, with sibling folders that are inconsistently cased across scripts (`../Data` vs `../data`) and, in a couple of cases, referenced one level higher again (`../../Beacons data/...`).
- Several scripts read directly from the Google shared drive (`G:/Shared drives/...`), which must be mounted/synced locally under that drive letter.
- `create_bp5_proj.R` and `create_bp6_spp.R` both reference a local, machine-specific path (`C:/Users/PIVER37/Documents/gisdata/...`) for the Yukon caribou herds layer - this will need updating on another machine.
- All spatial data is standardized to EPSG:3578 (Yukon Albers equal area).
- This folder produces several separate output geopackages rather than one pipeline: `bp_aoi.gpkg` (study area), `bc_disturbances.gpkg` (BC disturbance data), `bp_datasets.gpkg` (the main combined package used by the app), plus the supplementary `projected.gpkg` / `projected_kdtt.gpkg` (mining claims) and `species.gpkg` (species data).

## Notes

- `create_bp2_bead.R` is empty and `create_bp3_buf500.R`, `create_bp4_fire.R`, and `create_bp4_fire_nfdb.R` look like earlier or exploratory passes whose logic has since been folded into `create_bp3_main.R` - worth confirming whether they're still needed before relying on them.
- Older/superseded versions of scripts in this folder are kept in the `archive` subfolder (not covered here).
