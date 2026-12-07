# disturbance_data

This is the central data store for the disturbance-mapping / BEACONs project pipeline. It holds the outputs of the two code pipelines documented separately (`code/2_post_digitizing/README.md` and `code/3_gen_apps_data/README.md`): per-project digitizing results, jurisdiction-level (YG/BP/BC) merged disturbance layers, the study-area and mapping-extent boundaries, supporting layers (fires, mining claims, species/habitat), and the combined dataset used by the BEACONs web apps.

All datasets are GeoPackages (`.gpkg`) in EPSG:3578 (NAD83 / Yukon Albers, equal-area).

## Folder structure

```
data/
├── README.md                     this file
├── METADATA.md                   layer listings for the top-level geopackages (from meta.R)
├── bp_aoi.gpkg                   study area of interest (FDAs, 10 km grid, boundary)
├── bp_datasets.gpkg              combined dataset for the BEACONs apps (1.2 GB)
├── fires.gpkg                    fire history: NFDB, NBAC, and merged fires (0.9 GB)
├── mapping_extent.gpkg           mapping-extent / mapped-vs-not-mapped layers
├── projected.gpkg                Yukon placer and quartz mining claims
├── species.gpkg                  wildlife / habitat layers (caribou, moose, sheep, elk, wetlands, chinook)
├── view_data.qgz                 QGIS project for viewing the data
├── test_data.qgz                 QGIS project (currently an identical copy of view_data.qgz)
├── jurisdictions/
│   ├── METADATA.md               layer listings for this folder (from meta.R)
│   ├── bc_disturbances.gpkg      BC disturbance data (2.5 GB)
│   ├── bp_disturbances.gpkg      merged BEACONs (BP) disturbance data, all projects, current records only
│   ├── bp_disturbances_with_retired.gpkg   same, but keeping Historic/Retired records
│   ├── yg_disturbances.gpkg      cleaned Yukon Government (YG) disturbance data
│   └── yg_bp_disturbances.gpkg   YG + BP merged disturbance data
└── projects/                     one geopackage per digitizing project
    ├── METADATA.md               layer listings and DATABASE-status tallies (from meta.R)
    ├── clear_creek.gpkg
    ├── fda_10aa_001_yt.gpkg
    ├── fda_10aa_002_yt.gpkg
    ├── fda_10ab.gpkg
    ├── fda_10ad_yt.gpkg
    ├── fda_10bc_yt.gpkg
    ├── finlayson.gpkg
    ├── ipca_tu_ball_yt.gpkg
    ├── ipca_tu_cho_nt.gpkg
    ├── klaza.gpkg
    └── little_rancheria.gpkg
```

## METADATA.md files

Each folder has a `METADATA.md` produced by `meta.R`. It lists every layer in each geopackage (geometry type, feature count, number of fields, CRS) together with the date the file was written. Older listings are kept below newer ones, so the files also serve as a short change log (e.g. `bp_datasets.gpkg` on 2026-09-16 vs 2026-11-10). In `projects/METADATA.md` each project also has a tally of the `DATABASE` status values. Re-run `meta.R` after regenerating any geopackage so the listings stay current; the tables in this README were last checked against the files on 2026-11-12.

## Top level

### bp_aoi.gpkg (3.7 MB)

The overall study area of interest, built by `code/3_gen_apps_data/create_bp1_aoi.R`.

| Layer | Geometry | Features | Columns | Description |
|---|---|---|---|---|
| `fda` | MULTIPOLYGON | 88 | `FDA` | The manually-created FDA (watershed) boundary polygons that define the study region. |
| `grid` | MULTIPOLYGON | 11,353 | `Id` | The Canada SBFI 10×10 km grid, clipped to `fda` (plus a few extra cells added to fit the Little Rancheria home range). |
| `bnd` | POLYGON | 1 | - | The `grid` cells unioned into a single overall study-area boundary. |

### bp_datasets.gpkg (1.2 GB)

The main combined data package for the disturbance_explorer app, built by `code/3_gen_apps_data/create_bp3_main.R`. Counts are from the 2026-11-10 listing in `METADATA.md`.

| Layer | Geometry | Features | Columns | Description |
|---|---|---|---|---|
| `bnd`, `fda`, `grid` | (as in `bp_aoi.gpkg`) | 1 / 88 / 11,353 | | Copied from `bp_aoi.gpkg`. |
| `linear_disturbances` | MULTILINESTRING | 572,008 | `REF_ID`, `TYPE_INDUSTRY`, `TYPE_DISTURBANCE` | YG + BP + BC linear disturbances combined. |
| `areal_disturbances` | MULTIPOLYGON | 93,663 | `REF_ID`, `TYPE_INDUSTRY`, `TYPE_DISTURBANCE` | YG + BP + BC areal disturbances combined. |
| `footprint_500m` | MULTIPOLYGON | 3,622 | - | 500 m buffered disturbance footprint (new since the 2026-09-16 version). |
| `fires` | MULTIPOLYGON | 7,768 | `YEAR`, `SIZE_HA`, `CAUSE` | Same as `fires` in `fires.gpkg`. |
| `ifl_2000`, `ifl_2025` | MULTIPOLYGON | 52 / 48 | `IFL_ID`, `Area2000` / `Area2025` | Intact Forest Landscapes. |
| `protected_areas` | MULTIPOLYGON | 247 | `NAME_E`, `IUCN_CAT` | Protected areas from CPCAD. |
| `human_access_where_no_data` | MULTIPOLYGON | 1 | - | StatsCan 2010 human access, restricted to the area not yet mapped by YG/BP. |

### fires.gpkg (0.9 GB)

Fire history for the study area. All layers share the columns `YEAR`, `SIZE_HA`, `CAUSE`.

| Layer | Geometry | Features | Description |
|---|---|---|---|
| `fires_nfdb` | MULTIPOLYGON | 7,394 | National Fire Database (NFDB) polygons. |
| `fires_nbac` | MULTIPOLYGON | 6,119 | National Burned Area Composite (NBAC) polygons. |
| `fires_old` | MULTIPOLYGON | 6,474 | Older (pre-NBAC) fires taken from NFDB. |
| `fires` | MULTIPOLYGON | 7,768 | Merged fire layer (NBAC plus older NFDB fires); this is the layer copied into `bp_datasets.gpkg`. |

### mapping_extent.gpkg (14.2 MB)

Tracks the overall mapping extent and how much of the study area has been mapped, built by `code/2_post_digitizing/3_update_bp_mapping_extent.R` and `code/2_post_digitizing/6_update_mapping_extent.R`.

| Layer | Geometry | Features | Columns | Description |
|---|---|---|---|---|
| `bp_mapping_extent` | MULTIPOLYGON | 5 | `PROJECT`, `PROJECT_YEAR`, `IMAGERY_YEARS_APPROX` | The combined BP mapping footprint, one feature per project group (Little Rancheria, Finlayson, Clear Creek, Klaza, plus the original SE Yukon FDA/Tu Ball/Tu Cho area). |
| `yg_mapping_extent` | MULTIPOLYGON | 15 | `PROJECT`, `PROJECT_YEAR`, `IMAGERY_YEARS_APPROX`, `Shape_Length`, `Shape_Area` | Copy of `yg_extent` from `jurisdictions/yg_disturbances.gpkg`. |
| `yg_bp_mapping_extent` | MULTIPOLYGON | 20 | `PROJECT`, `PROJECT_YEAR`, `IMAGERY_YEARS_APPROX`, `WHO` | Copy of `yg_bp_extent` from `jurisdictions/yg_bp_disturbances.gpkg`. |
| `mapped_by_YG&BP` | MULTIPOLYGON | 1 | - | The full extent mapped by either YG or BP, unioned. |
| `not_mapped_by_YG&BP` | MULTIPOLYGON | 1 | - | The portion of the planning region (`grid`, unioned) not yet mapped by YG or BP. |
| `bead_extent` | MULTIPOLYGON | 1 | `HERD`, `Herd_OS`, `Shape_Length`, `Shape_Area` | The BEAD (NWT) program's caribou range/study extent. |
| `fda`, `grid`, `bnd` | (as in `bp_aoi.gpkg`) | 88 / 11,353 / 1 | | Copies of the `bp_aoi.gpkg` layers. |

### projected.gpkg (116 MB)

Yukon mining claims, reprojected to Yukon Albers (supplementary mining-claims package described in `code/3_gen_apps_data/README.md`).

| Layer | Geometry | Features | Columns |
|---|---|---|---|
| `placer_claims` | MULTIPOLYGON | 34,514 | `TENURE_STATUS`, `EXPIRY_DATE` |
| `quartz_claims` | MULTIPOLYGON | 170,065 | `TENURE_STATUS`, `EXPIRY_DATE` |

### species.gpkg (3.5 MB)

Wildlife and habitat layers (supplementary species package described in `code/3_gen_apps_data/README.md`). Layer names contain spaces and brackets, so quote them in SQL.

| Layer | Geometry | Features |
|---|---|---|
| `caribou_herds` | MULTIPOLYGON | 26 |
| `Caribou Clear Creek` | POLYGON | 1 |
| `Caribou Finlayson` | POLYGON | 1 |
| `Caribou Little Rancheria (YT)` | POLYGON | 1 |
| `Caribou Little Rancheria (BC)` | GEOMETRY | 0 (empty) |
| `Moose Key Areas` | MULTIPOLYGON | 9 |
| `Thinhorn Sheep` | MULTIPOLYGON | 11 |
| `Elk Takhini Valley` | POLYGON | 1 |
| `Key Wetlands 2011` | MULTIPOLYGON | 84 |
| `Chinook Spawning - Major` | POINT | 32 |
| `Chinook Spawning - Minor` | POINT | 151 |

### view_data.qgz / test_data.qgz

QGIS project files for browsing the geopackages. The two files are currently byte-for-byte identical.

## jurisdictions/

Jurisdiction-level merged disturbance layers, one geopackage per data source plus a combined YG+BP layer. All line/poly layers share the attribute columns listed under "Common attribute columns" below (the BC layers keep only `REF_ID`, `TYPE_INDUSTRY`, `TYPE_DISTURBANCE`).

### bc_disturbances.gpkg (2.5 GB)

Built by `code/3_gen_apps_data/create_bp2_bc.R`.

| Layer | Geometry | Features | Description |
|---|---|---|---|
| `bc_extent` | POLYGON | 1 | The study-area boundary in BC. |
| `bc_poly` | MULTIPOLYGON | 81,126 | BC Human Disturbance 2025 polygons, clipped to the study area and recoded to `REF_ID`/`TYPE_INDUSTRY`/`TYPE_DISTURBANCE`. |
| `bc_line` | MULTILINESTRING | 478,807 | BC CE Integrated Roads 2026, clipped and tagged as Transportation/Access Road. |

### bp_disturbances.gpkg (16 MB)

The BEACONs (BP) disturbance data merged across all digitizing projects, built by `code/2_post_digitizing/4_merge_bp_data.R`. Historic and Retired records are excluded.

| Layer | Geometry | Features | Description |
|---|---|---|---|
| `bp_extent` | MULTIPOLYGON | 5 | Project-group mapping extents (same as `bp_mapping_extent` above). |
| `bp_line` | MULTILINESTRING | 19,476 | All BP-digitized linear disturbances, with new sequential `bp#` `REF_ID`s. |
| `bp_poly` | MULTIPOLYGON | 3,987 | All BP-digitized areal disturbances. |

### bp_disturbances_with_retired.gpkg (16 MB)

Same layers as `bp_disturbances.gpkg`, but keeping all `DATABASE` statuses: `bp_line` has 19,676 features (incl. 84 Historic, 116 Retired) and `bp_poly` 4,212 (incl. 198 Historic, 27 Retired). Useful for checking what was dropped.

### yg_disturbances.gpkg (53 MB)

Cleaned Yukon Government disturbance data, built by `code/2_post_digitizing/1_validate_revise_yg_data.R`.

| Layer | Geometry | Features | Description |
|---|---|---|---|
| `yg_extent` | MULTIPOLYGON | 15 | YG's official Surface Disturbance Mapping Extent. |
| `yg_line` | MULTILINESTRING | 70,930 | YG linear disturbances, with corrected `TYPE_INDUSTRY`/`TYPE_DISTURBANCE` codes. |
| `yg_poly` | MULTIPOLYGON | 10,382 | YG areal disturbances, with corrected `TYPE_INDUSTRY`/`TYPE_DISTURBANCE` codes. |

### yg_bp_disturbances.gpkg (56 MB)

YG and BP disturbance data merged (BP takes precedence where both mapped the same ground), built by `code/2_post_digitizing/5_merge_yg_and_bp_data.R`.

| Layer | Geometry | Features | Description |
|---|---|---|---|
| `yg_bp_extent` | MULTIPOLYGON | 20 | Combined YG + BP mapping extent (BP project extents plus the YG extent). |
| `yg_bp_line` | MULTILINESTRING | 78,601 | Combined YG + BP linear disturbances. |
| `yg_bp_poly` | MULTIPOLYGON | 11,773 | Combined YG + BP areal disturbances. |

The `mapped_by_YG&BP`, `not_mapped_by_YG&BP` and `bead_extent` layers that an earlier (2026-09-15) version of this file carried now live only in `mapping_extent.gpkg`.

## projects/

One geopackage per digitizing project, built by the `2.x_validate_update_*.R` scripts in `code/2_post_digitizing`. Each has a `boundary` layer and `sd_line`/`sd_poly` (all disturbances for the project). Projects where YG also digitized (the FDA and IPCA projects) additionally keep the separate sources as `bp_line`/`bp_poly` (BEACONs-digitized) and `yg_line`/`yg_poly` (YG-digitized); BP-only projects store just the `sd_*` layers.

The project files keep every `DATABASE` status (Most Recent, Retired, Historic), so filter on `DATABASE == "Most Recent"` for current features. Counts below are total features, with Most Recent in brackets where it differs.

| Project | Region | Boundary | BP line | YG line | `sd_line` | BP poly | YG poly | `sd_poly` |
|---|---|---|---|---|---|---|---|---|
| clear_creek | YT | 1 | - | - | 2,521 (2,504) | - | - | 585 (508) |
| fda_10aa_001_yt | YT | 1 | 276 (172) | 1,383 (1,378) | 1,659 (1,550) | 82 (68) | 387 | 469 (455) |
| fda_10aa_002_yt | YT | 1 | 249 (246) | 1,040 (1,038) | 1,289 (1,284) | 143 | 470 (457) | 613 (600) |
| fda_10ab | YT | 1 | 868 | *(pre-merged into `sd`)* | 1,073 | 467 | *(pre-merged into `sd`)* | 530 |
| fda_10ad_yt | YT | 1 | 0 | 506 | 506 | 3 | 168 | 171 |
| fda_10bc_yt | YT | 1 | 32 | 252 | 284 | 19 | 46 | 65 |
| finlayson | YT | 1 | - | - | 1,648 | - | - | 548 |
| ipca_tu_ball_yt | YT | 329 | 5 | 39 | 44 | 2 | 3 (1) | 5 (3) |
| ipca_tu_cho_nt | NT | 303 | 29 | - | 29 | 41 | - | 41 |
| klaza | YT | 1 | - | - | 6,250 (6,183) | - | - | 1,118 (997) |
| little_rancheria | BC/YT | 2 | - | - | 7,735 | - | - | 1,357 |

Notes on individual projects:

- **fda_10ab** has no separate `yg_line`/`yg_poly` layers because its source data package already merges BP and YG digitizing into `sd_line`/`sd_poly`.
- **fda_10ad_yt**'s `bp_line` layer exists but is empty: the project has no BP-digitized linear disturbances, only YG.
- **clear_creek** and **klaza** include Historic records (features visible on older imagery only).
- **finlayson** and **little_rancheria** have an empty `DATABASE` value on every feature, so a `"Most Recent"` filter would drop them all. These blanks carry through to the jurisdiction files (`bp_line`/`yg_bp_line` have 6,747 blank values, `bp_poly`/`yg_bp_poly` 1,025).
- **ipca_tu_ball_yt** and **ipca_tu_cho_nt** have a multi-feature `boundary` layer (a priority-area grid with `nts`/`area_m2` columns) rather than a single polygon.
- **little_rancheria**'s `boundary` has 2 polygons (BC and YT parts), and its `sd_line`/`sd_poly` layers are typed as generic `GEOMETRY` rather than `MULTILINESTRING`/`MULTIPOLYGON`, likely from combining the main digitizing package with the separate "extra bits" package.

Common attribute columns across `bp_*`/`yg_*`/`sd_*` layers:

- `REF_ID`: unique feature identifier (scheme differs by project/source).
- `DATABASE`: digitizing status (Most Recent, Retired, Historic, or blank; see above).
- `TYPE_INDUSTRY` / `TYPE_DISTURBANCE`: the two-level disturbance classification (e.g. Mining / Access Road).
- `WIDTH_M` / `WIDTH_CLASS`: linear feature width (line layers only).
- `SCALE_CAPTURED`, `DATA_SOURCE`, `IMAGE_NAME`, `IMAGE_DATE`, `IMAGE_RESOLUTION`, `IMAGE_SENSOR`: metadata about the source imagery used for digitizing.

## Version control

The folder is a git repository. The four largest geopackages (`bp_datasets.gpkg`, `fires.gpkg`, `projected.gpkg`, `jurisdictions/bc_disturbances.gpkg`) are listed in `.gitignore` and are not tracked; they need to be regenerated from the scripts or copied separately.

## Notes

- The `mapped_by_YG&BP` / `not_mapped_by_YG&BP` layer names contain an ampersand, and the `species.gpkg` layer names contain spaces; both are valid in a GeoPackage but need quoting (e.g. `"mapped_by_YG&BP"`) in SQL or some tools.
- For how each dataset is produced, see `code/2_post_digitizing/README.md` (per-project processing, jurisdiction merges, mapping extent) and `code/3_gen_apps_data/README.md` (area of interest, BC data, the combined app data package, and the supplementary mining-claims and species packages).
