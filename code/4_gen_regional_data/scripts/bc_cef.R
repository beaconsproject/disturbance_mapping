# Name: Cumulative effects 2021
# URL: 
# Description: 
# Downloaded: 
# Script run: 

# Load libraries
library(sf)
library(dplyr)
library(tmap)

bc_cef <- st_as_sf(terra::vect('C:/Users/PIVER37/Documents/gisdata/123/lrb.gdb', 'bc_cef')) %>%
    filter(CEF_DISTURB_GROUP %in% c("OGC_Geophysical", "Urban", "OGC_Infrastructure", "Agriculture_and_Clearing", "Cutblocks", "ROW", "Rail_and_Infrastructure", "Mining_and_Extraction", "Recreation", "Power")) %>%
    st_cast("MULTIPOLYGON")
st_write(bc_cef, 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data_big/lrb.gpkg', 'bc_cef_human', delete_layer=T)

bnd <- st_read('C:/Users/PIVER37/Documents/gisdata/123/fda10.gdb', 'fda') %>%
    st_union()
bc_cef2 <- st_as_sf(terra::vect('C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data_big/lrb.gpkg', 'bc_cef_human')) %>%
    st_transform(st_crs(bnd)) %>%    
    st_cast('MULTIPOLYGON') %>%    
    st_intersection(bnd) 
    
st_write(bc_cef2, 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data_big/fda10.gpkg', 'bc_cef', delete_layer=T)
