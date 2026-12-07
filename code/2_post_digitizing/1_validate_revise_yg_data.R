# Fix YG linear and areal disturbances data
# Pierre Vernier 
# 2026-09-14

library(sf)
library(terra)
library(tidyverse)

# Output name and location of data package
#gpkg_out <- "2_post_digitizing/data/yg_disturbances_fixed.gpkg"
gpkg_out <- "../data/jurisdictions/yg_disturbances.gpkg"

################################################################################
# YG MAPPING EXTENT

#yt_gdb <- "C:/Users/PIVER37/Documents/gisdata/YT/Surface_Disturbance_Mapping_Extent.gdb"
yt_gdb <- "G:/Shared drives/Disturbance Mapping/gisdata/YT/YG_SurfaceDisturbance/Surface_Disturbance_Mapping_Extent.gdb"
yg_extent <- vect(yt_gdb, "Surface_Disturbance_Mapping_Extent") |>
  st_as_sf() |>
  st_cast("MULTIPOLYGON")
st_write(yg_extent, gpkg_out, "yg_extent", delete_layer=T)

################################################################################
# YG LINEAR DISTURBANCES

# Location of Yukon geodatabase
#yt_gdb <- "C:/Users/PIVER37/Documents/gisdata/YT/Surface_Disturbance_linear_Features.gdb"
yt_line <- "G:/Shared drives/Disturbance Mapping/gisdata/YT/YG_SurfaceDisturbance/Surface_Disturbance_Linear_Features.gdb"

# Fix errors found in validate_YG_data.R
yg_line <- st_read(yt_line, "Surface_Disturbance_Linear_Features") |>
  mutate(
    TYPE_INDUSTRY = case_when(
    TYPE_INDUSTRY=="Mining" & TYPE_DISTURBANCE %in% c("Access Assumed","Access Road","Right of Way","Trail","Unpaved Road") ~ "Transportation",
    TYPE_INDUSTRY=="Utility" & TYPE_DISTURBANCE=="Access Assumed" ~ "Transportation",
    TYPE_INDUSTRY=="Utility" & TYPE_DISTURBANCE=="Pipeline" ~ "Oil and Gas",
    TYPE_INDUSTRY=="Transportation" & TYPE_DISTURBANCE %in% c("Survey / Cutline","Survey / Cutline - Quartz") ~ "Mining",
    TYPE_INDUSTRY=="Rural" & TYPE_DISTURBANCE=="Trail" ~ "Transportation",
    TYPE_INDUSTRY=="Unknown" & TYPE_DISTURBANCE=="Access Road" ~ "Transportation",
    TYPE_INDUSTRY=="Oil and Gas" & TYPE_DISTURBANCE %in% c("Access Road","Access Assumed","Unpaved Road") ~ "Transportation",
    TYPE_INDUSTRY=="Oil and Gas" & TYPE_DISTURBANCE=="Survey / Cutline" ~ "Unknown",
    TYPE_INDUSTRY=="Administration" & TYPE_DISTURBANCE=="Survey / Cutline" ~ "Unknown",
    TYPE_INDUSTRY=="Forestry" & TYPE_DISTURBANCE %in% c("Access Assumed","Access Road","Trail","Unpaved Road") ~ "Transportation",
    TYPE_INDUSTRY=="Forestry" & TYPE_DISTURBANCE == "Survey / Cutline" ~ "Unknown",
    TYPE_INDUSTRY=="Urban" & TYPE_DISTURBANCE=="Driveway" ~ "Rural",
    TYPE_INDUSTRY=="Urban" & TYPE_DISTURBANCE %in% c("Local Road","Unpaved Road") ~ "Transportation",
    .default = TYPE_INDUSTRY),
    TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE %in% c("Diversion Channel","Unknown NRN") ~ "Unknown",
    TYPE_DISTURBANCE=="Collector Road" ~ "Local Road",
    TYPE_DISTURBANCE=="Laneway" ~ "Local Road",
    TYPE_DISTURBANCE=="Railway" ~ "Railway",
    TYPE_DISTURBANCE=="Highway" ~ "Arterial Road",
    .default = TYPE_DISTURBANCE))
st_write(yg_line, gpkg_out, "yg_line", delete_layer=T)

################################################################################
# YG AREAL DISTURBANCES

# Location of Yukon geodatabase
#yt_gdb <- "C:/Users/PIVER37/Documents/gisdata/YT/Surface_Disturbance_Areal_Features.gdb"
yt_poly <- "G:/Shared drives/Disturbance Mapping/gisdata/YT/YG_SurfaceDisturbance/Surface_Disturbance_Areal_Features.gdb"

# Fix errors found in validate_YG_data.R
yg_poly <- vect(yt_poly, "Surface_Disturbance_Areal_Features") |> 
  st_as_sf() |>
  mutate(
    TYPE_INDUSTRY = case_when(
    TYPE_INDUSTRY=="Forestry" & TYPE_DISTURBANCE=="Pullout / Turn Area" ~ "Transportation",
    TYPE_INDUSTRY=="Forestry" & TYPE_DISTURBANCE %in% c("Clearing","Building") ~ "Unknown",
    TYPE_INDUSTRY=="Rural" & TYPE_DISTURBANCE %in% c("Clearing","Dam","Industrial","Pond","Recreation Area","Rural Residential","Tower") ~ "Urban",
    TYPE_INDUSTRY=="Rural" & TYPE_DISTURBANCE=="Building" ~ "Unknown",
    TYPE_INDUSTRY=="Urban" & TYPE_DISTURBANCE=="Airstrip" ~ "Transportation",
    TYPE_INDUSTRY=="Unknown" & TYPE_DISTURBANCE=="Building" ~ "Urban",
    TYPE_INDUSTRY=="Tranportation" & TYPE_DISTURBANCE=="Clearing" ~ "Transportation",
    TYPE_INDUSTRY=="Transportation" & TYPE_DISTURBANCE=="Building" ~ "Unknown",
    TYPE_INDUSTRY=="Transportation" & TYPE_DISTURBANCE %in% c("Pond","Cul-de-sac / Turn Area") ~ "Urban",
    TYPE_INDUSTRY=="Mining" & TYPE_DISTURBANCE %in% c("Airstrip","Clearing","Pullout / Turn Area","Road Cut and Fill") ~ "Transportation",
    TYPE_INDUSTRY=="Mining" & TYPE_DISTURBANCE=="Cul-de-sac / Turn Area" ~ "Urban",
    TYPE_INDUSTRY=="Oil and Gas" & TYPE_DISTURBANCE=="Unknown" ~ "Unknown",
    TYPE_INDUSTRY=="Oil and Gas" & TYPE_DISTURBANCE=="Camp" ~ "Mining",
    TYPE_INDUSTRY=="Oil and Gas" & TYPE_DISTURBANCE %in% c("Clearing","Road Cut and Fill") ~ "Transportation",
    TYPE_INDUSTRY=="Utility" & TYPE_DISTURBANCE=="Unknown" ~ "Unknown",
    TYPE_INDUSTRY=="Utility" & TYPE_DISTURBANCE=="Clearing" ~ "Urban",
    TYPE_INDUSTRY=="Utility" & TYPE_DISTURBANCE=="Building" ~ "Urban",
    .default = TYPE_INDUSTRY),
    TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE=="Road Corridor" ~ "Unknown",
    TYPE_DISTURBANCE=="Roadside Gravel" ~ "Gravel Pit / Quarry",
    .default = TYPE_DISTURBANCE)) |>
  st_cast("MULTIPOLYGON")
st_write(yg_poly, gpkg_out, "yg_poly", delete_layer=T)

################################################################################
# CHECK YG LAYERS

st_layers(gpkg_out)
