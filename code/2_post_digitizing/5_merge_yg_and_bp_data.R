# Merge YG and BP linear and areal disturbances data
# 2026-09-24

library(sf)
library(tidyverse)

# Output name and location of data package
bp <- "../data/jurisdictions/bp_disturbances.gpkg"
yg <- "../data/jurisdictions/yg_disturbances.gpkg"
gpkg_out <- "../data/jurisdictions/yg_bp_disturbances.gpkg"

bp_extent <- st_read(bp, "bp_extent") |>
  mutate(WHO="BP")
bp_line <- st_read(bp, "bp_line")
bp_poly <- st_read(bp, "bp_poly")

yg_extent <- st_read(yg, "yg_extent") |>
  mutate(Shape_Length=NULL, Shape_Area=NULL, WHO="YG") |>
  st_cast("MULTIPOLYGON")

# bp_extent has multiple rows (one per extent tile); st_difference(x, y) with
# a multi-row y produces one output row per (x, y) PAIR rather than
# subtracting y as a whole, so it must be unioned into a single geometry
# first or every yg feature gets duplicated once per bp_extent row.
bp_extent_union <- st_union(bp_extent)

yg_line <- st_read(yg, "yg_line") |>
  st_difference(bp_extent_union) |>
  select(names(bp_line)) |>
  st_cast("MULTILINESTRING")
yg_poly <- st_read(yg, "yg_poly") |>
  st_difference(bp_extent_union) |>
  select(names(bp_poly)) |>
  st_cast("MULTIPOLYGON")

ygbp_extent <- rbind(bp_extent, yg_extent)
ygbp_line <- rbind(bp_line, yg_line)
ygbp_poly <- rbind(bp_poly, yg_poly)

st_write(ygbp_extent, gpkg_out, "yg_bp_extent", delete_layer=T)
st_write(ygbp_line, gpkg_out, "yg_bp_line", delete_layer=T)
st_write(ygbp_poly, gpkg_out, "yg_bp_poly", delete_layer=T)

# Check that all layers exist in the right projection
st_layers(gpkg_out)
