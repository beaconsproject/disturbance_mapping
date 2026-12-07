# Create data package ('gpkg') for the disturbance_explorer app (Yukon+BC version)
# (The terra package is required for some layers to circumvent topology errors)
# Pierre Vernier
# 2025-02-24
# Note: The last run only included creating a new grd layer to add 5 additional cells.
#       There were no disturbances within those cells.
library(sf)
library(tidyverse)
library(terra)
library(mapview)

################################################################################
# USER-DEFINED PARAMETERS
################################################################################

# Location of Yukon geodatabase
#crs <- 'ESRI:102001' # Canada Albers equal area
crs <- 3578 # Yukon Albers equal area (GeoYukon)
ygbp <- '../Data/projects/yg_bp_disturbances.gpkg'
bc <- 'D:/gisdata/123/bc_datasets.gdb'
ca <- 'D:/gisdata/123/ca_datasets.gdb'

# Extent of study area boundary (gdb, gpkg, or shp)
bp <- '../Data/geopackage_creator/planning_region_extent.gpkg'

# Output name and crs for data package
gpkg <- '../Data/geopackage_creator/bp_datasets.gpkg'

################################################################################

# Study area boundary
fda <- st_read(bp) %>%
  st_transform(crs) %>%
  rename(FDA=FDA_M) %>%
  mutate(smallBND=NULL) %>%
  st_cast('MULTIPOLYGON')
st_write(fda, gpkg, 'fda', delete_layer=TRUE)

# SBFI 15x15 grid (100km2)
grd <- st_read('D:/gisdata/grids/sbfi/sbfi.gpkg', 'SBFI_10x10k') %>%
  st_transform(crs)
grd_extra <- filter(grd, ID %in% c(70558,70572,70573,70587,70588)) # Added 2025-02-24 to fit LR home range bnd
grd <- grd[fda,]
grd <- bind_rows(grd, grd_extra)
grd <- mutate(grd, Id=rownames(grd), Area_km2 = st_area(grd)/1000000, x=NULL, area_m2=NULL, ID=NULL, SBFI=NULL) %>%
  st_cast('MULTIPOLYGON')
st_write(grd, gpkg, 'grid', delete_layer=T)

bnd <- st_union(grd) %>%
  st_sf()
st_write(bnd, gpkg, 'bnd', delete_layer=TRUE)

# CPCAD
pa <- st_read(ca, 'CPCAD_Dec2021') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  select(NAME_E, IUCN_CAT)
st_write(pa, gpkg, 'protected_areas')

# YG surface disturbances
yt_line <- st_read(ygbp, 'sd_line') %>%
  st_transform(crs) %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)

# BC surface disturbances
bc_line <- st_read(bc, 'Roads') %>%
  st_transform(crs) %>%
  st_zm(drop=TRUE) %>%
  select(CAPTURE_DATE, TRANSPORT_LINE_TYPE_CODE) %>%
  mutate(TYPE_INDUSTRY='Transportation',
    TYPE_DISTURBANCE = 'Access Road') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
bc_line <- bc_line[grd,]

st_geometry(yt_line) <- "geometry"
st_geometry(bc_line) <- "geometry"
sd_line = rbind(yt_line, bc_line)
st_write(sd_line, gpkg, 'sd_line', delete_layer=T)

yt_poly <- st_read(ygbp, 'sd_poly') %>%
  st_transform(crs) %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)

bc_poly <- st_read(bc, 'cef_2021') #%>%
bc_poly1 <-  st_as_sf(bc_poly) %>%
  st_transform(crs) %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) #%>%
bc_poly1 <- st_cast(bc_poly, 'MULTIPOLYGON') %>%
  filter(CEF_DISTURB_GROUP_RANK <= 10) %>%
  mutate(
    TYPE_INDUSTRY = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ 'Mining',
      CEF_DISTURB_GROUP_RANK==2 ~ 'Transportation',
      CEF_DISTURB_GROUP_RANK==3 ~ 'Oil and Gas',
      CEF_DISTURB_GROUP_RANK==4 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==5 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==6 ~ 'Urban',
      CEF_DISTURB_GROUP_RANK==7 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==8 ~ 'Oil and Gas',
      CEF_DISTURB_GROUP_RANK==9 ~ 'Forestry',
      CEF_DISTURB_GROUP_RANK==10 ~ 'Agriculture'),
    TYPE_DISTURBANCE = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ 'Mining',
      CEF_DISTURB_GROUP_RANK==2 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==3 ~ 'Well Pad',
      CEF_DISTURB_GROUP_RANK==4 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==5 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==7 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==8 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==6 ~ 'Urban',
      CEF_DISTURB_GROUP_RANK==9 ~ 'Forestry',
      CEF_DISTURB_GROUP_RANK==10 ~ 'Agriculture')) %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE) %>%
  st_transform(crs)
bc_poly2 <- bc_poly1[grd,]

st_geometry(yt_poly) <- "geometry"
st_geometry(bc_poly2) <- "geometry"
sd_poly = rbind(yt_poly, bc_poly2)
st_write(sd_poly, gpkg, 'sd_poly', delete_layer=T)

# YG fires
fires <- st_read(ca, 'Fire_History') %>%
  st_transform(crs) %>%
  st_zm(drop=TRUE) %>%
  select(YEAR, SIZE_HA, CAUSE)
fires <- fires[grd,]
st_write(fires, gpkg, 'fires', delete_layer=T)

# Intact forest landscapes 2000 and 2020
ifl_2000 <- st_read(ca, 'Global_IFL_2000') %>%
  st_transform(crs) %>%
  mutate(Shape_Length=NULL, Shape_Area=NULL)
ifl_2000 = ifl_2000[grd,]
st_write(ifl_2000, gpkg, 'ifl_2000', delete_layer=T)
ifl_2020 <- st_read(ca, 'Global_IFL_2020') %>%
  st_transform(crs) %>%
  mutate(Shape_Length=NULL, Shape_Area=NULL)
ifl_2020 = ifl_2020[grd,]
st_write(ifl_2020, gpkg, 'ifl_2020', delete_layer=T)

####################################################################################################
# Buffered data: footprint + access 2010
####################################################################################################

grd1 <- st_union(grd) %>%
  st_sf()

# Human access 2010
ytnt <- st_read(ca, 'Canada_statscan') %>%
  st_transform(crs) %>%
  filter(PREABBR %in% c('Y.T.', 'N.W.T.')) %>%
  st_union() %>%
  st_sf()

not_mapped <- st_read('../Data/projects/yg_bp_disturbances.gpkg', 'not_mapped_by_YG&BP') %>%
  st_intersection(ytnt)
 
ha <- st_read(ca, 'Canada_access_2010') %>%
  st_transform(crs)
ha <- st_intersection(ha, not_mapped) %>%
  st_union() %>%
  st_sf()

# Footprint
linear <- st_read(gpkg, 'sd_line') %>%
  st_buffer(500) %>%
  st_union() %>%
  st_sf()
areal <- st_read(gpkg, 'sd_poly') %>%
  st_buffer(500) %>%
  st_union() %>%
  st_sf()

# Combine
foot <- st_union(linear, areal) %>%
  st_intersection(grd1)
foot_ha <- st_union(foot, ha)

st_write(foot_ha, gpkg, 'footprint_500m', delete_layer=TRUE)

st_layers(gpkg)
