# Create data package ('gpkg') for LAFN718
# PV 2024-02-16

library(sf)
library(dplyr)
library(terra)

################################################################################
# USER-DEFINED PARAMETERS
################################################################################
# Location of Yukon geodatabase
crs <- 3578 # Yukon Albers equal area (GeoYukon)
# YG + BP merged and validated disturbance dataset for YT
bp_gpkg <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data/projects/yg_bp_disturbances_fixed.gpkg'
yg_ext <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data/projects/yg_disturbances_fixed.gpkg'
#bp_gpkg <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Code/2_post_digitizing/data/yg_bp_disturbances.gpkg'
#yg_ext <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Code/2_post_digitizing/data/yg_disturbances_fixed.gpkg'
yt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/yt_datasets.gdb'
bc_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/bc_datasets.gdb'
ca_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/ca_datasets.gdb'

# Location of study area boundary (geopackage or shapefile)
#study_area <- 'study_areas/LittleRancheria_large_bnd.gpkg'
study_area <- 'C:/Users/PIVER37/Desktop/Connectivity/gisdata/lafn718_ipcas.gpkg'

# Output name and crs for data package
#gpkg_out <- 'data_packages/LittleRancheria_large.gpkg'
gpkg_out <- 'G:/Shared drives/SE Yukon/Connectivity/gisdata/lafn718_datasets.gpkg'
################################################################################

# Study area boundary
bnd <- st_read(study_area, 'LAFN718_DraftIPCAs_15NOV2023') %>%
  st_buffer(30000)
st_write(bnd, gpkg_out, 'bnd', delete_layer=T)

# BP mapping extent
bp_extent <- st_read('H:/Shared drives/Disturbance Mapping (digitizing)/MappingBlitz/yt_priority_areas.gpkg', 'nhn_yt_grid') %>%
  st_transform(3578)
#st_write(bp_extent, gpkg_out, 'bp_extent', delete_layer=T)

# YG mapping extent
yt_extent <- vect(yg_ext, 'yg_extent') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
#st_write(yt_extent, gpkg_out, 'yg_extent', delete_layer=T)

# YG linear disturbances
yt_line <- st_read(bp_gpkg, 'sd_line') %>%
  st_intersection(bnd) %>%
  st_cast('MULTILINESTRING')
#st_write(yt_line, gpkg_out, 'sd_line', delete_layer=T)
yt_line <- select(yt_line, TYPE_INDUSTRY, TYPE_DISTURBANCE)

# BC surface disturbances
bc_line <- st_read(bc_gdb, 'Roads') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTILINESTRING') %>%
  select(CAPTURE_DATE, TRANSPORT_LINE_TYPE_CODE) %>%
  mutate(TYPE_INDUSTRY='Transportation',
    TYPE_DISTURBANCE = 'Access Road') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_write(bc_line, gpkg_out, 'bc_line', delete_layer=T)

st_geometry(yt_line) <- "geometry"
st_geometry(bc_line) <- "geometry"
sd_line = rbind(yt_line, bc_line)
st_write(sd_line, gpkg_out, 'sd_line', delete_layer=T)

# YG areal disturbances
yt_poly <- vect(bp_gpkg, 'sd_poly') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
#st_write(yt_poly, gpkg_out, 'sd_poly', delete_layer=T)
yt_poly <- select(yt_poly, TYPE_INDUSTRY, TYPE_DISTURBANCE)

bc_poly <- vect(bc_gdb, 'cef_2021') %>%
  st_as_sf() %>%
  st_transform(crs) %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  select(CEF_DISTURB_GROUP_RANK) %>%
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
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_write(bc_poly, gpkg_out, 'bc_poly', delete_layer=T)

sd_poly = rbind(yt_poly, bc_poly)
st_write(sd_poly, gpkg_out, 'sd_poly', delete_layer=T)

# Fires
fires <- st_read(ca_gdb, 'Fire_History') %>%
  #st_as_sf() %>%
  #st_cast('MULTIPOLYGON') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(fires, gpkg_out, 'fires', delete_layer=T)

# Canada access 2010 in gaps (NT, YT non mapped extent)
access <- st_read(ca_gdb, 'Canada_access_2010') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')

yt_extent <- vect(yt_gdb, 'Surface_Disturbance_Mapping_Extent') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  st_union()

bc <- st_read(bc_gdb, 'bnd') %>%
  st_transform(crs)
diff1 <- st_difference(bnd, bc)
diff2 <- st_difference(diff1, yt_extent)

bnd_access <- st_intersection(access, diff2)
st_write(bnd_access, gpkg_out, 'access_2010', delete_layer=T)

# Catchments (1:1,000,000)
#catch <- st_read(ca_gdb, 'catchments_boreal_vPB25') %>%
#  st_transform(crs)
#catch2 <- catch[bnd,]
#st_write(catch2, gpkg_out, 'catchments', delete_layer=T)

# CPCAD
pa <- st_read(ca_gdb, 'CPCAD_Dec2021') %>%
  st_transform(3578) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(pa, gpkg_out, 'cpcad_2021', delete_layer=T)

# Quartz claims (active)
yt_quartz <- st_read(yt_gdb, 'Quartz_Claims_50k') %>%
  st_intersection(bnd) %>%
  filter(TENURE_STATUS=='Active') %>%
  st_cast('MULTIPOLYGON')
st_write(yt_quartz, gpkg_out, 'quartz_claims', delete_layer=T)

# Placer claims (active)
yt_placer <- st_read(yt_gdb, 'Placer_Claims_50k') %>%
  st_intersection(bnd) %>%
  filter(TENURE_STATUS=='Active') %>%
  st_cast('MULTIPOLYGON')
st_write(yt_placer, gpkg_out, 'placer_claims', delete_layer=T)

# Wilderness tourism activities
yt_wild <- st_read(yt_gdb, 'Wilderness_Tourism_Activities') %>%
  st_intersection(bnd)
st_write(yt_wild, gpkg_out, 'wilderness_activities', delete_layer=T)

# Forest openings - DOES NOT WORK: Points of LinearRing
#x <- vect(yt_gdb, 'Forest_Openings') %>%
#  st_as_sf() %>%
#  st_intersection(bnd) %>%
#  st_cast('MULTIPOLYGON')
#st_write(x, gpkg_out, 'forest_openings', delete_layer=T)

# Forest openings pre 1990
x <- st_read(yt_gdb, 'Forest_Openings_Pre_1990') %>%
  st_intersection(bnd)
st_write(x, gpkg_out, 'forest_openings_<1990', delete_layer=T)

# Cutting permits
x <- vect(yt_gdb, 'Cutting_Permits_50k') %>%
  st_as_sf() %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(x, gpkg_out, 'cutting_permits', delete_layer=T)

# Forest resource roads
x <- st_read(yt_gdb, 'Forest_Resource_Roads_50k') %>%
  st_intersection(bnd) %>%
  st_cast('MULTILINESTRING')
st_write(x, gpkg_out, 'forest_roads', delete_layer=T)

# Outfitting concessions
x <- st_read(yt_gdb, 'Outfitting_Concessions_250k') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(x, gpkg_out, 'outfitting_concessions', delete_layer=T)

# Trapping concessions
x <- st_read(yt_gdb, 'Trapping_Concessions_250k') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(x, gpkg_out, 'trapping_concessions', delete_layer=T)

# Personal use fuelwood areas
x <- vect(yt_gdb, 'Personal_Use_Fuelwood_Areas_50k') %>%
  st_as_sf() %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
st_write(x, gpkg_out, 'fuelwood_areas', delete_layer=T)


# Check that all layers exist in the right projection
st_layers(gpkg_out)
