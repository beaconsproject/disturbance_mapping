# Script to create footprint_500m and human_access_where_no_data layers
# Issue: When we remove buffered disturbances from human access outside
#        of mapping extent, we are left with lots of slivers

library(sf)
library(tidyverse)
library(terra)
library(mapview)

crs <- 3578 # Yukon Albers equal area (GeoYukon)
ca <- "G:/Shared drives/gisdata/canada/ca_datasets.gdb"
#gpkg <- "../../Beacons data/Public/geopackage_creator/bp_datasets.gpkg"
gpkg <- "../data/bp_datasets.gpkg"
#bnd <- st_read("../Data/projects/bp_aoi.gpkg", "bnd")
bnd <- st_read("../data/bp_aoi.gpkg", "bnd")

# Buffer linear and areal disturbances
linear <- st_read(gpkg, "linear_disturbances") |>
  st_buffer(500) |>
  st_union() |>
  st_sf()
areal <- st_read(gpkg, "areal_disturbances") |>
  st_buffer(500) |>
  st_union() |>
  st_sf()
foot <- st_union(linear, areal) |>
  st_intersection(bnd)

# Human access 2010
ytnt <- st_read(ca, "Canada_statscan") |>
  st_transform(crs) |>
  filter(PREABBR %in% c("Y.T.", "N.W.T.")) |>
  st_union() |>
  st_sf()
#not_mapped <- st_read("../Data/projects/yg_bp_disturbances.gpkg", "not_mapped_by_YG&BP") |>
not_mapped <- st_read("../data/jurisdictions/yg_bp_disturbances.gpkg", "not_mapped_by_YG&BP") |>
  st_intersection(ytnt)
ha <- st_read(ca, "Canada_access_2010") |>
  st_transform(crs)
ha <- st_intersection(ha, not_mapped) |>
  st_union() |>
  st_sf()

# Remove buffered linear and areal features from human access
ha_revised <- st_difference(ha, foot)

# Combine
foot_ha <- st_union(foot, ha)

# Save
st_write(foot_ha, gpkg, "footprint_500m", delete_layer=TRUE)
st_write(ha, gpkg, "human_access_where_no_data", delete_layer=TRUE)
