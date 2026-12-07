library(sf)
library(dplyr)

gdb_lyrs <- st_layers('../Data/yt_priority_areas.gdb')

for (i in gdb_lyrs$name) {
    print(i)
    x1 <- st_read('../Data/yt_priority_areas.gdb', i)
    x2 <- st_write(x1, '../Data/yt_priority_areas.gpkg', i, delete_layer=T)
}

