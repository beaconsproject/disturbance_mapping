# Create area of interest - only run if the overall extent (bnd) changes
# Pierre Vernier
# 2026-09-14

library(sf)
library(dplyr)

# Location of Yukon geodatabase
crs <- 3578 # Yukon Albers equal area (GeoYukon)

# Extent of study area boundary - created manually using FDAs and SBFI grid
gpkg <- "../data/geopackage_creator/bp_aoi.gpkg"
sbfi <- "../ProjectPlanning/canada_sbfi_grids.gpkg" # changed path 2026-06-05

# Study area boundary
fda <- st_read(gpkg) %>%
  st_transform(crs) %>%
  rename(FDA=FDA_M) %>%
  mutate(smallBND=NULL) %>%
  st_cast('MULTIPOLYGON')
st_write(fda, gpkg, 'fda', delete_layer=TRUE)

# SBFI 15x15 grid (100km2)
grd <- st_read(sbfi, 'SBFI_10x10k') %>%
  st_transform(crs)
grd_extra <- filter(grd, ID %in% c(70558,70572,70573,70587,70588)) # Added 2025-02-24 to fit LR home range bnd
grd <- grd[fda,]
grd <- bind_rows(grd, grd_extra)
grd <- mutate(grd, Id=rownames(grd), x=NULL, area_m2=NULL, ID=NULL, SBFI=NULL) %>%
  st_cast('MULTIPOLYGON')
st_write(grd, gpkg, 'grid', delete_layer=T)

bnd <- st_union(grd) %>%
  st_sf()
st_write(bnd, gpkg, 'bnd', delete_layer=TRUE)
