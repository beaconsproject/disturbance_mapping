# Drop "Retired" features and merge YG and BP features
# Author: Pierre Vernier
# Revised: 2026-11-10
# Last run: 2026-11-10

library(sf)
library(dplyr)
source("R/fix_duplicates.R")

# Attributes to retain
line_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", "WIDTH_M", "WIDTH_CLASS", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")
poly_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")

# Folder locations
gpkg_in <- "G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/clear_creek/clear_creek.gpkg"
gpkg_out <- "../Data/projects/clear_creek.gpkg"

# Create output geopackage with boundary
bnd <- st_read(gpkg_in, 'boundary')
st_write(bnd, gpkg_out, 'boundary', delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Save all newly digitized features
line_bp <- st_read(gpkg_in, 'sd_line') |> 
  select(c(2:13)) #|>
  #filter(DATABASE=='Most Recent')
names(line_bp) <- c(line_fields,"geom")
report_dup_groups(line_bp, "bp_line")
line_bp <- dedupe_by_image_date(line_bp) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("cch_",row_number()))
st_write(line_bp, gpkg_out, 'sd_line', delete_layer=T)


################################################################################
# AREAL FEATURES
################################################################################

# Save all newly digitized features
poly_bp <- st_read(gpkg_in, 'sd_poly') |> 
  select(c(2:11)) #|>
  #filter(DATABASE=='Most Recent')
names(poly_bp) <- c(poly_fields,"geom")
report_dup_groups(poly_bp, "bp_poly")
poly_bp <- dedupe_by_image_date(poly_bp) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("cch_",row_number()))
st_write(poly_bp, gpkg_out, 'sd_poly', delete_layer=T)

################################################################################
# FINAL CHECK
################################################################################

st_layers(gpkg_out)
table(line_bp$DATABASE)
table(poly_bp$DATABASE)
