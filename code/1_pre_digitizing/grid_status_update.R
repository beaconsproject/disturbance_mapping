# Merging BP data with YG data
# 2023-06-21
# PV

library(sf)
library(dplyr)
library(googlesheets4)

# Layer to update - this is the 100k grid that was intersected with FDAs and YT boundary
nhn_yt_grid <- st_read('../Data/yt_priority_areas.gdb', 'nhn_yt_grid')

# Google drive projects location
projects <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Projects/'

# Geopackages to write to
gpkg1 <- '../Data/yt_priority_areas.gpkg'
gpkg2 <- 'C:/Users/PIVER37/Documents/github/beaconsproject/disturbance_mapping/dashboard/data/yt_priority_areas.gpkg'

# UPDATE FDA 100K GRID STATUS

# Join "digitizing_status" spreadsheets to grid_100k layers and merge FDAs
fda_10aa_001_sheet <- read_sheet('14WEbqjB_3xVwuxKis1RJtjs9PfN7rkKLnOwQ8hq7qoU', sheet='FDA_10AA_001') %>%
    mutate(id=`Grid ID`) %>% 
    select(id, Done) %>%
    mutate(Done=ifelse(is.na(Done), 1, Done))
fda_10aa_001 <- filter(nhn_yt_grid, DATASETNAM=='10AA001') %>%
    left_join(fda_10aa_001_sheet) %>%
    mutate(status=ifelse(is.na(Done), status, Done), Done=NULL)
st_write(fda_10aa_001, paste0(projects, 'FDA_10AA_001/Data_package.gpkg'), 'Grid_100k_clip', delete_layer=T)

fda_10aa_002_sheet <- read_sheet('14WEbqjB_3xVwuxKis1RJtjs9PfN7rkKLnOwQ8hq7qoU', sheet='FDA_10AA_002') %>%
    mutate(id=`Grid ID`) %>% 
    select(id, Done) %>%
    mutate(Done=ifelse(is.na(Done), 1, Done))
fda_10aa_002 <- filter(nhn_yt_grid, DATASETNAM=='10AA002') %>%
    left_join(fda_10aa_002_sheet) %>%
    mutate(status=ifelse(is.na(Done), status, Done), Done=NULL)
st_write(fda_10aa_002, paste0(projects, 'FDA_10AA_002/Data_package.gpkg'), 'Grid_100k_clip', delete_layer=T)

fda_10ab <- filter(nhn_yt_grid, DATASETNAM=='10AB000')
st_write(fda_10ab, paste0(projects, 'FDA_10AB/Data_package.gpkg'), 'Grid_100k_clip', delete_layer=T)

fda_10ad_sheet <- read_sheet('14WEbqjB_3xVwuxKis1RJtjs9PfN7rkKLnOwQ8hq7qoU', sheet='FDA_10AD') %>%
    mutate(id=`Grid ID`) %>% 
    select(id, Done) %>%
    mutate(Done=ifelse(is.na(Done), 1, Done))
fda_10ad <- filter(nhn_yt_grid, DATASETNAM=='10AD000') %>%
    left_join(fda_10ad_sheet) %>%
    mutate(status=ifelse(is.na(Done), status, Done), Done=NULL)
st_write(fda_10ad, paste0(projects, 'FDA_10AD/Data_package.gpkg'), 'Grid_100_clip', delete_layer=T)

fda_10bc_sheet <- read_sheet('14WEbqjB_3xVwuxKis1RJtjs9PfN7rkKLnOwQ8hq7qoU', sheet='FDA_10BC') %>%
    mutate(id=`Grid ID`) %>% 
    select(id, Done) %>%
    mutate(Done=ifelse(is.na(Done), 1, Done))
fda_10bc <- filter(nhn_yt_grid, DATASETNAM=='10BC000') %>%
    left_join(fda_10bc_sheet) %>%
    mutate(Done=ifelse(is.na(Done), 1, Done), Done=NULL)
st_write(fda_10bc, paste0(projects, 'FDA_10BC/Data_package.gpkg'), 'Grid_100k_clip', delete_layer=T)


## MERGE UPDATED FDA 100K GRIDS AND WRITE TO GPKG

x <- rbind(fda_10aa_001, fda_10aa_002, fda_10ab, fda_10ad, fda_10bc)
st_write(x, gpkg1, 'nhn_yt_grid', delete_layer=T)
st_write(x, gpkg2, 'nhn_yt_grid', delete_layer=T)

## Convert other gdb layers to gpkg
x <- st_read('../Data/yt_priority_areas.gdb', 'nhn_yt_grid')
st_write(x, gpkg2, 'nhn_yt_grid', delete_layer=T)

x <- st_read('../Data/yt_priority_areas.gdb', 'sd_mapping_extent_2023')
st_write(x, gpkg1, 'sd_mapping_extent_2023', delete_layer=T)
st_write(x, gpkg2, 'sd_mapping_extent_2023', delete_layer=T)
