# Create n x n grids within each NTS grid (Canada version)
# Pierre Vernier
# 2023-06-28

library(sf)
library(dplyr)

folder <- 'C:/Users/PIVER37/Documents/gisdata/123/'
nts <- st_read(paste0(folder, 'lrb.gdb'), 'nts_50k', quiet=T)

# Create nested grids
nts_xy <- st_transform(nts, 4326) # project to latlong
for (nx in c(3,9)) { # number of nested grids e.g., 10 x 10
    lst <- list()
    for(i in nts_xy$NTS_SNRC){
      nts_i <- nts_xy[nts$NTS_SNRC == i,] # subset nts
      grd_i_sfc <- st_make_grid(nts_i, n = nx) # make smaller grids nested in nts
      grd_i <- st_sf(nts = i, geometry = grd_i_sfc) # convert geometries to sf object
      lst <- append(lst, list(grd_i))
    }
    grid_lst <- do.call(rbind, lst) # merge back
    grid_prj <- st_transform(grid_lst, st_crs(nts)) # project back to original CRS
    grid <- mutate(grid_prj, area_m2=st_area(grid_prj), status=0)
    st_write(grid, paste0(folder,'lrb.gpkg'), paste0('nts_50k_',nx,'x',nx), delete_layer=TRUE)
}
