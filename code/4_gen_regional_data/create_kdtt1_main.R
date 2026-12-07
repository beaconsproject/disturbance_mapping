# Create data package ('gpkg') for KDTT + 10k buffer
# PV 2024-02-07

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
#yg_ext <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data/projects/yg_disturbances_fixed.gpkg'
#bp_gpkg <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Code/2_post_digitizing/data/yg_bp_disturbances.gpkg'
#yg_ext <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Code/2_post_digitizing/data/yg_disturbances_fixed.gpkg'
kdtt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/kdtt_datasets.gdb'
yt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/yt_datasets.gdb'
bc_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/bc_datasets.gdb'
nt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/nt_datasets.gdb'
ca_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/ca_datasets.gdb'
lfn_gpkg <- 'C:/Users/PIVER37/Desktop/Connectivity/gisdata/lafn718_ipcas.gpkg'
bp_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/bp_datasets.gdb'
# Output data package
gpkg_out <- 'C:/Users/PIVER37/Documents/github/beaconsproject/kdtt_explorer/www/kdtt.gpkg'
#bnd_mini <- 'C:/Users/PIVER37/Documents/github/beaconsproject/geopackage_creator/www/flpr.gpkg'
#gpkg_out_mini <- 'C:/Users/PIVER37/Documents/github/beaconsproject/kdtt_explorer/www/kdtt_subset.gpkg'

################################################################################

# Study area boundary
bnd <- st_read(kdtt_gdb, 'kdtt')
st_write(bnd, gpkg_out, 'KDTT', delete_layer=T)

# IPCAs
aoi <- st_read(lfn_gpkg, 'LAFN718_DraftIPCAs_15NOV2023')
st_write(aoi, gpkg_out, 'LAFN718 planning area', delete_layer=T)
ipca1 <- st_read(lfn_gpkg, 'Draft IPCA: Tu Ball')
ipca2 <- st_read(lfn_gpkg, 'Draft IPCA: Little Rancheria Caribou Herd')
ipca3 <- st_read(lfn_gpkg, 'Draft IPCA: Tu Cho Frances Lake-Nahanni-Hyland')
ipcas <- rbind(ipca1, ipca2, ipca3) %>%
  st_cast('MULTIPOLYGON') %>%
  mutate(Name=c('Draft IPCA: Tu Ball','Draft IPCA: Little Rancheria Caribou Herd',
    'Draft IPCA: Tu Cho Frances Lake-Nahanni-Hyland'))
st_write(ipcas, gpkg_out,  'Draft IPCAs', delete_layer=T)
bc_ipca <- st_read(kdtt_gdb, 'DKK_May2023') %>%
  st_zm(drop=TRUE) %>%
  st_transform(crs) %>%
  mutate(Name='DKK_May2023')
st_write(bc_ipca, gpkg_out, 'BC IPCA (DKK_May2023)', delete_layer=T)

# YG linear disturbances
yt_line <- st_read(bp_gpkg, 'sd_line') %>%
  st_intersection(bnd) %>%
  st_cast('MULTILINESTRING')
#st_write(yt_line, gpkg_out, 'Linear disturbances (YG)', delete_layer=T)
yt_line <- select(yt_line, TYPE_INDUSTRY, TYPE_DISTURBANCE)

# BC surface disturbances
bc_line <- st_read(bp_gdb, 'bc_roads') |>
  st_zm(drop=TRUE) %>%
  select(CAPTURE_DATE, TRANSPORT_LINE_TYPE_CODE) %>%
  mutate(TYPE_INDUSTRY='Transportation', TYPE_DISTURBANCE = 'Access Road') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)

# Combine YT + BC lines
st_geometry(yt_line) <- "geometry"
st_geometry(bc_line) <- "geometry"
sd_line = rbind(yt_line, bc_line)
st_write(sd_line, gpkg_out, 'Linear disturbances', delete_layer=T)

# YG areal disturbances
yt_poly <- vect(bp_gpkg, 'sd_poly') %>%
  st_as_sf() %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
#st_write(yt_poly, gpkg_out, 'Areal disturbances (YG)', delete_layer=T)
yt_poly <- select(yt_poly, TYPE_INDUSTRY, TYPE_DISTURBANCE)

bc_poly <- st_read(bp_gdb, 'bc_disturb') |>
  st_cast('MULTIPOLYGON') %>%
  select(CEF_DISTURB_GROUP_RANK) %>%
  filter(CEF_DISTURB_GROUP_RANK <= 10) %>% # keep disturbed classes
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

# Global mining
bc_mines <- st_read(bc_gdb, 'mines') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  mutate(TYPE_INDUSTRY='Mining', TYPE_DISTURBANCE='Mining') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_write(bc_mines, gpkg_out, 'bc_mines_2022', delete_layer=T)

#nt_mines <- st_read(nt_gdb, 'mines') %>%
#  st_transform(crs) %>%
#  st_intersection(bnd) %>%
#  st_cast('MULTIPOLYGON') %>%
#  mutate(TYPE_INDUSTRY='Mining', TYPE_DISTURBANCE='Mining') %>%
#  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_geometry(nt_mines) <- "geometry"
#st_write(nt_mines, gpkg_out, 'nt_mines_2022', delete_layer=T)

# Combine YT + BC polygons
st_geometry(yt_poly) <- "geometry"
st_geometry(bc_poly) <- "geometry"
st_geometry(bc_mines) <- "geometry"
sd_poly = rbind(yt_poly, bc_poly, bc_mines)
st_write(sd_poly, gpkg_out, 'Areal disturbances', delete_layer=T)

# Fires
fires <- st_read(ca_gdb, 'Fire_History') %>%
  #st_as_sf() %>%
  #st_cast('MULTIPOLYGON') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
fires2 <- select(fires, YEAR, SIZE_HA, CAUSE) %>%
  rename(Year=YEAR, Area_ha=SIZE_HA, Cause=CAUSE) %>%
  mutate(Year=as.character(Year), Area_in_kdtt=st_area(fires)/10000)
st_write(fires2, gpkg_out, 'Fire polygons', delete_layer=T)

nbac <- st_read(ca_gdb, 'NBAC_Jun2023') %>%
  #st_as_sf() %>%
  #st_cast('MULTIPOLYGON') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON')
nbac2 <- select(nbac, YEAR, ADJ_HA, COMMENTS) %>%
  rename(Year=YEAR, Area_ha=ADJ_HA, Comments=COMMENTS) %>%
  mutate(Year=as.character(Year), Area_in_kdtt=st_area(nbac)/10000)
st_write(nbac2, gpkg_out, 'Burned areas', delete_layer=T)

# Canada access 2010 in gaps (NT, YT non mapped extent)
access <- st_read(ca_gdb, 'Canada_access_2010') %>%
  st_transform(crs) #%>%
access <- st_intersection(access, bnd) %>%
  st_cast('MULTIPOLYGON')

nt_bnd <- st_read(ca_gdb, 'Canada_statscan') %>%
  filter(PRENAME=="Northwest Territories") %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_difference(aoi)

nt_access <- st_intersection(access, nt_bnd) %>%
  st_union() %>%
  st_sf() %>% 
  mutate(Label='Access 500m buffer')
st_write(nt_access, gpkg_out, 'Canada access 2010 (NT)', delete_layer=T)

#yt_extent <- vect(yt_gdb, 'Surface_Disturbance_Mapping_Extent') %>%
#  st_as_sf() %>%
#  st_cast('MULTIPOLYGON') %>%
#  st_intersection(bnd) %>%
#  st_cast('MULTIPOLYGON') %>%
#  st_union()

#bc <- st_read(bc_gdb, 'bnd') %>%
#  st_transform(crs)
#diff1 <- st_difference(bnd, bc)
#diff2 <- st_difference(diff1, yt_extent)

#bnd_access <- st_intersection(access, diff2)
#st_write(bnd_access, gpkg_out, 'access_2010', delete_layer=T)

# Footprint and intactness
line <- st_read(gpkg_out, 'Linear disturbances') %>%
  st_buffer(500) %>%
  st_union() %>%
  st_intersection(bnd) %>%
  st_sf()
poly <- st_read(gpkg_out, 'Areal disturbances') %>%
  st_buffer(500) %>%
  st_union() %>%
  st_intersection(bnd) %>%
  st_sf()
foot <- st_union(line, poly)
foot <- st_union(foot, nt_access) %>%
  mutate(Label='Footprint 500m')
st_write(foot, gpkg_out, 'Footprint (500m)', delete_layer=T)
inta <- st_difference(bnd, foot) %>%
  st_sf() %>%
  mutate(Label='Intact landscape (500m)')
st_write(inta, gpkg_out, 'Intactness (500m)', delete_layer=T)

# CPCAD
pa <- st_read(ca_gdb, 'CPCAD_Dec2021') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  select(NAME_E, AICHI_T11, IUCN_CAT, OECM, PROTDATE)
st_write(pa, gpkg_out, 'CPCAD 2021', delete_layer=T)

# Caribou
caribou_yt <- st_read(yt_gdb, 'caribou_yt')
caribou_yt <- caribou_yt[bnd,] %>%
  select(HERD, Type)
caribou_yt <- st_intersection(caribou_yt, bnd)
st_write(caribou_yt, gpkg_out, 'Caribou herds (YT)', delete_layer=T)
caribou_bc <- st_read(bc_gdb, 'caribou_bc') %>%
  st_transform(crs) %>%
  st_zm(drop=T)
caribou_bc <- caribou_bc[bnd,]
caribou_bc <- st_intersection(caribou_bc, bnd) %>%
  select(LASTSURVEY, RISK_STAT, ECOTYPE, HERD_NAME)
st_write(caribou_bc, gpkg_out, 'Caribou herds (BC)', delete_layer=T)

# Sheep
sheep <- st_read('../gisdata/species/ThinhornDistribution_YT_editMay2023/ThinhornDistribution_YT_editMay2023.shp') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  mutate(Range='Sheep range')
st_write(sheep, gpkg_out, 'Thinhorn sheep', delete_layer=T)

# Goat
sheep <- st_read('../gisdata/species/ThinhornDistribution_YT_editMay2023/ThinhornDistribution_YT_editMay2023.shp') %>%
  st_transform(crs) %>%
  st_intersection(bnd)
st_write(sheep, gpkg_out, 'Thinhorn sheep', delete_layer=T)

# Check that all layers exist in the right projection
st_layers(gpkg_out)


# Mini package
#mini <- st_read(bnd_mini) %>%
#  st_transform(crs)
#st_write(mini, gpkg_out_mini, 'KDTT', delete_layer=T)
#nbac <- st_read(gpkg_out, 'Burned areas')
#nbac_mini <- st_intersection(nbac, mini)
#st_write(nbac_mini, gpkg_out_mini, 'Burned areas', delete_layer=T)
#caribou_mini <- st_intersection(caribou_yt, mini)
#st_write(caribou_mini, gpkg_out_mini, 'Caribou herds (YT)', delete_layer=T)
#st_layers(gpkg_out_mini)
