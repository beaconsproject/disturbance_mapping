# Drop "Retired" features and merge YG and BP features
# Author: Pierre Vernier
# Revised: 2026-11-10
# Last run: 2026-11-10

library(sf)
library(dplyr)

# Attributes to retain
line_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", "WIDTH_M", "WIDTH_CLASS", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")
poly_fields <- c("REF_ID", "DATABASE", "TYPE_INDUSTRY", "TYPE_DISTURBANCE", 
"SCALE_CAPTURED", "DATA_SOURCE", "IMAGE_NAME", "IMAGE_DATE", "IMAGE_RESOLUTION", "IMAGE_SENSOR")

# Folder locations
gpkg_in <- '../MappingProjectsFinal/IPCA_Tu_Cho_NT/Data_package.gpkg'
gpkg_out <- '../Data/projects/ipca_tu_cho_nt.gpkg'

# Create output geopackage with boundary
bnd <- st_read(gpkg_in, 'nts_9x9_grid') |>
  st_cast('MULTIPOLYGON')
st_write(bnd, gpkg_out, 'boundary', delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Save all newly digitized features
line_bp <- st_read(gpkg_in, 'BP_Line') |> 
  st_transform(3578) |>
  select(all_of(line_fields)) #|>
  #filter(DATABASE=='Most Recent')
line_sd <- line_bp |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tucho_",row_number()))
st_write(line_bp, gpkg_out, 'bp_line', delete_layer=T)
st_write(line_sd, gpkg_out, 'sd_line', delete_layer=T)

################################################################################
# AREAL FEATURES
################################################################################

# Save all newly digitized features
poly_bp <- st_read(gpkg_in, 'BP_Poly') |>
  st_transform(3578) |>
  select(all_of(poly_fields)) #|>
  #filter(DATABASE=='Most Recent')
poly_sd <- poly_bp |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tucho_",row_number()))

# Save to geopackage
st_write(poly_bp, gpkg_out, 'bp_poly', delete_layer=T)
st_write(poly_sd, gpkg_out, 'sd_poly', delete_layer=T)

################################################################################
# FINAL CHECK
################################################################################

st_layers(gpkg_out)
table(line_sd$DATABASE)
table(poly_sd$DATABASE)

