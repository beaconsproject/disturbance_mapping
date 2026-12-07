Validating and Merging BP and YG datasets
Pierre Vernier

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
