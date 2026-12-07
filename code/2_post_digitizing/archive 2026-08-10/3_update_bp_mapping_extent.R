# Update BP mapping extent
# Author: Pierre Vernier
# Revised: 2024-08-09
# Last run: 2024-08-22

library(sf)
library(tidyverse)

fin <- 'H:/Shared drives/Disturbance Mapping (digitizing)/MappingProjectsFinal/yt_priority_areas.gpkg'
out <- '../Data/projects/bp_disturbances.gpkg'
st_layers(fin)

# Grid that covers original SE Yukon study area (minus NT bit and YT Tu Ball bit)
fdas <- st_read(fin, 'nhn_yt_grid') |> 
  st_transform(3578) |>
  st_union() |>
  st_sf()
  
ball <- st_read(fin, 'Tu Ball priority grids') |>
  st_union() |>
  st_sf()
  
cho <-  st_read(fin, 'tu_cho_grid') |>
  st_union() |>
  st_sf()

choball <- st_union(ball, cho)
region <- st_union(fdas, choball)
region2 <- nngeo::st_remove_holes(region)
st_write(region2, fin, 'bp_mapping_extent', delete_layer=TRUE)
st_write(region2, out, 'bp_mapping_extent', delete_layer=TRUE)
