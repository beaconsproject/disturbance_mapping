library(raster)
library(terra)
library(sf)
library(fasterize)
library(dplyr)

SHP <- "data/fda9.gpkg"
OUTPUT <- "PU"
CONSTANT_1KM <- raster("data/Constant_1KM_IDX.tif")

Boundary <- read_sf(SHP, 'bnd') %>% 
  st_transform(crs = st_crs(CONSTANT_1KM))

pu_1km <- Boundary %>%
  mutate(BURN = 1) %>%
  st_buffer(1000) %>% # buffer by 1km
  fasterize(CONSTANT_1KM, "BURN")

r_pu <- terra::mask(terra::rast(pu_1km * CONSTANT_1KM), terra::vect(Boundary)) 
