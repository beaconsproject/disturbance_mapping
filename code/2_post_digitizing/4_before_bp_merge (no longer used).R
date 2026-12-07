# Add unique REF_ID to each project and ensure IMAGE_DATE is consistent
# Only run one time! UPDATE (2026-11-10): now incorporated in individual projects
# 2026-09-24

library(sf)
library(mapview)
library(tidyverse)

# FDAs and IPCAs lines
fda10aa1_line <- st_read("../Data/projects_tmp/fda_10aa_001_yt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10aa1_",REF_ID))
st_write(fda10aa1_line, "../Data/projects/fda_10aa_001_yt.gpkg", "sd_line", delete_layer=TRUE)
fda10aa2_line <- st_read("../Data/projects_tmp/fda_10aa_002_yt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10aa2_",REF_ID))
st_write(fda10aa2_line, "../Data/projects/fda_10aa_002_yt.gpkg", "sd_line", delete_layer=TRUE)
fda10ab_line <- st_read("../Data/projects_tmp/fda_10ab.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10ab_",REF_ID))
st_write(fda10ab_line, "../Data/projects/fda_10ab.gpkg", "sd_line", delete_layer=TRUE)
fda10ad_line <- st_read("../Data/projects_tmp/fda_10ad_yt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10ad_",REF_ID))
st_write(fda10ad_line, "../Data/projects/fda_10ad_yt.gpkg", "sd_line", delete_layer=TRUE)
fda10bc_line <- st_read("../Data/projects_tmp/fda_10bc_yt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10bc_",REF_ID))
st_write(fda10bc_line, "../Data/projects/fda_10bc_yt.gpkg", "sd_line", delete_layer=TRUE)
tu_ball_line <- st_read("../Data/projects_tmp/ipca_tu_ball_yt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tuball_",REF_ID))
st_write(tu_ball_line, "../Data/projects/ipca_tu_ball_yt.gpkg", "sd_line", delete_layer=TRUE)
tu_cho_line <- st_read("../Data/projects_tmp/ipca_tu_cho_nt.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tucho_",REF_ID))
st_write(tu_cho_line, "../Data/projects/ipca_tu_cho_nt.gpkg", "sd_line", delete_layer=TRUE)

# FDAs and IPCAs polygons
fda10aa1_poly <- st_read("../Data/projects_tmp/fda_10aa_001_yt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10aa1_",REF_ID))
st_write(fda10aa1_poly, "../Data/projects/fda_10aa_001_yt.gpkg", "sd_poly", delete_layer=TRUE)
fda10aa2_poly <- st_read("../Data/projects_tmp/fda_10aa_002_yt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10aa2_",REF_ID))
st_write(fda10aa2_poly, "../Data/projects/fda_10aa_002_yt.gpkg", "sd_poly", delete_layer=TRUE)
fda10ab_poly <- st_read("../Data/projects_tmp/fda_10ab.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10), 
         REF_ID = paste0("10ab_",REF_ID))
st_write(fda10ab_poly, "../Data/projects/fda_10ab.gpkg", "sd_poly", delete_layer=TRUE)
fda10ad_poly <- st_read("../Data/projects_tmp/fda_10ad_yt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10ad_",REF_ID))
st_write(fda10ad_poly, "../Data/projects/fda_10ad_yt.gpkg", "sd_poly", delete_layer=TRUE)
fda10bc_poly <- st_read("../Data/projects_tmp/fda_10bc_yt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("10bc_",REF_ID))
st_write(fda10bc_poly, "../Data/projects/fda_10bc_yt.gpkg", "sd_poly", delete_layer=TRUE)
tu_ball_poly <- st_read("../Data/projects_tmp/ipca_tu_ball_yt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tuball_",REF_ID))
st_write(tu_ball_poly, "../Data/projects/ipca_tu_ball_yt.gpkg", "sd_poly", delete_layer=TRUE)
tu_cho_poly <- st_read("../Data/projects_tmp/ipca_tu_cho_nt.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("tucho_",REF_ID))
st_write(tu_cho_poly, "../Data/projects/ipca_tu_cho_nt.gpkg", "sd_poly", delete_layer=TRUE)

# Little Rancheria (MISSING ALL ATTRIBUTES EXCEPT "TYPE_*")
lrh_bnd <- st_read("../Data/projects_tmp/little_rancheria.gpkg", "boundary")
lrh_line <- st_read("../Data/projects_tmp/little_rancheria.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("lrh_",row_number()))
lrh_poly <- st_read("../Data/projects_tmp/little_rancheria.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("lrh_",row_number()))
st_write(lrh_line, "../Data/projects/little_rancheria.gpkg", "sd_line", delete_layer=TRUE)
st_write(lrh_poly, "../Data/projects/little_rancheria.gpkg", "sd_poly", delete_layer=TRUE)

# Finlayson
fh_bnd <- st_read("../Data/projects_tmp/finlayson.gpkg", "boundary") |>
  select()
fh_line <- st_read("../Data/projects_tmp/finlayson.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("fh_",row_number()))
fh_poly <- st_read("../Data/projects_tmp/finlayson.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("fh_",row_number()))
st_write(fh_line, "../Data/projects/finlayson.gpkg", "sd_line", delete_layer=TRUE)
st_write(fh_poly, "../Data/projects/finlayson.gpkg", "sd_poly", delete_layer=TRUE)

# Clear Creek
cch_bnd <- st_read("../Data/projects_tmp/clear_creek.gpkg", "boundary") |>
  select()
cch_line <- st_read("../Data/projects_tmp/clear_creek.gpkg", "sd_line") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("cch_",row_number()))
cch_poly <- st_read("../Data/projects_tmp/clear_creek.gpkg", "sd_poly") |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("cch_",row_number()))
st_write(cch_line, "../Data/projects/clear_creek.gpkg", "sd_line", delete_layer=TRUE)
st_write(cch_poly, "../Data/projects/clear_creek.gpkg", "sd_poly", delete_layer=TRUE)

# Klaza
kh_bnd <- st_read("../Data/projects_tmp/klaza.gpkg", "boundary") |>
  select()
kh_line <- st_read("../Data/projects_tmp/klaza.gpkg", "sd_line") |>
  mutate(SCALE_CAPTURED=as.numeric(SCALE_CAPTURED)) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("kh_",row_number()))
kh_poly <- st_read("../Data/projects_tmp/klaza.gpkg", "sd_poly") |>
  mutate(SCALE_CAPTURED=as.numeric(SCALE_CAPTURED)) |>
  mutate(IMAGE_DATE = substr(as.character(IMAGE_DATE),1,10),
         REF_ID = paste0("kh_",row_number()))
st_write(kh_line, "../Data/projects/klaza.gpkg", "sd_line", delete_layer=TRUE)
st_write(kh_poly, "../Data/projects/klaza.gpkg", "sd_poly", delete_layer=TRUE)

