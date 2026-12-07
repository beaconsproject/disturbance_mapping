# Create merged fire layer using NBCA 1972-2024 + GeoYukon < 1972
# Make sure attributes include: fid, YEAR, SIZE_HA, CAUSE
# Pierre Vernier
# 2026-03-12
# 2026-06-05: Updated paths

library(sf)
library(terra)
library(dplyr)

crs <- 3578 # Yukon Albers equal area (GeoYukon)
nfdb <- st_read("G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_1972to2024_20250630_large_fires.shp")
nbac <- st_read("G:/Shared drives/Beacons data/Public/fires/nbac/shp/NBAC_merged_1972_to_2025_20260513.shp")
geoyu <- st_read("G:/Shared drives/Beacons data/Public/fires/geoyukon/Fire_History.gdb")
gpkg <- '../Data/geopackage_creator/bp_datasets.gpkg'
gpkg1 <- '../Data/geopackage_creator/fires.gpkg'

# Study area boundary
bnd <- st_read(gpkg, 'bnd')
bnd4269 <- bnd |> st_transform(crs(nbac))
bnd6269 <- bnd |> st_transform(crs(nfdb))

# Fires (previous version)
#fires <- st_read(fire)
#fires2 <- st_zm(fires, drop=TRUE)
#fires3 <- select(fires2, YEAR, POLY_HA, FIRECAUS) |>
#  rename(SIZE_HA=POLY_HA, CAUSE=FIRECAUS)
#fires4 <- st_transform(fires3, crs=crs)
#fires5 <- fires4[bnd,]
#st_write(fires5, gpkg1, 'fires', delete_layer=T)
#st_write(fires5, gpkg, 'fires', delete_layer=T)

# Fires from 1972-2025
nbac1 <- nbac[bnd4269,]
nbac2 <- nbac1 |> st_transform(3578)
nbac3 <- nbac2 |> st_intersection(bnd) |>
  rename(SIZE_HA = POLY_HA, CAUSE = FIRECAUS) |> 
  select(YEAR, SIZE_HA, CAUSE)

# NFDB doesn't add anything
nfdb1 <- nfdb[bnd6269,]
nfdb2 <- nfdb1 |> st_transform(3578)
nfdb3 <- nfdb2 |> st_intersection(bnd) |>
  select(YEAR, SIZE_HA, CAUSE)

# Add fires older than 1972 from GeoYukon (and drop 
geoyu1 <- geoyu |>
    filter(FIRE_YEAR > 1900 & FIRE_YEAR < 1972)
geoyu2 <- geoyu1[bnd,]
geoyu3 <- geoyu2 |> st_intersection(bnd) |>
  rename(YEAR = FIRE_YEAR, SIZE_HA = AREA_HECTARES, geometry=Shape) |>
  mutate(CAUSE = NA) |>
  select(YEAR, SIZE_HA, CAUSE)

# Merge NBAC + GeoYukon < 1972 (not NFDB since no fires < 1972)
all_burns <- rbind(nbac3, geoyu3) |>
  st_cast("MULTIPOLYGON")

st_write(all_burns, gpkg, 'fires', delete_layer=T)
st_write(all_burns, gpkg1, 'fires', delete_layer=T)
st_write(nbac3, gpkg1, 'nbac', delete_layer=T)
st_write(nfdb3, gpkg1, 'nfdb', delete_layer=T)
st_write(geoyu3, gpkg1, 'geoyu', delete_layer=T)

st_layers(gpkg)
st_layers(gpkg1)
