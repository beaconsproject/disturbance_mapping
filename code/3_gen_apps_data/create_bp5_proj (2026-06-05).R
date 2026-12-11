# Create geopackage with projected datasets e.g., active mining claims
# Keep Active and drop Expired and Pending
# Pierre Vernier
# 2026-01-11
# 2026-06-05: Updated paths

library(sf)
library(dplyr)


# YUKON ONLY
fo <- "../Data/geopackage_creator/projected.gpkg"

quartz_claims = st_read("G:/Shared drives/Disturbance Mapping/gisdata/YT/GeoYukon/Mining/Quartz_Claims_50k.gdb") %>%
  #filter(TENURE_STATUS=="Active") %>%
  select(TENURE_STATUS, EXPIRY_DATE)
st_write(quartz_claims, fo, "Quartz Claims", delete_layer=T)

placer_claims = st_read("G:/Shared drives/Disturbance Mapping/gisdata/YT/GeoYukon/Mining/Placer_Claims_50k.gdb") %>%
  #filter(TENURE_STATUS=="Active") %>%
  select(TENURE_STATUS, EXPIRY_DATE)
st_write(placer_claims, fo, "Placer Claims", delete_layer=T)

st_layers(fo_kdtt)


# YUKON + BC FOR KDTT CREATED BY KIM - NO PRJ FILE
fo_kdtt <- "../Data/geopackage_creator/projected_kdtt.gpkg"

p <- st_read("G:/Shared drives/Caribou/data_raw/mining_layers_to_add/KDTT_BC_YT_placer_dslv/KDTT_BC_YT_placer_dslv.shp")
q <- st_read("G:/Shared drives/Caribou/data_raw/mining_layers_to_add/KDTT_BC_YT_quartz_mineral_dslv/KDTT_BC_YT_quartz_mineral_dslv.shp")
st_write(p, fo_kdtt, "placer_claims", delete_layer=TRUE)
st_write(q, fo_kdtt, "quartz_claims", delete_layer=TRUE)

st_layers(fo_kdtt)
