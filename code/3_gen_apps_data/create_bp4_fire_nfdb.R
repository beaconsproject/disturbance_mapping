# Process fires for bp_datasets
library(dplyr)
library(sf)


# FIRES NFDB

fire72_20 <- st_read("G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_1972to2020_20250630.shp") %>% 
  st_zm(drop = TRUE, what = "ZM") %>% 
  dplyr::select(YEAR, SIZE_HA, CAUSE)

fire21_24 <- st_read("G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_2021to2024_20250630.shp") %>% 
  st_zm(drop = TRUE, what = "ZM") %>% 
  dplyr::select(YEAR, SIZE_HA, CAUSE)

fire_pre72 <- st_read("G:/Shared drives/Beacons data/Public/fires/nfdb/NFDB_poly_pre1972_20250630.shp") %>% 
  st_zm(drop = TRUE, what = "ZM") %>% 
  dplyr::select(YEAR, SIZE_HA, CAUSE)
   
fires <- rbind(fire_pre72, fire72_20 ,fire21_24)

fires <- fires %>%
  mutate(CAUSE = case_when(CAUSE == "H" ~ "Human",
                           CAUSE == "N" ~ "Natural",
                           CAUSE == "U" ~ "Unknown",
                           CAUSE == "H-PB" ~ "Human",
                           CAUSE == "Re" ~ "Unknown"),
         YEAR = as.integer(YEAR))

fires_3578 <- st_transform(fires, 3578)

aoi <- st_read("G:/Shared drives/Beacons data/Public/geopackage_creator/bp_datasets.gpkg", layer = "bnd")

fires_nfdb <- fires_3578 %>%
  st_filter(aoi) %>%
  st_intersection(aoi)

fires_nfdb <- fires_nfdb %>%
  st_cast("MULTIPOLYGON")

st_write(fires_nfdb, "G:/Shared drives/Beacons data/Public/geopackage_creator/bp_fires.gpkg", layer = "fires_nfdb", delete_layer=TRUE)


# FIRES NBAC

bnd <- aoi
nbac_fires <- "G:/Shared drives/Beacons data/Public/fires/nbac/shp/NBAC_merged_1972_to_2025_20260513.shp"
nbac <- st_read(nbac_fires, "NBAC_merged_1972_to_2025_20260513")
bnd4269 <- bnd |> st_transform(crs(nbac))
nbac1 <- nbac[bnd4269,]
nbac2 <- nbac1 |> st_transform(3578)
nbac3 <- nbac2 |> st_intersection(bnd) |>
  rename(SIZE_HA = POLY_HA, CAUSE = FIRECAUS) |> 
  select(YEAR, SIZE_HA, CAUSE)
nbac3 <- nbac3 |>
  st_cast("MULTIPOLYGON")
st_write(nbac3, "G:/Shared drives/Beacons data/Public/geopackage_creator/bp_fires.gpkg", layer = "fires_nbac", delete_layer=TRUE)


# FIRES

fires <- st_read("G:/Shared drives/Beacons data/Public/geopackage_creator/bp_datasets.gpkg", layer = "fires")
st_write(fires, "G:/Shared drives/Beacons data/Public/geopackage_creator/bp_fires.gpkg", layer = "fires_old", delete_layer=TRUE)
st_write(all_burns, "G:/Shared drives/Beacons data/Public/geopackage_creator/bp_fires.gpkg", layer = "fires", delete_layer=TRUE)


st_layers("G:/Shared drives/Beacons data/Public/geopackage_creator/bp_fires.gpkg")
