# Update BP mapping extent
# PV 2024-02-05

library(sf)
library(tidyverse)
library(terra)

line <- 'sd_line' # 'sd_line'
poly <- 'sd_poly' # 'sd_poly'
#out <- '2_post_digitizing/data/bp_disturbances.gpkg'
out <- 'data/projects/bp_disturbances.gpkg'

fda10ab_line <- st_read('data/projects/fda_10ab.gpkg', line)
fda10ab_line <- mutate(fda10ab_line, REF_ID=paste0('fda10ab_',1:nrow(fda10ab_line)),
  CREATED_BY=NULL, CREATED_DATE=NULL, FEATURE_VISIBILITY=NULL, 
  DISTURBANCE_YEAR=NULL, FLAG=NULL, FLAG_YG=NULL, VHR_ASSIST=NULL, NOTES=NULL)
fda10ab_poly <- st_read('data/projects/fda_10ab.gpkg', poly) #%>%
fda10ab_poly <- mutate(fda10ab_poly, REF_ID=paste0('fda10ab_',1:nrow(fda10ab_poly)),
  CREATED_BY=NULL, CREATED_DATE=NULL, FEATURE_VISIBILITY=NULL, 
  DISTURBANCE_YEAR=NULL, FLAG=NULL, FLAG_YG=NULL, VHR_ASSIST=NULL, NOTES=NULL)

fda10ad_line <- st_read('data/projects/fda_10ad.gpkg', line)
fda10ad_line <- mutate(fda10ad_line, REF_ID=paste0('fda10ad_',1:nrow(fda10ad_line)))
fda10ad_poly <- st_read('data/projects/fda_10ad.gpkg', poly)
fda10ad_poly <- mutate(fda10ad_poly, REF_ID=paste0('fda10ad_',1:nrow(fda10ad_poly)))

fda10bc_line <- st_read('data/projects/fda_10bc.gpkg', line)
fda10bc_line <- mutate(fda10bc_line, REF_ID=paste0('fda10bc_',1:nrow(fda10bc_line)))
fda10bc_poly <- st_read('data/projects/fda_10bc.gpkg', poly)
fda10bc_poly <- mutate(fda10bc_poly, REF_ID=paste0('fda10abc_',1:nrow(fda10bc_poly)))

fda10aa_001_line <- st_read('data/projects/fda_10aa_001.gpkg', line)
fda10aa_001_line <- mutate(fda10aa_001_line, REF_ID=paste0('fda10aa001_',1:nrow(fda10aa_001_line)))
fda10aa_001_poly <- st_read('data/projects/fda_10aa_001.gpkg', poly)
fda10aa_001_poly <- mutate(fda10aa_001_poly, REF_ID=paste0('fda10aa001_',1:nrow(fda10aa_001_poly)))

fda10aa_002_line <- st_read('data/projects/fda_10aa_002.gpkg', line)
fda10aa_002_line <- mutate(fda10aa_002_line, REF_ID=paste0('fda10aa002_',1:nrow(fda10aa_002_line)))
fda10aa_002_poly <- st_read('data/projects/fda_10aa_002.gpkg', poly)
fda10aa_002_poly <- mutate(fda10aa_002_poly, REF_ID=paste0('fda10aa002_',1:nrow(fda10aa_002_poly)))

tu_cho_line <- st_read('data/projects/tu_cho_nt.gpkg', line)
tu_cho_line <- mutate(tu_cho_line, REF_ID=paste0('tucho_',1:nrow(tu_cho_line)),
  CREATED_BY=NULL, CREATED_DATE=NULL, FEATURE_VISIBILITY=NULL, 
  DISTURBANCE_YEAR=NULL, FLAG=NULL, FLAG_YG=NULL, VHR_ASSIST=NULL, NOTES=NULL)
tu_cho_poly <- st_read('data/projects/tu_cho_nt.gpkg', poly)
tu_cho_poly <- mutate(tu_cho_poly, REF_ID=paste0('tucho_',1:nrow(tu_cho_poly)),
  CREATED_BY=NULL, CREATED_DATE=NULL, FEATURE_VISIBILITY=NULL, 
  DISTURBANCE_YEAR=NULL, FLAG=NULL, FLAG_YG=NULL, VHR_ASSIST=NULL, NOTES=NULL)

bpline <- rbind(fda10ab_line, fda10ad_line, fda10bc_line, fda10aa_001_line, fda10aa_002_line, tu_cho_line) %>%
  st_cast('MULTILINESTRING')
bppoly <- rbind(fda10ab_poly, fda10ad_poly, fda10bc_poly, fda10aa_001_poly, fda10aa_002_poly, tu_cho_poly) %>%
  st_cast('MULTIPOLYGON')

st_write(bpline, out, 'bp_line', delete_layer=T)
st_write(bppoly, out, 'bp_poly', delete_layer=T)
st_layers(out)
