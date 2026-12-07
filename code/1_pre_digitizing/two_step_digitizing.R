library(sf)
library(dplyr)

grid <- st_read('../Data/yt_priority_areas.gpkg', 'nhn_yt_grid') %>%
  filter(!status==1)
line=st_read('../Data/sd_disturbances_2023-07-31.gpkg', 'sd_line') %>%
  st_intersection(grid) %>%
  st_buffer(100) %>%
  st_union()
poly=st_read('../Data/sd_disturbances_2023-07-31.gpkg', 'sd_poly') %>%
  st_intersection(grid) %>%
  st_buffer(100) %>%
  st_union()
linepoly <- st_union(line, poly)
st_write(linepoly, '../Data/yt_priority_areas.gpkg', 'line_poly_buff100', delete_layer=T)
