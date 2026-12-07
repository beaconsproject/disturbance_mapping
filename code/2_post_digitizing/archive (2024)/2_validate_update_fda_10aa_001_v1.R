# FDA 10AA_001
# Drop "Retired" YG features, drop BP sample feature, add unique IDs (REF_ID), merge with YG data
# Pierre Vernier
# 2024-02-05

library(sf)
library(terra)
library(dplyr)


# Data packages: template and digitizers
dp <- 'H:/Shared drives/Disturbance Mapping (digitizing)/MappingBlitz/FDA_10AA_001/Data_package.gpkg' # input data package
kl <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Projects/FDA_10AA_001_KL/Data_package.gpkg' # Kim's modified data package
hb1 <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Projects/FDA_10AA_001_HB/Data_package.gpkg' # Hugues's modified data package
hb2 <- 'H:/Shared drives/Disturbance Mapping (digitizing)/MappingBlitz/FDA_10AA_001_HB/Data_package.gpkg' # Hugue's other modified data package
out <- 'data/projects/fda_10aa_001.gpkg' # output data package

# Create output geopackage with boundary
bnd <- st_read(dp, 'Boundary') %>% st_transform(3578)
st_write(bnd, out, 'fda', delete_layer=T)

# Add fine grid
grd <- st_read('H:/Shared drives/Disturbance Mapping (digitizing)/MappingBlitz/yt_priority_areas.gpkg', 'nts_yt_9x9') %>% st_transform(3578)
grd <- grd[bnd,]
st_write(grd, out, 'nts_yt_9x9', delete_layer=T)

# YG mapping extent
yga <- st_read('data/projects/yg_disturbances_fixed.gpkg', 'yg_extent') %>%
  st_intersection(bnd) %>%
  #st_as_sf() %>%
  st_cast('MULTIPOLYGON')
st_write(yga, out, 'yg_extent', delete_layer=T)

# BP mapping extent
#bpe <- st_read('2_post_digitizing/data/bp_disturbances_fixed.gpkg', 'bp_extent') %>%
#  st_intersection(bnd)
  
bpg <- st_read('data/projects/bp_disturbances_fixed.gpkg', 'nhn_yt_grid') %>%
  filter(DATASETNAM=='10AA001')
st_write(bpg, out, 'nhn_yt_grid', delete_layer=T)

################################################################################
# LINEAR FEATURES
################################################################################

# Create list of retired features
kl_lines_retired <- st_read(kl, 'YG_Line') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb1_lines_retired <- st_read(hb1, 'YG_Line') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb2_lines_retired <- st_read(hb2, 'YG_Line') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
lines_retired <- c(kl_lines_retired, hb1_lines_retired, hb2_lines_retired)
# 2023-12-14: manually retired overlapping lines from YG_Line_2023
lines_retired_2023 <- st_read(dp, 'YG_Line_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
lines_retired <- c(lines_retired, lines_retired_2023)

# YG surface disturbances - Drop "Retired"
ygl <- st_read('data/projects/yg_disturbances_fixed.gpkg', 'yg_line')
ygl <- ygl[bnd,]
st_write(ygl, out, 'yg_line', delete_layer=T)
ygl <- filter(ygl, !REF_ID %in% lines_retired)
st_write(ygl, out, 'yg_line_kept', delete_layer=T)

# YG surface disturbances - Keep only "Retired"
ygl <- st_read('data/projects/yg_disturbances_fixed.gpkg', 'yg_line')
ygl <- ygl[bnd,]
ygl <- filter(ygl, REF_ID %in% lines_retired)
st_write(ygl, out, 'yg_line_retired', delete_layer=T)

# Merge all newly digitized features
kl_lines_new <- st_read(kl, 'BP_Line') %>% st_transform(3578)
hb1_lines_new <- st_read(hb1, 'BP_Line') %>% st_transform(3578)
hb2_lines_new <- st_read(hb2, 'BP_Line') %>% st_transform(3578) %>%
  mutate(Shape_Length=NULL)
lines_new <- rbind(kl_lines_new, hb1_lines_new, hb2_lines_new)

# Save to geopackage
st_write(lines_new, out, 'bp_line', delete_layer=T)

# Merge YG and BP lines
yg_line <- st_read(out, 'yg_line') %>%
  mutate(Shape_Length=NULL)
st_geometry(yg_line) <- "geometry"
bp_line <- st_read(out, 'bp_line')
st_geometry(bp_line) <- "geometry"
bp_line <- select(bp_line, names(yg_line))
sd_line <- rbind(yg_line, bp_line)
st_write(sd_line, out, 'sd_line', delete_layer=T)

################################################################################
# AREAL FEATURES
################################################################################

# Create list of retired features
kl_polys_retired <- st_read(kl, 'YG_Poly') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb1_polys_retired <- st_read(hb1, 'YG_Poly') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb2_polys_retired <- st_read(hb2, 'YG_Poly') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
polys_retired <- c(kl_polys_retired, hb1_polys_retired, hb2_polys_retired)
# 2023-12-14: manually retired overlapping lines from YG_Line_2023
polys_retired_2023 <- st_read(dp, 'YG_Poly_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
polys_retired <- c(polys_retired, polys_retired_2023)

# YG surface disturbances - Drop "Retired"
yga <- vect('data/projects/yg_disturbances_fixed.gpkg', 'yg_poly') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON')
yga <- yga[bnd,]
st_write(yga, out, 'yg_poly', delete_layer=T)
yga <- filter(yga, !REF_ID %in% polys_retired)
st_write(yga, out, 'yg_poly_kept', delete_layer=T)

# YG surface disturbances - Keep only "Retired"
yga <- vect('data/projects/yg_disturbances_fixed.gpkg', 'yg_poly') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON')
yga <- yga[bnd,]
yga <- filter(yga, REF_ID %in% polys_retired)
st_write(yga, out, 'yg_poly_retired', delete_layer=T)

# Merge all newly digitized features
kl_polys_new <- st_read(kl, 'BP_Poly') %>% st_transform(3578)
hb1_polys_new <- st_read(hb1, 'BP_Poly') %>% st_transform(3578) #%>% select(names(me_polys_new))
hb2_polys_new <- st_read(hb2, 'BP_Poly') %>% st_transform(3578) %>% #%>% select(names(me_polys_new))
  mutate(Shape_Length=NULL, Shape_Area=NULL)
polys_new <- rbind(kl_polys_new, hb1_polys_new, hb2_polys_new)

# Save to geopackage
st_write(polys_new, out, 'bp_poly', delete_layer=T)

# Merge YG and BP polygons
yg_poly <- st_read(out, 'yg_poly') %>%
  mutate(Shape_Length=NULL, Shape_Area=NULL)
st_geometry(yg_poly) <- "geometry"
bp_poly <- st_read(out, 'bp_poly')
st_geometry(bp_poly) <- "geometry"
bp_poly <- select(bp_poly, names(yg_poly))
sd_poly <- rbind(yg_poly, bp_poly)
st_write(sd_poly, out, 'sd_poly', delete_layer=T)
