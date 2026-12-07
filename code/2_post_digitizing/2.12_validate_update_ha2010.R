# Update and validate TW GFWC footprint gaps (Human Access 2010)
#  1. Use footprint_500m_forReview_2026-09-08 to erase existing linear and areal disturbance features from master dataset
#  2. Clip the xx_disturbances_500m_intersection layers using the footprint_500m_forReview_2026-09-08 boundary
#  3. Check for and remove exact overlaps
#  4. Insert (merge) the clipped features into the master dataset to replace those that were erase
# Author: Pierre Vernier
# Revised: 2026-10-05
# Last run: 2026-10-05

library(sf)
library(dplyr)
source("R/fix_duplicates.R")

# Attributes to retain
line_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", "WIDTH_M", "WIDTH_CLASS", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")
poly_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")

# Folder locations
gpkg_in <- "G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/YT_GFWC_footprint_gaps/"
gpkg_out <- "../Data/projects/ha2010.gpkg"

# Create output geopackage with boundary
bnd <- st_read(paste0(gpkg_in,"footprint_500m_forReview_2026-09-08.shp"))
st_write(bnd, gpkg_out, "boundary", delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Save all newly digitized features
line_bp0 <- st_read(paste0(gpkg_in, "linear_disturbances_500m_intersection.shp")) |> 
  st_intersection(bnd) |>
  st_cast("MULTILINESTRING")
line_bp <- line_bp0 |> 
  mutate(REF_ID=row_number(), DATABASE="", TYPE_INDUSTRY=TYPE_INDUS, TYPE_DISTURBANCE=TYPE_DISTU,
         WIDTH_M=NA, WIDTH_CLASS="", SCALE_CAPTURED=NA, DATA_SOURCE="", IMAGE_NAME="",
         IMAGE_DATE="", IMAGE_RESOLUTION=NA, IMAGE_SENSOR="") |>
  select(REF_ID, DATABASE, TYPE_INDUSTRY, TYPE_DISTURBANCE, WIDTH_M, WIDTH_CLASS, 
         SCALE_CAPTURED, DATA_SOURCE, IMAGE_NAME, IMAGE_DATE, IMAGE_RESOLUTION, IMAGE_SENSOR)
st_geometry(line_bp) <- "geom"
#report_dup_groups(line_bp, "bp_line")
#line_bp <- dedupe_by_image_date(line_bp)
st_write(line_bp, gpkg_out, "sd_line", delete_layer=T)

################################################################################
# AREAL FEATURES
################################################################################

# Save all newly digitized features
poly_bp0 <- st_read(paste0(gpkg_in, "areal_disturbances_500m_intersection.shp")) |> 
  st_intersection(bnd) |>
  st_cast("MULTIPOLYGON")
poly_bp <- poly_bp0 |> 
  mutate(REF_ID=row_number(), DATABASE="", TYPE_INDUSTRY=TYPE_INDUS, TYPE_DISTURBANCE=TYPE_DISTU,
         SCALE_CAPTURED=NA, DATA_SOURCE="", IMAGE_NAME="",
         IMAGE_DATE="", IMAGE_RESOLUTION=NA, IMAGE_SENSOR="") |>
  select(REF_ID, DATABASE, TYPE_INDUSTRY, TYPE_DISTURBANCE, 
         SCALE_CAPTURED, DATA_SOURCE, IMAGE_NAME, IMAGE_DATE, IMAGE_RESOLUTION, IMAGE_SENSOR)
st_geometry(poly_bp) <- "geom"
#report_dup_groups(poly_bp, "bp_poly")
#poly_bp <- dedupe_by_image_date(poly_bp)
st_write(poly_bp, gpkg_out, "sd_poly", delete_layer=T)
