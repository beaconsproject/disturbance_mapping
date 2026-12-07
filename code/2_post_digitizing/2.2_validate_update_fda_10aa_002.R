# Drop "Retired" features and merge YG and BP features
# Author: Pierre Vernier
# Revised: 2026-11-10
# Last run: 2026-11-10

library(sf)
library(terra)
library(dplyr)
source('R/fix_features.R')

# Attributes to retain
line_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", "WIDTH_M", "WIDTH_CLASS", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")
poly_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")

# Data packages: template and digitizers
gpkg_in <- '../MappingProjectsFinal/FDA_10AA_002_YT/Data_package.gpkg'
gpkg_out <- '../Data/projects/fda_10aa_002_yt.gpkg'

# Create output geopackage with boundary
bnd <- st_read(gpkg_in, 'fda') |>
  select(FDA) |>
  st_transform(3578)
st_write(bnd, gpkg_out, 'boundary', delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Save all newly digitized features
line_bp <- st_read(gpkg_in, 'BP_Line') |> 
  st_transform(3578) |>
  select(all_of(line_fields)) #|>
  #filter(DATABASE=='Most Recent')
line_bp <- fix_linear_features(line_bp)
line_yg <- st_read(gpkg_in, 'YG_Line') |> 
  st_transform(3578) |>
  select(all_of(line_fields)) #|>
  #filter(DATABASE=='Most Recent')
line_yg <- fix_linear_features(line_yg)
line_sd <- rbind(line_bp, line_yg) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10aa2_",row_number()))
st_write(line_bp, gpkg_out, 'bp_line', delete_layer=T)
st_write(line_yg, gpkg_out, 'yg_line', delete_layer=T)
st_write(line_sd, gpkg_out, 'sd_line', delete_layer=T)

################################################################################
# AREAL FEATURES
################################################################################

# Save all newly digitized features
poly_bp <- st_read(gpkg_in, 'BP_Poly') |>
  st_transform(3578) |>
  select(all_of(poly_fields)) #|>
  #filter(DATABASE=='Most Recent')
poly_bp <- fix_areal_features(poly_bp)
poly_yg <- st_read(gpkg_in, 'YG_Poly') |>
  st_transform(3578) |>
  select(all_of(poly_fields)) #|>
  #filter(DATABASE=='Most Recent')
poly_yg <- fix_areal_features(poly_yg)
poly_sd <- rbind(poly_bp, poly_yg) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10aa2_",row_number()))
st_write(poly_bp, gpkg_out, 'bp_poly', delete_layer=T)
st_write(poly_yg, gpkg_out, 'yg_poly', delete_layer=T)
st_write(poly_sd, gpkg_out, 'sd_poly', delete_layer=T)

################################################################################
# FINAL CHECK
################################################################################

st_layers(gpkg_out)
table(line_sd$DATABASE)
table(poly_sd$DATABASE)
