# Drop "Retired" features and merge YG and BP features
# Author: Pierre Vernier
# Revised: 2026-09-14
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
gpkg_in <- "G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/little_rancheria/little_rancheria.gpkg"
gpkg_in_extra <- "G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/little_rancheria/Extra/little_rancheria_disturbances_extra_bits.gpkg"
gpkg_out <- "../Data/projects/little_rancheria.gpkg"

# Create output geopackage with boundary
bnd <- st_read(gpkg_in, "grid") |>
  st_union() |>
  st_sf() |>
  st_cast("POLYGON")
st_geometry(bnd) <- "geom"
st_write(bnd, gpkg_out, "boundary", delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Save all newly digitized features
line_bp <- st_read(gpkg_in, "sd_line") |>
  st_transform(3578) |>
  mutate(REF_ID="", DATABASE="", WIDTH_M=NA, WIDTH_CLASS="", SCALE_CAPTURED=NA, DATA_SOURCE="",
         IMAGE_NAME="", IMAGE_DATE=NA, IMAGE_RESOLUTION=NA, IMAGE_SENSOR="")
line_bp_extra <- st_read(gpkg_in_extra, "linear_disturbances_to_add") |>
  st_transform(3578) |>
  mutate(REF_ID="", DATABASE="", WIDTH_M=NA, WIDTH_CLASS="", SCALE_CAPTURED=NA, DATA_SOURCE="",
         IMAGE_NAME="", IMAGE_DATE=NA, IMAGE_RESOLUTION=NA, IMAGE_SENSOR="")
line_bp <- rbind(line_bp, line_bp_extra) |>
  st_intersection(bnd)
line_bp <- line_bp[,line_fields]
report_dup_groups(line_bp, "bp_line")
line_bp <- dedupe_by_image_date(line_bp) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("lrh_",row_number()))
st_write(line_bp, gpkg_out, "sd_line", delete_layer=T)

################################################################################
# AREAL FEATURES
################################################################################

# Save all newly digitized features
poly_bp <- st_read(gpkg_in, "sd_poly") |> 
  st_transform(3578) |>
  mutate(REF_ID="", DATABASE="", SCALE_CAPTURED=NA, DATA_SOURCE="",
         IMAGE_NAME="", IMAGE_DATE=NA, IMAGE_RESOLUTION=NA, IMAGE_SENSOR="")
poly_bp_extra <- st_read(gpkg_in_extra, "areal_disturbances_to_add") |>
  st_transform(3578) |>
  mutate(REF_ID="", DATABASE="", SCALE_CAPTURED=NA, DATA_SOURCE="",
         IMAGE_NAME="", IMAGE_DATE=NA, IMAGE_RESOLUTION=NA, IMAGE_SENSOR="")
poly_bp <- rbind(poly_bp, poly_bp_extra) |>
  st_intersection(bnd)
poly_bp <- poly_bp[,poly_fields]
report_dup_groups(poly_bp, "bp_poly")
poly_bp <- dedupe_by_image_date(poly_bp) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("lrh_",row_number()))
st_write(poly_bp, gpkg_out, "sd_poly", delete_layer=T)

################################################################################
# FINAL CHECK
################################################################################

st_layers(gpkg_out)
table(line_bp$DATABASE)
table(poly_bp$DATABASE)
