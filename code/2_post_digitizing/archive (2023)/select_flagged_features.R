library(sf)
library(dplyr)
library(mapview)

yg_line <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'yg_line')
yg_poly <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'yg_poly')
sd_line <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'sd_line')
sd_poly <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'sd_poly')
bp_line <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'bp_line')
bp_poly <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'bp_poly')

yg_line_retired <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'yg_line_retired')
yg_poly_retired <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'yg_poly_retired')


bp_line_flag <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'bp_line') %>%
  filter(FLAG==1)
bp_poly_flag <- st_read('2_post_digitizing/data/fda_10aa_002.gpkg', 'bp_poly') %>%
  filter(FLAG==1)

mapview(yg_line, color="red") + mapview(yg_poly, col.regions="red") + 
mapview(bp_line, color="green") + mapview(bp_poly, col.regions="green") + 
mapview(yg_line_retired, color="orange") + mapview(yg_poly_retired, col.regions="orange") + 
mapview(bp_line_flag, color="yellow") + mapview(bp_poly_flag, col.regions="yellow") + 
mapview(sd_line, color="black") + mapview(sd_poly, col.regions="black")
