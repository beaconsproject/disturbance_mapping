# Prepare BC surface disturbances
# Pierre Vernier
# 2026-09-14

library(sf)
library(tidyverse)

# Area of interest
crs <- 3578 # Yukon Albers equal area (GeoYukon)
gpkg <- "../data/jurisdictions/bc_disturbances.gpkg"
aoi <- st_read("../data/bp_aoi.gpkg", "bnd")
cef <- "G:/Shared drives/gisdata/BC/CEF/BC_CEF_Human_Disturbance_2021.gdb"
rds <- "G:/Shared drives/gisdata/BC/Roads/dgtl_road_atlas.gdb"

# BC mapping extent - eventually clip to BC boundary
st_write(aoi, gpkg, "bc_extent")

# Linear disturbances
bc_line <- st_read(rds, "TRANSPORT_LINE") |>
bc_line <- bc_line |> st_transform(crs) |>
  st_zm(drop=TRUE)
bc_line <- select(bc_line, CAPTURE_DATE, TRANSPORT_LINE_TYPE_CODE) |>
  mutate(REF_ID = paste0("bc",1:nrow(bc_line)),
    TYPE_INDUSTRY = "Transportation",
    TYPE_DISTURBANCE = "Access Road") |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
bc_line <- bc_line[aoi,]
st_geometry(bc_line) <- "geom"
st_write(bc_line, gpkg, "bc_line", delete_layer=T)

# Areal disturbances
bc_poly <- st_read(cef)
bc_poly <- bc_poly |> 
  select(CEF_DISTURB_GROUP_RANK) |>
  filter(CEF_DISTURB_GROUP_RANK <= 10)
bc_poly <- mutate(bc_poly, REF_ID = paste0("bc",1:nrow(bc_poly)))
bc_poly <- st_as_sf(bc_poly) |>
  st_transform(crs) |>
  st_cast("MULTIPOLYGON")
bc_poly <- bc_poly[aoi,]
bc_poly <- mutate(bc_poly,
    TYPE_INDUSTRY = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ "Mining",
      CEF_DISTURB_GROUP_RANK==2 ~ "Transportation",
      CEF_DISTURB_GROUP_RANK==3 ~ "Oil and Gas",
      CEF_DISTURB_GROUP_RANK==4 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==5 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==6 ~ "Urban",
      CEF_DISTURB_GROUP_RANK==7 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==8 ~ "Oil and Gas",
      CEF_DISTURB_GROUP_RANK==9 ~ "Forestry",
      CEF_DISTURB_GROUP_RANK==10 ~ "Agriculture"),
    TYPE_DISTURBANCE = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ "Mining",
      CEF_DISTURB_GROUP_RANK==2 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==3 ~ "Well Pad",
      CEF_DISTURB_GROUP_RANK==4 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==5 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==7 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==8 ~ "Unknown",
      CEF_DISTURB_GROUP_RANK==6 ~ "Urban",
      CEF_DISTURB_GROUP_RANK==9 ~ "Forestry",
      CEF_DISTURB_GROUP_RANK==10 ~ "Agriculture")) |>
  select(REF_ID, TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bc_poly) <- "geom"
st_write(bc_poly, gpkg, "bc_poly", delete_layer=T)

bc_poly
