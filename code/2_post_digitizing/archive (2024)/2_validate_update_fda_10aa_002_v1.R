# FDA 10AA_002
# Drop "Retired" YG features, drop BP sample feature, add unique IDs (REF_ID), merge with YG data
# YG digitized some cutblocks and not others (mid-1990's). Not sure what the criteria was. For that
# reason I've chosen not to add older cutblocks digitized from Inventory layer, until we understand
# YG rationale. Check manual to see if they've updated this section.
# Pierre Vernier
# 2023-10-16

library(sf)
library(terra)
library(dplyr)


# Data packages: template and digitizers
dp <- '../MappingBlitz/FDA_10AA_002/Data_package.gpkg' # input data package
me <- '../Projects/FDA_10AA_002_ME/Data_package.gpkg' # Maegan's modified data package
kl <- '../Projects/FDA_10AA_002_KL/Data_package.gpkg' # Kim's modified data package
hb <- '../MappingBlitz/FDA_10AA_002_HB/Data_package.gpkg' # Hugues's modified data package
pv <- '../MappingBlitz/FDA_10AA_002_PV/Data_package.gpkg' # Maegan's modified data package
out <- '2_post_digitizing/data/fda_10aa_002.gpkg' # output data package

# Create output geopackage with boundary
bnd <- st_read(dp, 'Boundary') %>% st_transform(3578)
st_write(bnd, out, 'fda', delete_layer=T)

# Add fine grid
grd <- st_read('../Data/yt_priority_areas.gpkg', 'nts_yt_9x9') %>% st_transform(3578)
grd <- grd[bnd,]
st_write(grd, out, 'nts_yt_9x9', delete_layer=T)


################################################################################
# LINEAR FEATURES
################################################################################

# Create list of retired features
me_lines_retired <- st_read(me, 'YG_Line') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
kl_lines_retired <- st_read(kl, 'YG_Line') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb_lines_retired <- st_read(hb, 'YG_Line_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
pv_lines_retired <- st_read(pv, 'YG_Line_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
lines_retired <- c(me_lines_retired, kl_lines_retired, hb_lines_retired, pv_lines_retired)

# YG surface disturbances - Drop "Retired"
ygl <- st_read('../Curated_datasets/yt_datasets.gdb', 'Surface_Disturbance_Linear_Features')
ygl <- ygl[bnd,]
ygl <- filter(ygl, !REF_ID %in% lines_retired)
st_write(ygl, out, 'yg_line', delete_layer=T)

# YG surface disturbances - Keep only "Retired"
ygl <- st_read('../Curated_datasets/yt_datasets.gdb', 'Surface_Disturbance_Linear_Features')
ygl <- ygl[bnd,]
ygl <- filter(ygl, REF_ID %in% lines_retired)
st_write(ygl, out, 'yg_line_retired', delete_layer=T)

# Merge all newly digitized features
me_lines_new <- st_read(me, 'BP_Line') %>% st_transform(3578)
kl_lines_new <- st_read(kl, 'BP_Line') %>% st_transform(3578)
hb_lines_new <- st_read(hb, 'BP_Line') %>% st_transform(3578)
pv_lines_new <- st_read(pv, 'BP_Line') %>% st_transform(3578)
lines_new <- rbind(me_lines_new, kl_lines_new, hb_lines_new, pv_lines_new)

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
me_polys_retired <- st_read(me, 'YG_Poly') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
kl_polys_retired <- st_read(kl, 'YG_Poly') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
hb_polys_retired <- st_read(hb, 'YG_Poly_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
pv_polys_retired <- st_read(pv, 'YG_Poly_2023') %>% filter(DATABASE=='Retired') %>% pull(REF_ID)
polys_retired <- c(me_polys_retired, kl_polys_retired, hb_polys_retired, pv_polys_retired)

# YG surface disturbances - Drop "Retired"
yga <- vect('../Curated_datasets/yt_datasets.gdb', 'Surface_Disturbance_Areal_Features') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON')
yga <- yga[bnd,]
yga <- filter(yga, !REF_ID %in% polys_retired)
st_write(yga, out, 'yg_poly', delete_layer=T)

# YG surface disturbances - Keep only "Retired"
yga <- vect('../Curated_datasets/yt_datasets.gdb', 'Surface_Disturbance_Areal_Features') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON')
yga <- yga[bnd,]
yga <- filter(yga, REF_ID %in% polys_retired)
st_write(yga, out, 'yg_poly_retired', delete_layer=T)

# Merge all newly digitized features
me_polys_new <- st_read(me, 'BP_Poly') %>% st_transform(3578)
kl_polys_new <- st_read(kl, 'BP_Poly') %>% st_transform(3578)
hb_polys_new <- st_read(hb, 'BP_Poly') %>% st_transform(3578) %>% select(names(me_polys_new))
pv_polys_new <- st_read(pv, 'BP_Poly') %>% st_transform(3578) %>% select(names(me_polys_new))
polys_new <- rbind(me_polys_new, kl_polys_new, hb_polys_new, pv_polys_new)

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
