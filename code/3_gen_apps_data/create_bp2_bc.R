# Prepare BC surface disturbances
# Pierre Vernier
# 2026-09-14

library(sf)
library(tidyverse)

# Area of interest
crs <- 3578 # Yukon Albers equal area (GeoYukon)
gpkg <- "../data/jurisdictions/bc_disturbances.gpkg"
aoi <- st_read("../data/bp_aoi.gpkg", "bnd")
cef <- "G:/Shared drives/gisdata/BC/Human_Disturbance_2025/BC_Human_Disturbance_2025.gpkg"
rds <- "G:/Shared drives/gisdata/BC/BC_CE_Integrated_Roads_2026/BC_CE_Integrated_Roads_2026.gdb"
#rds <- "G:/Shared drives/gisdata/BC/Roads/dgtl_road_atlas.gdb"

# BC mapping extent - eventually clip to BC boundary
st_write(aoi, gpkg, "bc_extent")

# Areal disturbances
bc_poly <- st_read(cef, "BC_Human_Disturb_noBTM_2025_merge")
bc_poly2 <- bc_poly |> st_zm(drop=TRUE)
bc_poly3 <- st_as_sf(bc_poly2) |>
  st_transform(crs) |>
  st_cast("MULTIPOLYGON")
bc_poly4 <- bc_poly3[aoi,]
bc_poly4 <- mutate(bc_poly4, REF_ID = paste0("bc",1:nrow(bc_poly4)))
bc_poly4 <- mutate(bc_poly4,
    TYPE_INDUSTRY = case_when(
      DISTURB_GROUP_RANK==1 ~ "Mining",
      DISTURB_GROUP_RANK==2 ~ "Transportation",
      DISTURB_GROUP_RANK==3 ~ "Oil and Gas",
      DISTURB_GROUP_RANK==4 ~ "Urban",
      DISTURB_GROUP_RANK==5 ~ "Transportation",
      DISTURB_GROUP_RANK==6 ~ "Urban",
      DISTURB_GROUP_RANK==7 ~ "Urban",
      DISTURB_GROUP_RANK==8 ~ "Oil and Gas",
      DISTURB_GROUP_RANK==9 ~ "Forestry",
      DISTURB_GROUP_RANK==10 ~ "Agriculture",
      DISTURB_GROUP_RANK==11 ~ "Unknown",
      DISTURB_GROUP_RANK==12 ~ "Urban"),
    TYPE_DISTURBANCE = case_when(
      DISTURB_GROUP_RANK==1 ~ "Mining",
      DISTURB_GROUP_RANK==2 ~ "Unknown",
      DISTURB_GROUP_RANK==3 ~ "Well Pad",
      DISTURB_GROUP_RANK==4 ~ "Dam",
      DISTURB_GROUP_RANK==5 ~ "Unknown",
      DISTURB_GROUP_RANK==6 ~ "Urban",
      DISTURB_GROUP_RANK==7 ~ "Recreation Area",
      DISTURB_GROUP_RANK==8 ~ "Seismic Line",
      DISTURB_GROUP_RANK==9 ~ "Forestry",
      DISTURB_GROUP_RANK==10 ~ "Agriculture",
      DISTURB_GROUP_RANK==10 ~ "Unknown",
      DISTURB_GROUP_RANK==10 ~ "Urban")) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bc_poly4) <- "geom"
st_write(bc_poly4, gpkg, "bc_poly", delete_layer=T)

# Linear disturbances
bc_line <- st_read(rds, "integrated_roads_2026")
bc_line2 <- bc_line |> st_transform(crs)
bc_line3 <- bc_line2[aoi,]
bc_line4 <- bc_line3 |>
  mutate(REF_ID = paste0("bc",1:nrow(bc_line3)),
    TYPE_INDUSTRY = "Transportation",
    TYPE_DISTURBANCE = "Access Road") |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bc_line4) <- "geom"

st_write(bc_line4, gpkg, "bc_line", delete_layer=T)

