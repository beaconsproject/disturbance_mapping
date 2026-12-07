# Merge BP mapping projects
# Should we bother with REF_ID? Yes, to join with "aging" work
# Make sure FDA10AB are the first REF_IDs for the join
# Author: Pierre Vernier
# Revised: 2026-11-10

library(sf)
library(mapview)
library(tidyverse)
source("R/fix_duplicates.R")

out1 <- "../Data/jurisdictions/bp_disturbances_with_retired.gpkg"
out2 <- "../Data/jurisdictions/bp_disturbances.gpkg"

fda10aa1_line <- st_read("../Data/projects/fda_10aa_001_yt.gpkg", "sd_line")
fda10aa2_line <- st_read("../Data/projects/fda_10aa_002_yt.gpkg", "sd_line")
fda10ab_line <- st_read("../Data/projects/fda_10ab.gpkg", "sd_line")
fda10ad_line <- st_read("../Data/projects/fda_10ad_yt.gpkg", "sd_line")
fda10bc_line <- st_read("../Data/projects/fda_10bc_yt.gpkg", "sd_line")
tu_ball_line <- st_read("../Data/projects/ipca_tu_ball_yt.gpkg", "sd_line")
tu_cho_line <- st_read("../Data/projects/ipca_tu_cho_nt.gpkg", "sd_line")
line <- rbind(fda10ab_line, fda10aa1_line, fda10aa2_line, fda10ad_line,
  fda10bc_line, tu_ball_line, tu_cho_line)

fda10aa1_poly <- st_read("../Data/projects/fda_10aa_001_yt.gpkg", "sd_poly")
fda10aa2_poly <- st_read("../Data/projects/fda_10aa_002_yt.gpkg", "sd_poly")
fda10ab_poly <- st_read("../Data/projects/fda_10ab.gpkg", "sd_poly")
fda10ad_poly <- st_read("../Data/projects/fda_10ad_yt.gpkg", "sd_poly")
fda10bc_poly <- st_read("../Data/projects/fda_10bc_yt.gpkg", "sd_poly")
tu_ball_poly <- st_read("../Data/projects/ipca_tu_ball_yt.gpkg", "sd_poly")
tu_cho_poly <- st_read("../Data/projects/ipca_tu_cho_nt.gpkg", "sd_poly")
poly <- rbind(fda10ab_poly, fda10aa1_poly, fda10aa2_poly, fda10ad_poly,
  fda10bc_poly, tu_ball_poly, tu_cho_poly)

# Little Rancheria (MISSING ALL ATTRIBUTES EXCEPT "TYPE_*")
lrh_bnd <- st_read("../Data/projects/little_rancheria.gpkg", "boundary")
lrh_line <- st_read("../Data/projects/little_rancheria.gpkg", "sd_line")
lrh_poly <- st_read("../Data/projects/little_rancheria.gpkg", "sd_poly")
line2 <- line |>
  st_difference(lrh_bnd) |>
  bind_rows(lrh_line)
poly2 <- poly |>
  st_difference(lrh_bnd) |>
  bind_rows(lrh_poly) |> 
  st_collection_extract("POLYGON") # this fixes the one "geometrycollection" item

# Finlayson
fh_bnd <- st_read("../Data/projects/finlayson.gpkg", "boundary") |> select()
fh_line <- st_read("../Data/projects/finlayson.gpkg", "sd_line")
fh_poly <- st_read("../Data/projects/finlayson.gpkg", "sd_poly")
line3 <- line2 |>
  st_difference(fh_bnd) |>
  bind_rows(fh_line)
poly3 <- poly2 |>
  st_difference(fh_bnd) |>
  bind_rows(fh_poly)

# Clear Creek
cch_bnd <- st_read("../Data/projects/clear_creek.gpkg", "boundary") |> select()
cch_line <- st_read("../Data/projects/clear_creek.gpkg", "sd_line")
cch_poly <- st_read("../Data/projects/clear_creek.gpkg", "sd_poly")
line4 <- line3 |>
  bind_rows(cch_line)
poly4 <- poly3 |>
  bind_rows(cch_poly)

# Klaza
kh_bnd <- st_read("../Data/projects/klaza.gpkg", "boundary") |> select()
kh_line <- st_read("../Data/projects/klaza.gpkg", "sd_line") |>
  mutate(SCALE_CAPTURED=as.numeric(SCALE_CAPTURED))
kh_poly <- st_read("../Data/projects/klaza.gpkg", "sd_poly") |>
  mutate(SCALE_CAPTURED=as.numeric(SCALE_CAPTURED))
line5 <- line4 |>
  bind_rows(kh_line) |>
  st_cast("MULTILINESTRING")
poly5 <- poly4 |>
  bind_rows(kh_poly) |>
  st_cast("MULTIPOLYGON")

# Remove exact duplicates that are on the boundary of two projects
report_dup_groups(line5, "sd_line")
line6 <- dedupe_by_image_date(line5)
report_dup_groups(poly5, "sd_poly")
poly6 <- dedupe_by_image_date(poly5)

bp_extent <- st_read("../Data/mapping_extent.gpkg", "bp_mapping_extent")

# Include "Retired" features
st_write(bp_extent, out1, "bp_extent", delete_layer=TRUE)
st_write(line6, out1, "bp_line", delete_layer=TRUE)
st_write(poly6, out1, "bp_poly", delete_layer=TRUE)

# Keep only "Most Recent" features
line7 <- line6 |>
  filter(!DATABASE %in% c("Retired", "Historic"))
poly7 <- poly6 |>
  filter(!DATABASE %in% c("Retired", "Historic"))
st_write(bp_extent, out2, "bp_extent", delete_layer=TRUE)
st_write(line7, out2, "bp_line", delete_layer=TRUE)
st_write(poly7, out2, "bp_poly", delete_layer=TRUE)
