Validating and Merging BP and YG datasets
Pierre Vernier
2026-08-10

# TO DO

- Make sure all 3_* scripts use the "yg_disturbances_fixed.gpkg" file (so far, on10aa_001 does)

# cas_v2.csv
  - updated list of TYPE_INDUSTRY and TYPE_DISTURBANCE to include:
    - Transportation / Unknown (Areal)
    - Transportation / Railway (Linear) and Transportation / Unkown (Linear)

################################################################################
## Prepare YG data
################################################################################

### 1a_validate_explore_yg_data.R (2023-12-18)
  - Validate YG disturbance data. There are two types of errors:
  -  1. DISTURBANCE_TYPE does not exist (6 occurrences; older types)
  -  2. Combinations of DISTURBANCE_TYPE and INDUSTRY_TYPE aren't allowed
  - We will fix the first and leave the second alone for now (see email with Tyler).

### 1b_validate_explore_yg_data.R (2023-12-18)

################################################################################
## Prepare BP data
################################################################################

### 2_validate_update_fda_10aa_001.R (2023-12-14)

### 2_validate_update_fda_10aa_002.R (2023-12-16)

### 2_validate_update_fda_10ab_v4.R (2023-12-11)

### 2_validate_update_fda_10ad_v2.R (2023-12-16)

### 2_validate_update_fda_10bc_v2.R (2023-12-16)

### 3_update_bp_mapping_extent.R

### 4_merge_bp_data.R
  - DO NOT RUN THIS SCRIPT ANYMORE UNTIL LRH &FH PROJECT AREAS ARE CODED!

### 5a_validate_explore_bp_data.R

### 5b_validate_revise_bp_data.R

################################################################################
## Merge YG and BP data
################################################################################

### 6_merge_yg_and_bp_data.R
  - merge YB and BP linear and areal distubances


################################################################################
# PILOT PROJECT: FDA 10AB
################################################################################

### fda_10ab_v1.R (2022-10-06)
  - Merge Beacons and YG disturbance maps and save to Github and Google drive

### fda_10ab_v2.R (2022-11-29)
  - Merge BEACONs and YG disturbance datasets
  - To do: add code to run and save attribute validate to text file if validate=1

### fda_10ab_v3a.R (2023-03-09)
  - Read linear and areal digitizing files from Maegan, Hugues, and Marc
  - Rename, drop, or create attributes to match new YG database structure
  - Convert linear and areal disturbance shapefiles to GPKG and save as BP_Line and BP_Poly
  - Read linear and areal "edited" disturbance files from YG (edited by Maegan, Hugues, and Marc)
  - Rename, drop, or create attributes to match new YG database structure
  - Merge BEACONs and YG disturbance datasets for FDA 10AB and save as SD_Line and SD_Poly

### fda_10ab_v3b.R (2023-03-09)
  - # Merge BEACONs and YG disturbance datasets for all of the Yukon

### fda_10ab_v4.R (2023-06-14)
  - Revise v3 to deal with latest YG disturbance data which mapped northern half of FDA
  - Start by dropping all BP features in that zone
  - Then merge remaining BP features with YG data

################################################################################
# SECOND PROJECT: FDA 10AA, 10AD, 10BC (Klaza, Clear Creek)
################################################################################

### fda_10ad.R
  - Preparing newly digitized layers for merging
  - Superceded by code in merge_all_v2.R

### fda_10bc.R
  - Preparing newly digitized layers for merging
  - Superceded by code in merge_all_v2.R

### merge_all_v1.R
  - Delete sample feature, add unique IDs (REF_ID), and merge with YG data
  - Creates SD_Poly and SD_Line for each FDA

### merge_all_v2.R
  - Delete sample feature, add unique IDs (REF_ID), and merge with YG data
  - Creates SD_Poly and SD_Line for each FDA
  - Revise v3 to deal with latest YG disturbance data which mapped northern half of FDA
