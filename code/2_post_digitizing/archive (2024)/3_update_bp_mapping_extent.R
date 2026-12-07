# Update BP mapping extent
# PV 2023-12-11

library(sf)
library(tidyverse)
library(terra)

fin <- 'H:/Shared drives/Disturbance Mapping (digitizing)/MappingBlitz/yt_priority_areas.gpkg'
out <- 'data/projects/bp_disturbances.gpkg'
st_layers(fin)

# Grid that covers original SE Yukon study area (minus NT bit and YT Tu Ball bit)
pa <- st_read(fin, 'nhn_yt_grid') %>%
  st_transform(3578)
st_write(pa, out, 'nhn_yt_grid', delete_layer=T)

# Keep only FDA10AA_001
a <- st_read(fin, 'nhn_yt') %>%
  filter(DATASETNAM=='10AA001')

# Keep only '2018-2021'
b <- st_read(fin, 'sd_mapping_extent') %>%
  filter(IMAGERY_YEARS_APPROX=='2018-2021')

# Isolate YG recent mapping FDA10AA_001 which we haven't reviewed
c <- st_intersection(a, b) %>%
  st_transform(3578)

bp_extent <- filter(pa, status==1) %>%
  st_union() %>%
  st_sf()

# BP extent minus recent YG mapping in FDA10AA_001
bp_tmp <- st_difference(bp_extent, c)
st_write(bp_tmp, out, 'bp_extent', delete_layer=T)
st_layers(out)

