# Generate Liard River Basin (SDA 10A and 10B) geopackage
# Yukon CRS EPSG:3579
# Pierre Vernier
# 2023-07-10

library(sf)
library(dplyr)

# Input GDB and output GPKG
gdb1 <- 'C:/Users/PIVER37/Documents/gisdata/123/lrb.gdb'
gdb2 <- 'C:/Users/PIVER37/Documents/gisdata/123/fda10.gdb'
gpkg <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/data_big/fda10.gpkg'
gpkg1 <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/www/fda10.gpkg'
gpkg1b <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/www/fda10_extra.gpkg'
gpkg2 <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_explorer/www/fda10.gpkg'
gpkg2b <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_explorer/www/fda10_extra.gpkg'

################################################################################
# Cross-boundary data
################################################################################

# Boundary and FDAs
fda <- st_read(gdb2, 'fda')
bnd <- st_union(fda)
st_write(bnd, gpkg, 'bnd', delete_layer=T)
st_write(fda, gpkg, 'fda', delete_layer=T)

# Extract and clip IFL 2020
ifl2020 <- st_read(gdb1, "global_ifl_2020") %>%
    st_transform(3579) %>%
    st_intersection(bnd) %>%
    st_cast("MULTIPOLYGON")
st_write(ifl2020, gpkg, "ifl_2020", delete_layer=T)

# Extract and clip IFL 2000
ifl2000 <- st_read(gdb1, "global_ifl_2000") %>%
    st_transform(3579) %>%
    st_intersection(bnd) %>%
    st_cast("MULTIPOLYGON")
st_write(ifl2000, gpkg, "ifl_2000", delete_layer=T)

# Fires
fires <- st_read(gdb1, 'fires') %>%
    st_transform(3579) %>%
    st_intersection(bnd) %>%
    st_cast("MULTIPOLYGON")
st_write(fires, gpkg, "fires", delete_layer=T)


################################################################################
# YT data
################################################################################

yt_line <- st_read('../Data/sd_disturbances_2023-07-07.gpkg', "sd_line") %>%
    st_cast("MULTILINESTRING") %>%
    select(TYPE_INDUSTRY, TYPE_DISTURBANCE) %>%
    mutate(LOCATION='YT') %>%
    rename(GEOMETRY=geom)

yt_poly <- st_read('../Data/sd_disturbances_2023-07-07.gpkg', "sd_poly") %>%
    st_cast("MULTIPOLYGON") %>%
    select(TYPE_INDUSTRY, TYPE_DISTURBANCE) %>%
    mutate(LOCATION='YT') %>%
    rename(GEOMETRY=geom)

################################################################################
# BC data
################################################################################

bc_line <- st_read(gdb1, 'bc_roads') %>%
    st_transform(3579) %>%
    mutate(TYPE_INDUSTRY='Transportation', TYPE_DISTURBANCE='Roads', LOCATION='BC') %>%
    st_cast("MULTILINESTRING") %>%
    select(TYPE_INDUSTRY, TYPE_DISTURBANCE, LOCATION) %>%
    st_intersection(bnd)

bc_mines <- st_read(gdb1, 'bc_mines') %>%
    st_transform(3579) %>%
    st_cast("MULTIPOLYGON") %>%
    mutate(TYPE_INDUSTRY='Mining', TYPE_DISTURBANCE='Mining', LOCATION='BC') %>%
    select(TYPE_INDUSTRY, TYPE_DISTURBANCE, LOCATION) %>%
    rename(GEOMETRY=Shape)
   
bc_cutblocks <- st_read(gdb1, 'bc_cutblocks') %>%
    st_transform(3579) %>%
    st_cast("MULTIPOLYGON") %>%
    mutate(TYPE_INDUSTRY='Forestry', TYPE_DISTURBANCE='Forestry', LOCATION='BC') %>%
    select(TYPE_INDUSTRY, TYPE_DISTURBANCE, LOCATION) %>%
    rename(GEOMETRY=SHAPE)

bc_poly <- bind_rows(bc_cutblocks, bc_mines) %>%
    st_intersection(bnd)

################################################################################
# Merge data
################################################################################

sd_poly <- bind_rows(yt_poly, bc_poly) %>%
    st_cast('MULTIPOLYGON')
st_write(sd_poly, gpkg, "sd_poly", delete_layer=T)

sd_line <- bind_rows(yt_line, bc_line) %>%
    st_cast('MULTILINESTRING')
st_write(sd_line, gpkg, "sd_line", delete_layer=T)


################################################################################
# Copy to disturbance_mapping folder
################################################################################

st_write(bnd, gpkg1, 'bnd', delete_layer=T)
st_write(fda, gpkg1, 'fda', delete_layer=T)
st_write(sd_line, gpkg1, 'sd_line', delete_layer=T)
st_write(sd_poly, gpkg1, 'sd_poly', delete_layer=T)

st_write(fires, gpkg1b, 'fires', delete_layer=T)
st_write(ifl2000, gpkg1b, 'ifl_2000', delete_layer=T)
st_write(ifl2020, gpkg1b, 'ifl_2020', delete_layer=T)

################################################################################
# Copy to disturbance_explorer folder
################################################################################

st_write(bnd, gpkg2, 'bnd', delete_layer=T)
st_write(fda, gpkg2, 'fda', delete_layer=T)
st_write(sd_line, gpkg2, 'sd_line', delete_layer=T)
st_write(sd_poly, gpkg2, 'sd_poly', delete_layer=T)

st_write(fires, gpkg2b, 'fires', delete_layer=T)
st_write(ifl2000, gpkg2b, 'ifl_2000', delete_layer=T)
st_write(ifl2020, gpkg2b, 'ifl_2020', delete_layer=T)
