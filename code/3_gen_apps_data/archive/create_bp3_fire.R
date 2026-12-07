# Create merge fire layer (fire polygons + burned areas)
# Pierre Vernier
# 2025-02-24

library(sf)
library(dplyr)

crs <- 3578 # Yukon Albers equal area (GeoYukon)
fire <- 'D:/gisdata/beacons/omfs_updated-datasets.gdb'
gpkg <- '../Data/geopackage_creator/bp_datasets.gpkg'
gpkg1 <- '../Data/geopackage_creator/fires.gpkg'

# Study area boundary
bnd <- st_read(gpkg, 'bnd')

# Fires
fires <- st_read(fire)
fires2 <- st_zm(fires, drop=TRUE)
fires3 <- select(fires2, YEAR, POLY_HA, FIRECAUS) |>
  rename(SIZE_HA=POLY_HA, CAUSE=FIRECAUS)
fires4 <- st_transform(fires3, crs=crs)
fires5 <- fires4[bnd,]
st_write(fires5, gpkg1, 'fires', delete_layer=T)
st_write(fires5, gpkg, 'fires', delete_layer=T)

st_layers(gpkg1)
st_layers(gpkg)
