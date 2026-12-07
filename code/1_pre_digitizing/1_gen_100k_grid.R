# https://stackoverflow.com/questions/64569984/how-to-generate-10x10km-grid-cells-of-all-countries

library(sf)
library(dplyr)
library(stars)

# Create Yukon-wide 100-km2 grid
#x <- st_read('../Data/boreal_cordillera_plus.gpkg', 'bnd_buf50k')
#x <- st_read('../../../gisdata/123/yt_disturbance_mapping.gdb', 'Yukon_Planning_Regions_250k')
x <- st_read('C:/Users/PIVER37/Documents/gisdata/123/disturbances_ca.gdb', 'canada_statscan')

grid = st_as_stars(st_bbox(x), dx = 10000, dy = 10000)
grid = st_as_sf(grid) %>% st_cast('MULTIPOLYGON')
grid = grid[x, ]
grid100 = mutate(grid, id=1:nrow(grid)) %>%
    rename(status=values)
#st_write(grid100, '1_pre_digitizing/canada_grid_100k.gpkg', delete_layer=T)
st_write(grid100, '1_pre_digitizing/grids/test_grids.gpkg',' nts_method1.gpkg', delete_layer=T)


# Planet priority grids
#x <- st_read('H:/Shared drives/DC Mapping/gisdata/planet_priority_areas/beacons_study_region.shp') %>%
x <- st_read('H:/Shared drives/Disturbance Mapping/gisdata/YT/GeoYukon/Reference/NTS_Index_50k.gdb/','NTS_Index_50k') %>%
    st_transform(3579)
grid = st_as_stars(st_bbox(x), dx = 20000, dy = 20000)
grid = st_as_sf(grid) %>% st_cast('MULTIPOLYGON')
grid = grid[x, ]
grid = mutate(grid, id=1:nrow(grid), area_km2=as.numeric(st_area(grid)/1000000), values=NULL, group=1)
st_write(grid, '1_pre_digitizing/grids/test_grids.gpkg',' nts_method2.gpkg', delete_layer=T)

# Method 3
nts_xy <- st_transform(x, 4326)
lst <- list()
for(i in nts_xy$NTS_50K_ID){
    nts_i <- nts_xy[nts_xy$NTS_50K_ID == i,] # subset nts
    grd_i_sfc <- st_make_grid(nts_i, n = 9) # make smaller grids nested in nts
    grd_i <- st_sf(nts = i, geometry = grd_i_sfc) # convert geometries to sf object
    lst <- append(lst, list(grd_i))
}
full_grid <- do.call(rbind, lst)
full_grid_prj <- st_transform(full_grid, st_crs(x))
grid <- mutate(full_grid_prj, area_m2=st_area(full_grid_prj), status=0) %>%
  st_cast('MULTIPOLYGON')
#grid <- grid[bnd,]
#st_write(grid, '1_pre_digitizing/grids/test_grids.gpkg',' nts_method3.gpkg', delete_layer=T)
st_write(grid, '1_pre_digitizing/grids/test_grids_9x9.shp', delete_layer=T)
