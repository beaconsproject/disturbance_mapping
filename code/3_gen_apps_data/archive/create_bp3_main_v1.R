# Create data package ("gpkg") for the disturbance_explorer app (Yukon+BC version)
# (The terra package is required for some layers to circumvent topology errors)
# Pierre Vernier
# 2025-02-25
# 2025-07-17: Added line 50 to drop REF_ID from BC linear disturbances
# Note: The last run only included creating a new grd layer to add 5 additional cells.
#       There were no disturbances within those cells.
# 2026-06-05: Updated paths
# 2026-07-21: Updated protected_areas and fires
# Updated: 2026-08-27
# Last run: 2026-08-27

library(sf)
library(tidyverse)
library(terra)
library(mapview)

# Location of Yukon geodatabase
crs <- 3578 # Yukon Albers equal area (GeoYukon)
ygbp <- "G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/yg_bp_disturbances.gpkg"
bc <- "G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/bc_disturbances.gpkg"
ca <- "G:/Shared drives/gisdata/canada/ca_datasets.gdb"
cpcad <- "G:/Shared drives/Beacons data/Public/cpcad/ProtectedConservedArea_2025.gdb"
gifl2000 <- "G:/Shared drives/Beacons data/Public/intact_forest_landscapes/IFL_2000.gpkg"
gifl2025 <- "G:/Shared drives/Beacons data/Public/intact_forest_landscapes/IFL_2025.gpkg"
nbac_fires <- "G:/Shared drives/Beacons data/Public/fires/nbac/shp/NBAC_merged_1972_to_2025_20260513.shp"
#geou_fires <- "G:/Shared drives/Beacons data/Public/fires/geoyukon/Fire_History.gdb"
#nfdb_large <- "G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_1972to2024_20250630_large_fires.shp"
#nfdb_all <- "G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_1972to2024_20250630_large_fires.shp"

# Output name and crs for data package

gpkg <- "D:/disturbance/data/bp_datasets.gpkg"
#gpkg <- "G:/Shared drives/Beacons data/Public/geopackage_creator/bp_datasets.gpkg"

# Study area boundary
fda <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/bp_aoi.gpkg", "fda")
grd <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/bp_aoi.gpkg", "grid")
bnd <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/bp_aoi.gpkg", "bnd")
lr_extent <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/yg_bp_disturbances.gpkg", "bp_mapping_extent") |>
  filter(PROJECT=="Little Rancheria")
#yg_extent <- st_read("../Data/projects/yg_bp_disturbances.gpkg", "yg_mapping_extent")
not_mapped <- st_read("G:/Shared drives/Disturbance Mapping (digitizing)/Data/projects/yg_bp_disturbances.gpkg", "not_mapped_by_YG&BP")
bead <- "G:/Shared drives/Beacons data/public/BEAD2020/NorthwestTerritories2020.gdb"

# CPCAD
pa <- st_read(cpcad, "ProtectedConservedArea_2025") |>
  st_transform(crs) |>
  st_intersection(bnd) |>
  st_cast("MULTIPOLYGON") |>
  select(NAME_E, IUCN_CAT)

################################################################################
# FIRES: NBAC FOR 1972-2025 AND NFDB FROM 19XX-1971

# Fires from 1972-2025
nbac <- st_read(nbac_fires, "NBAC_merged_1972_to_2025_20260513")
bnd4269 <- bnd |> st_transform(crs(nbac))
nbac1 <- nbac[bnd4269,]
nbac2 <- nbac1 |> st_transform(3578)
nbac3 <- nbac2 |> st_intersection(bnd) |>
  rename(SIZE_HA = POLY_HA, CAUSE = FIRECAUS) |> 
  select(YEAR, SIZE_HA, CAUSE)

# Add fires older than 1972 from GeoYukon (and drop 
#geou <- st_read(geou_fires, "Fire_History")
#geou1 <- geou |>
#    filter(FIRE_YEAR > 1900 & FIRE_YEAR < 1972)
#geou2 <- geou1[bnd,]
#geou3 <- geou2 |> st_intersection(bnd) |>
#  rename(YEAR = FIRE_YEAR, SIZE_HA = AREA_HECTARES, geometry=Shape) |>
#  mutate(CAUSE = NA) |>
#  select(YEAR, SIZE_HA, CAUSE)

# add fires older than 1972 from nfdb
fire_pre72 <- st_read("G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_pre1972_20250630.shp") %>% 
  st_zm(drop = TRUE, what = "ZM") %>% 
  dplyr::select(YEAR, SIZE_HA, CAUSE)
fire_pre72 <- st_transform(fire_pre72, 3578)
fire_pre72 <- fire_pre72 %>%
  st_filter(bnd) %>%
  st_intersection(bnd)

# Merge NBAC + GeoYukon < 1972 (not NFDB since no fires < 1972)
#all_burns <- rbind(nbac3, geou3) |>
all_burns <- rbind(nbac3, fire_pre72) |>
  st_cast("MULTIPOLYGON")
################################################################################

# Intact forest landscapes 2000 and 2020
ifl_2000 <- st_read(gifl2000, "IFL_2000") |>
  st_transform(crs) |>
  mutate(Shape_Length=NULL, Shape_Area=NULL)
ifl_2000 = ifl_2000[grd,]
ifl_2025 <- st_read(gifl2025, "IFL_2025") |>
  st_transform(crs) |>
  mutate(Shape_Length=NULL, Shape_Area=NULL)
ifl_2025 = ifl_2025[grd,]

# BEAD 2020
bead_extent <- st_read(bead, "NWT_Range_Aire") |>
  st_transform(3578) |>
  st_intersection(not_mapped)
bead_line <- st_read(bead, "NWT2020_Disturb_Perturb_Line") |>
  st_transform(3578) |>
  st_intersection(bead_extent) |>
  mutate(TYPE_INDUSTRY="Human", TYPE_DISTURBANCE=Class) |>
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bead_line) <- "geom"

# NWT2020_Disturb_Perturb_Poly contains curved geometries (circular arcs), which the
# FileGDB driver cannot read directly ("Curved geometry types are not supported").
# Convert curves to their linear approximation first, then read the result.
bead_poly_tmp <- tempfile(fileext = ".gpkg")
sf::gdal_utils(
  util = "vectortranslate",
  source = bead,
  destination = bead_poly_tmp,
  options = c("NWT2020_Disturb_Perturb_Poly", "-nlt", "CONVERT_TO_LINEAR")
)
bead_poly <- st_read(bead_poly_tmp) |>
  st_transform(3578) |>
  st_intersection(bead_extent) |>
  mutate(TYPE_INDUSTRY="Human", TYPE_DISTURBANCE=Class) |>
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bead_poly) <- "geom"

# YG surface disturbances
yt_line <- st_read(ygbp, "sd_line") |>
  st_transform(crs) |>
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_geometry(yt_line) <- "geometry"

# BC surface disturbances
bc_line <- st_read(bc, "bc_line") |>
  st_difference(lr_extent) |> # remove bc disturbances from area digitized by Sage
  #mutate(Name=NULL, REF_ID=NULL)
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)

sd_line = rbind(yt_line, bc_line, bead_line) |>
  st_cast("MULTILINESTRING")

yt_poly <- st_read(ygbp, "sd_poly") |>
  st_transform(crs) |>
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE) 
#st_geometry(yt_poly) <- "geometry"

bc_poly <- st_read(bc, "bc_poly") |>
  st_difference(lr_extent) |> # remove bc disturbances from area digitized by Sage
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
  #mutate(Name=NULL)

sd_poly = rbind(yt_poly, bc_poly, bead_poly) |>
  st_cast("MULTIPOLYGON")


# Buffered data: footprint + access 2010

# Human access 2010
abbc <- st_read(ca, "Canada_statscan") |>
  filter(PREABBR %in% c("B.C.","Alta.")) |>
  st_transform(crs) |>
  st_union() |>
  st_sf()

ytnt <- st_read(ca, "Canada_statscan") |>
  filter(PREABBR %in% c("Y.T.","N.W.T.")) |>
  st_transform(crs) |>
  st_union() |>
  st_sf()

not_mapped2 <- not_mapped |>
  st_difference(bead_extent)

not_mapped3 <- not_mapped2 |>
  st_intersection(ytnt)

ha <- st_read(ca, "Canada_access_2010") |>
  st_transform(crs) |>
  st_intersection(not_mapped3) |>
  st_union() |>
  st_sf()

# Footprint
#linear <- sd_line |>
#  st_buffer(500) |>
#  st_union() |>
#  st_sf()
#areal <- sd_poly |>
#  st_buffer(500) |>
#  st_union() |>
#  st_sf()

# Combine
#foot <- st_union(linear, areal) |>
#  st_intersection(bnd)
#foot_ha <- st_union(foot, ha)


###########################################
# ARCHIVE AND DELETE PREVIOUS GEOPACKAGES #
###########################################

# Save to yg_bp_disturbances.gpkg
st_write(bead_extent, ygbp, "bead_extent", delete_layer=TRUE)

# Save to bp_datasets
st_write(bnd, gpkg, "bnd", delete_layer=TRUE)
st_write(fda, gpkg, "fda", delete_layer=TRUE)
st_write(grd, gpkg, "grid", delete_layer=TRUE)
st_write(sd_line, gpkg, "linear_disturbances", delete_layer=TRUE)
st_write(sd_poly, gpkg, "areal_disturbances", delete_layer=TRUE)
st_write(all_burns, gpkg, "fires", delete_layer=TRUE)
st_write(ifl_2000, gpkg, "ifl_2000", delete_layer=TRUE)
st_write(ifl_2025, gpkg, "ifl_2025", delete_layer=TRUE)
st_write(pa, gpkg, "protected_areas", delete_layer=TRUE)
st_write(ha, gpkg, "human_access_where_no_data", delete_layer=TRUE)
#st_write(foot_ha, gpkg, "footprint_500m", delete_layer=TRUE)

st_layers(gpkg)
