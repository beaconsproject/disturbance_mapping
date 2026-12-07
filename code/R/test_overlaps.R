library(sf)
library(dplyr)
source("count_exact_overlaps.R")

gpkg_ygbp <- "D:/disturbance/data/bp_datasets.gpkg"

lines <- st_read(gpkg_ygbp, "linear_disturbances")
polys <- st_read(gpkg_ygbp, "areal_disturbances")

count_exact_overlaps(lines)
count_exact_overlaps(polys)
