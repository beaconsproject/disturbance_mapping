# Create linear_disturbances and areal_disturbances layers for bp_datasets.gpkg
# 2026-09-15

library(sf)
library(dplyr)

# Location of Yukon geodatabase
crs <- 3578 # Yukon Albers equal area (GeoYukon)
ygbp <- "../data/jurisdictions/yg_bp_disturbances.gpkg"
bc <- "../data/jurisdictions/bc_disturbances.gpkg"
bead <- "G:/Shared drives/Beacons data/public/BEAD2020/NorthwestTerritories2020.gdb"

# Output name and crs for data package
gpkg <- "../data/bp_datasets.gpkg"

# Study area boundary
fda <- st_read("../data/bp_aoi.gpkg", "fda")
grd <- st_read("../data/bp_aoi.gpkg", "grid")
bnd <- st_read("../data/bp_aoi.gpkg", "bnd")
lr_extent <- st_read("../data/mapping_extent.gpkg", "bp_mapping_extent") |>
  filter(PROJECT=="Little Rancheria")
#yg_extent <- st_read("../Data/projects/yg_bp_disturbances.gpkg", "yg_mapping_extent")
not_mapped <- st_read("../data/mapping_extent.gpkg", "not_mapped_by_YG&BP")

# BEAD 2020
bead_extent <- st_read(bead, "NWT_Range_Aire") |>
  st_transform(3578) |>
  st_intersection(not_mapped)
bead_line <- st_read(bead, "NWT2020_Disturb_Perturb_Line") |>
  st_transform(3578) |>
  st_intersection(bead_extent) |>
  mutate(REF_ID = paste0("bd",row_number()), TYPE_INDUSTRY="Human", TYPE_DISTURBANCE=Class) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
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
  mutate(REF_ID = paste0("bd",row_number()), TYPE_INDUSTRY="Human", TYPE_DISTURBANCE=Class) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bead_poly) <- "geom"

# YG surface disturbances
yt_line <- st_read(ygbp, "yg_bp_line") |>
  st_transform(crs) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)

# BC surface disturbances
bc_line <- st_read(bc, "bc_line") |>
  st_difference(lr_extent) |> # remove bc disturbances from area digitized by Sage
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)

sd_line = rbind(yt_line, bc_line, bead_line) |>
  st_cast("MULTILINESTRING")

yt_poly <- st_read(ygbp, "yg_bp_poly") |>
  st_transform(crs) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE) 

bc_poly <- st_read(bc, "bc_poly") |>
  st_difference(lr_extent) |> # remove bc disturbances from area digitized by Sage
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)

sd_poly = rbind(yt_poly, bc_poly, bead_poly) |>
  st_cast("MULTIPOLYGON")

st_write(sd_line, gpkg, "linear_disturbances", delete_layer=TRUE)
st_write(sd_poly, gpkg, "areal_disturbances", delete_layer=TRUE)


# Footprint 500m - buffer linear and areal disturbances
linear <- st_read(gpkg, "linear_disturbances") |>
  st_buffer(500) |>
  st_union() |>
  st_sf()
st_geometry(linear) <- "geom"
areal <- st_read(gpkg, "areal_disturbances") |>
  st_buffer(500) |>
  st_union() |>
  st_sf()
st_geometry(areal) <- "geom"
foot <- st_union(linear, areal)
foot1 <- foot |> 
  st_intersection(bnd)
foot2 <- foot1 |>
  st_collection_extract("POLYGON")
foot3 <- foot2 |> st_cast("MULTIPOLYGON")

st_write(foot3, gpkg, "footprint_500m", delete_layer=TRUE)

st_layers(gpkg)

