# Drop "Retired" features and merge YG and BP features
# Author: Pierre Vernier
# Revised: 2026-11-10
# Last run: 2026-11-10

library(sf)
library(terra)
library(dplyr)
source('fix_features.R')

# Attributes to retain
line_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", "WIDTH_M", "WIDTH_CLASS", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")
poly_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")

# Folder locations
gpkg_in <- '../MappingProjectsFinal/FDA_10AB/Data_package.gpkg'
gpkg_out <- '../Data/projects/fda_10ab.gpkg'

# Create output geopackage with boundary
bnd <- st_read(gpkg_in, 'fda')
st_write(bnd, gpkg_out, 'boundary', delete_layer=T)

# Linear features
line_bp <- st_read(gpkg_in, 'bp_line') |> 
  select(all_of(line_fields)) |>
  st_cast('MULTILINESTRING') #|>
  #filter(DATABASE=='Most Recent')
line_bp <- fix_linear_features(line_bp)
line_sd <- st_read(gpkg_in, 'sd_line') |> 
  select(all_of(line_fields)) #|>
  #filter(DATABASE=='Most Recent')
line_sd <- fix_linear_features(line_sd)

################################################################################
# Added 2025-07-17: Linear features that are not visible
REF_IDs <- c("92", "93", "123", "127", "128", "129", "130", "131", "250", "251", "288", "332",
  "333", "335", "336", "340", "357", "362", "373", "379", "380", "411", "560", "838")
line_bp <- filter(line_bp, !REF_ID %in% REF_IDs)
line_sd <- filter(line_sd, !REF_ID %in% REF_IDs)
################################################################################

line_sd <- line_sd |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10ab_",row_number()))
st_write(line_bp, gpkg_out, 'bp_line', delete_layer=T)
st_write(line_sd, gpkg_out, 'sd_line', delete_layer=T)

# Areal features
poly_bp <- st_read(gpkg_in, 'bp_poly') |>
  select(all_of(poly_fields)) |>
  st_cast('MULTIPOLYGON') #|>
  #filter(DATABASE=='Most Recent')

filter(poly_bp, TYPE_DISTURBANCE=='Unknown')
poly_bp <- fix_areal_features(poly_bp)
filter(poly_bp, TYPE_DISTURBANCE=='Unknown')

poly_sd <- st_read(gpkg_in, 'sd_poly') |>
  select(all_of(poly_fields)) #|>
  #filter(DATABASE=='Most Recent')
poly_sd <- fix_areal_features(poly_sd) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10ab_",row_number()))
st_write(poly_bp, gpkg_out, 'bp_poly', delete_layer=T)
st_write(poly_sd, gpkg_out, 'sd_poly', delete_layer=T)

################################################################################
# FINAL CHECK
################################################################################

st_layers(gpkg_out)
table(line_sd$DATABASE)
table(poly_sd$DATABASE)
