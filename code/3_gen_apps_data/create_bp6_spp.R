# Create geopackage with species datasets
# Pierre Vernier
# 2024-08-22

library(sf)
library(dplyr)

fo <- '../Data/geopackage_creator/species.gpkg'

# YT caribou (added 2024-02-26)
yt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/yt_datasets.gdb'
caribou_yt <- st_read(yt_gdb, 'caribou_yt') %>%
  select(HERD, Type)
st_write(caribou_yt, fo, 'Caribou Herds', delete_layer=T)

wetlands = st_read('G:/Shared drives/RENR365_species/wetlands/key-wetlands-2011.shp') %>%
  st_transform(3578) %>% st_cast('MULTIPOLYGON')
st_write(wetlands, fo, 'Key Wetlands 2011', delete_layer=T, delete_dsn=T)

sheep = st_read('G:/Shared drives/RENR365_species/Thinhorn Sheep/ThinhornDistribution_YT_editMay2023.shp') %>%
  st_transform(3578) %>% st_cast('MULTIPOLYGON')
st_write(sheep, fo, 'Thinhorn Sheep', delete_layer=T)

elk = st_read('G:/Shared drives/RENR365_species/elk/Takhini_Valley_Elk_approxRange_polygon.shp') %>%
  st_transform(3578)
st_write(elk, fo, 'Elk Takhini Valley', delete_layer=T)

moose = st_read('G:/Shared drives/RENR365_species/moose/Moose_Key_Wildlife_Areas.shp') %>%
  st_transform(3578) %>% st_cast('MULTIPOLYGON')
st_write(moose, fo, 'Moose Key Areas', delete_layer=T)

salmon_major = st_read('G:/Shared drives/RENR365_species/salmon/chinook_spawning_sties_Major.shp') %>%
  st_transform(3578)
st_write(salmon_major, fo, 'Chinook Spawning - Major', delete_layer=T)

salmon_minor = st_read('G:/Shared drives/RENR365_species/salmon/chinook_spawning_sties_Minor.shp') %>%
  st_transform(3578)
st_write(salmon_minor, fo, 'Chinook Spawning - Minor', delete_layer=T)

caribou_lr_bc = st_read('G:/Shared drives/RENR365_species/caribou/BC_Little_Rancheria_Caribou_Range.shp') %>%
  st_transform(3578)
st_write(caribou_lr_bc, fo, 'Caribou Little Rancheria (BC)', delete_layer=T)

caribou_lr_yt = st_read('G:/Shared drives/RENR365_species/caribou/Yukon_Little_Rancheria_Caribou_Range.shp') %>%
  st_transform(3578)
st_write(caribou_lr_yt, fo, 'Caribou Little Rancheria (YT)', delete_layer=T)

caribou_cc = st_read('G:/Shared drives/RENR365_species/caribou/clear_creek_caribou_range.shp') %>%
  st_transform(3578)
st_write(caribou_cc, fo, 'Caribou Clear Creek', delete_layer=T)

caribou_fin = st_read('G:/Shared drives/RENR365_species/caribou/finlayson_caribou_range.shp') %>%
  st_transform(3578)
st_write(caribou_fin, fo, 'Caribou Finlayson', delete_layer=T)

st_layers(fo)
