# DO NOT RUN THIS SCRIPT ANYMORE UNTIL LRH &FH PROJECT AREAS ARE CODED!
# Merge BP mapping projects
# Should we bother with REF_ID? Yes, to join with "aging" work
# Make sure FDA10AB are the first REF_IDs for the join
# Author: Pierre Vernier
# Revised: 2025-02-25
# Last run: 2025-02-25

library(sf)
library(tidyverse)

out <- '../Data/projects/bp_disturbances.gpkg'

fda10ab_line <- st_read('../Data/projects/fda_10ab.gpkg', 'sd_line')
fda10aa1_line <- st_read('../Data/projects/fda_10aa_001_yt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10aa2_line <- st_read('../Data/projects/fda_10aa_002_yt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10ab_line <- st_read('../Data/projects/fda_10ab.gpkg', 'sd_line')
fda10ad_line <- st_read('../Data/projects/fda_10ad_yt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10bc_line <- st_read('../Data/projects/fda_10bc_yt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
tu_ball_line <- st_read('../Data/projects/ipca_tu_ball_yt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
tu_cho_line <- st_read('../Data/projects/ipca_tu_cho_nt.gpkg', 'sd_line') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
line <- rbind(fda10ab_line, fda10aa1_line, fda10aa2_line, fda10ad_line,
  fda10bc_line, tu_ball_line, tu_cho_line)
line <- mutate(line, REF_ID = paste0('bp',1:nrow(line)))

fda10ab_poly <- st_read('../Data/projects/fda_10ab.gpkg', 'sd_poly')
fda10aa1_poly <- st_read('../Data/projects/fda_10aa_001_yt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10aa2_poly <- st_read('../Data/projects/fda_10aa_002_yt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10ad_poly <- st_read('../Data/projects/fda_10ad_yt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
fda10bc_poly <- st_read('../Data/projects/fda_10bc_yt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
tu_ball_poly <- st_read('../Data/projects/ipca_tu_ball_yt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
tu_cho_poly <- st_read('../Data/projects/ipca_tu_cho_nt.gpkg', 'sd_poly') |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10))
poly <- rbind(fda10ab_poly, fda10aa1_poly, fda10aa2_poly, fda10ad_poly,
  fda10bc_poly, tu_ball_poly, tu_cho_poly)
poly <- mutate(poly, REF_ID = paste0('bp',1:nrow(poly)))

st_write(line, out, 'sd_line', delete_layer=T)
st_write(poly, out, 'sd_poly', delete_layer=T)
st_layers(out)
