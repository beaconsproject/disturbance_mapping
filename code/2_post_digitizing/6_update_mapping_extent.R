# Identify areas that have been mapped and not mapped by YG and BP within the study area
# Create "Beacons data/public/geopackage_creator/mapping_extent.gpkg"
# Note that bp_mapping_extent was created with 3_update_bp_mapping_extent.R
# Pierre Vernier
# Revised: 2024-09-14
# Last run: 2026-09-14

library(sf)
library(tidyverse)

gpkg_out <- "../data/mapping_extent.gpkg"
#gpkg_out <- "../data/jurisdictions/yg_bp_disturbances.gpkg"

fda <- st_read("../data/bp_aoi.gpkg", "fda")
grd <- st_read("../data/bp_aoi.gpkg", "grid")
bnd <- st_read("../data/bp_aoi.gpkg", "bnd")
st_write(fda, gpkg_out, "fda", delete_layer=TRUE)
st_write(grd, gpkg_out, "grid", delete_layer=TRUE)
st_write(bnd, gpkg_out, "bnd", delete_layer=TRUE)

yg_extent <- st_read("../data/jurisdictions/yg_disturbances.gpkg", "yg_extent")
yg_bp_extent <- st_read("../data/jurisdictions/yg_bp_disturbances.gpkg", "yg_bp_extent")
st_write(yg_extent, gpkg_out, "yg_mapping_extent", delete_layer=TRUE)
st_write(yg_bp_extent, gpkg_out, "yg_bp_mapping_extent", delete_layer=TRUE)

# The spatial extent of the planning region i.e., for use with the apps
grd <- st_read("G:/Shared drives/Beacons data/Public/geopackage_creator/bp_datasets.gpkg", "grid")
reg <- st_union(grd) |>
  st_sf()

# The spatial extent mapped by YG and BP
ygbp_extent <- st_read(gpkg_out, "yg_bp_extent") |>
  st_union() |>
  st_sf()

# The spatial extent not mapped by YG and BP
not_ygbp_extent <- st_difference(reg, ygbp_extent)

# Save
st_write(ygbp_extent, gpkg_out, "mapped_by_YG&BP", delete_layer=TRUE)
st_write(not_ygbp_extent, gpkg_out, "not_mapped_by_YG&BP", delete_layer=TRUE)

# BEAD extent
bead_extent <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/yg_bp_disturbances.gpkg", "bead_extent")
st_write(bead_extent, gpkg_out, "bead_extent", delete_layer=TRUE)

st_layers(gpkg_out)
