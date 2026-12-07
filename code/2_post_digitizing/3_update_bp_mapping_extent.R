# Update BP mapping extent
# Author: Pierre Vernier
# Revised: 2026-09-14
# Last run: 2026-09-14

library(sf)
library(nngeo)
library(tidyverse)

fin <- "G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/yt_priority_areas.gpkg"
out <- "../Data/mapping_extent.gpkg"
out2 <- "../Data/jurisdictions/bp_disturbances.gpkg"
st_layers(fin)

# Grid that covers original SE Yukon study area (minus NT bit and YT Tu Ball bit)
fdas <- st_read(fin, "nhn_yt_grid") |> 
  st_transform(3578) |>
  st_union() |>
  st_sf()
  
ball <- st_read(fin, "Tu Ball priority grids") |>
  st_union() |>
  st_sf()
  
cho <-  st_read(fin, "tu_cho_grid") |>
  st_union() |>
  st_sf()

choball <- st_union(ball, cho)
region <- st_union(fdas, choball)
region2 <- nngeo::st_remove_holes(region) |>
  mutate(PROJECT="Southeast Yukon", PROJECT_YEAR="2023-2024", IMAGERY_YEARS_APPROX="2018-2021") |>
  st_set_geometry("geom")

################################################################################
# ADD LRH boundary (Sage's project area)
grd <- st_read("../Data/projects/bp_aoi.gpkg", "grid")
#lrh <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsTemporal/Little_Rancheria_BC_final/data_package.gpkg", "caribou_hr")
lrh <- st_read("../Data/projects/little_rancheria.gpkg", "boundary")
lrh <- grd[lrh,] |>
  st_union() |>
  st_sf() |>
  mutate(PROJECT="Little Rancheria", PROJECT_YEAR="2023-2024", IMAGERY_YEARS_APPROX="2018-2021") |>
  st_set_geometry("geom")
merge1 <- rbind(region2, lrh)
################################################################################

################################################################################
# ADD Finlayson boundary (Maegan's project area)
fh <- st_read("../Data/projects/finlayson.gpkg", "boundary") |>
  mutate(PROJECT="Finlayson", PROJECT_YEAR="2023-2024", IMAGERY_YEARS_APPROX="2018-2021") |>
  select(PROJECT, PROJECT_YEAR, IMAGERY_YEARS_APPROX)
merge2 <- rbind(merge1, fh)
################################################################################

################################################################################
# ADD Clear Creek boundary (Maegan's project area)
kh <- st_read("../Data/projects/clear_creek.gpkg", "boundary") |>
  mutate(PROJECT="Clear Creek", PROJECT_YEAR="2023-2024", IMAGERY_YEARS_APPROX="2018-2021") |>
  select(PROJECT, PROJECT_YEAR, IMAGERY_YEARS_APPROX)
merge3 <- rbind(merge2, kh)
################################################################################

################################################################################
# ADD Klaza boundary (Maegan's project area)
cch <- st_read("../Data/projects/klaza.gpkg", "boundary") |>
  mutate(PROJECT="Klaza", PROJECT_YEAR="2023-2024", IMAGERY_YEARS_APPROX="2018-2021") |>
  select(PROJECT, PROJECT_YEAR, IMAGERY_YEARS_APPROX)
merge4 <- rbind(merge3, cch) |>
  st_cast("MULTIPOLYGON")
################################################################################

################################################################################
# ADD HA2010 boundary

################################################################################

# Write results
st_write(merge4, fin, "bp_mapping_extent", delete_layer=TRUE)
st_write(merge4, out, "bp_mapping_extent", delete_layer=TRUE)
st_write(merge4, out2, "bp_mapping_extent", delete_layer=TRUE)
