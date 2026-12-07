# Create disturbance data package ('gpkg') for LFN app (this is not a thing yet)
# PV 2024-02-07

library(sf)
library(dplyr)

ipca <- 'C:/Users/PIVER37/Desktop/Connectivity/gisdata/lafn718_ipcas.gpkg'
gpkg_in <- 'C:/Users/PIVER37/Desktop/Connectivity/gisdata/lafn718_datasets.gpkg'
gpkg_out <- 'C:/Users/PIVER37/Documents/github/beaconsproject/lfn_explorer/www/lfn_disturb.gpkg'


bnd <- st_read(gpkg_in, 'bnd')
st_write(bnd, gpkg_out, 'bnd', delete_layer=TRUE)

ipca1 <- st_read(ipca, 'Draft IPCA: Tu Ball')
st_write(ipca1, gpkg_out, 'tu_bal', delete_layer=T)

ipca2 <- st_read(ipca, 'Draft IPCA: Little Rancheria Caribou Herd')
st_write(ipca2, gpkg_out, 'rancheria', delete_layer=T)

ipca3 <- st_read(ipca, 'Draft IPCA: Tu Cho Frances Lake-Nahanni-Hyland')
st_write(ipca3, gpkg_out, 'tu_cho', delete_layer=T)

line <- st_read(gpkg_in, 'sd_line')
st_write(line, 'gpkg_out', 'sd_line', delete_layer=T)

poly <- st_read(gpkg_in, 'sd_poly')
st_write(poly, gpkg_out, 'sd_poly', delete_layer=T)

fires <- st_read(gpkg_in, 'fires')
st_write(fires, gpkg_out, 'sd_poly', delete_layer=T)

line500 <- st_buffer(line, 500) %>%
  st_intersection(bnd) %>%
  st_union() %>%
  st_sf()
poly500 <- st_buffer(poly, 500) %>%
  st_intersection(bnd) %>%
  st_union() %>%
  st_sf()

footprint <- st_union(line500, poly500)
st_write(footprint, gpkg_out, 'footprint_500m', delete_layer=T)
intactness <- st_difference(bnd, footprint)
st_write(intactness, gpkg_out, 'intactness_500m', delete_layer=T)
