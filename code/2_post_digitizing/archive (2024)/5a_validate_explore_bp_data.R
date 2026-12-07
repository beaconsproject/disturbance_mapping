# Explore and validate BP disturbance data
# 2023-12-17

library(sf)
library(tidyverse)
library(terra)

bp_gpkg <- '2_post_digitizing/data/bp_disturbances.gpkg'

cas1_line <- read_csv('2_post_digitizing/cas_v1.csv') %>% # original
  filter(TYPE_FEATURE=='Linear')
cas2_line <- read_csv('2_post_digitizing/cas_v2.csv') %>% # revised
  filter(TYPE_FEATURE=='Linear')
cas1_poly <- read_csv('2_post_digitizing/cas_v1.csv') %>% # original
  filter(TYPE_FEATURE=='Areal')
cas2_poly <- read_csv('2_post_digitizing/cas_v2.csv') %>% # revised
  filter(TYPE_FEATURE=='Areal')

####################################################################################################
# Linear Disturbances
####################################################################################################

types1 <- unique(paste0(cas1_line$TYPE_INDUSTRY,' *** ',cas1_line$TYPE_DISTURBANCE))
industry_linear1 <- unique(cas1_line$TYPE_INDUSTRY)
disturb_linear1 <- unique(cas1_line$TYPE_DISTURBANCE)
types2 <- unique(paste0(cas2_line$TYPE_INDUSTRY,' *** ',cas2_line$TYPE_DISTURBANCE))
industry_linear2 <- unique(cas2_line$TYPE_INDUSTRY)
disturb_linear2 <- unique(cas2_line$TYPE_DISTURBANCE)

yt_line <- st_read(bp_gpkg, 'bp_line')
yt_line$TYPE <- paste0(yt_line$TYPE_INDUSTRY, ' *** ', yt_line$TYPE_DISTURBANCE)
table(yt_line$TYPE_DISTURBANCE[!yt_line$TYPE %in% types1], yt_line$TYPE_INDUSTRY[!yt_line$TYPE %in% types1])
#                            Forestry Mining Mining  Oil and Gas Rural Transporation Transportation Unknown Urban
#                                   0     50       0           0     0             0             13       5     0
#  Access Assumed                  46    158       0           0     0             0              0       0     0
#  Access Road                    316    421       0           5     0             0              0      14     0
#  Driveway                         0      0       0           0     0             0              1       0     0
#  Highway                          0      0       0           0     0             0            143       0     0
#  Laneway                          0      0       0           0     0             0              9       0     0
#  Local Road                       0      0       0           0     0             0              0       0    22
#  Mining                           0      0       0           0     0             0              0       4     0
#  Pullout / Turn Area              0      0       0           0     0             0              2       0     0
#  Survey / Cutline - Quartz        0      0       0           0     0             0              1       0     0
#  Trail                            0      0       0           0     1             0              0       0     0
#  Transportation                   0      8       0           0     0             0              0       0     0
#  Unknown                          0      0       1           0     0             0              5       0     0
#  Unknown NRN                      0      0       0           0     0             0             29       0     0
#  Unpaved Road                     0      0       0           0     0             2              0       0     0

## TYPE_INDUSTRY
table(yt_line$TYPE_INDUSTRY[!yt_line$TYPE_INDUSTRY %in% industry_linear1], yt_line$TYPE_INDUSTRY[!yt_line$TYPE_INDUSTRY %in% industry_linear1])
#                Forestry Mining  Transporation Urban
#  Forestry           362       0             0     0
#  Mining               0       1             0     0
#  Transporation        0       0             2     0
#  Urban                0       0             0    22

yt_line2 <- mutate(yt_line,
    TYPE_INDUSTRY = case_when(
    TYPE_INDUSTRY=='Transporation' ~ 'Transportation',
    TYPE_INDUSTRY=='Mining ' ~ 'Mining',
    .default = TYPE_INDUSTRY))

table(yt_line2$TYPE_INDUSTRY[!yt_line2$TYPE_INDUSTRY %in% industry_linear2], yt_line2$TYPE_INDUSTRY[!yt_line2$TYPE_INDUSTRY %in% industry_linear2])
#< table of extent 0 x 0 >

## TYPE_DISTURBANCE
# Validate and fix errors in disturbance type labels (2023-11-28)
table(yt_line$TYPE_DISTURBANCE[!yt_line$TYPE_DISTURBANCE %in% disturb_linear1], yt_line$TYPE_INDUSTRY[!yt_line$TYPE_DISTURBANCE %in% disturb_linear1])
#                      Mining Transportation Unknown
#                          50             13       5
#  Highway                  0            143       0
#  Laneway                  0              9       0
#  Mining                   0              0       4
#  Pullout / Turn Area      0              2       0
#  Transportation           8              0       0
#  Unknown NRN              0             29       0

yt_line3 <- mutate(yt_line2,
    TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE=='Unknown NRN' ~ 'Unknown',
    TYPE_DISTURBANCE=='Laneway' ~ 'Local Road', # or 'Driveway' but would required changed TYPE_INDUSTRY,
    TYPE_DISTURBANCE %in% c('Mining','Transportation','Pullout / Turn Area') ~ 'Unknown',
    TYPE_DISTURBANCE=='Highway' ~ 'Arterial Road',
    TYPE_DISTURBANCE=='' ~ 'Unknown',
    .default = TYPE_DISTURBANCE))
#table(yt_line2$TYPE_DISTURBANCE[!yt_line2$TYPE_DISTURBANCE %in% disturb_linear2], yt_line2$TYPE_INDUSTRY[!yt_line2$TYPE_DISTURBANCE %in% disturb_linear2])
table(yt_line3$TYPE_DISTURBANCE[!yt_line3$TYPE_DISTURBANCE %in% disturb_linear2], yt_line3$TYPE_DISTURBANCE[!yt_line3$TYPE_DISTURBANCE %in% disturb_linear2])
#< table of extent 0 x 0 >

# Save revised layer in bp_datasets.gpkg

####################################################################################################
# Areal Disturbances
####################################################################################################

types1 <- unique(paste0(cas1_poly$TYPE_INDUSTRY,' *** ',cas1_poly$TYPE_DISTURBANCE))
industry_areal1 <- unique(cas1_poly$TYPE_INDUSTRY)
disturb_areal1 <- unique(cas1_poly$TYPE_DISTURBANCE)
types2 <- unique(paste0(cas2_poly$TYPE_INDUSTRY,' *** ',cas2_poly$TYPE_DISTURBANCE))
industry_areal2 <- unique(cas2_poly$TYPE_INDUSTRY)
disturb_areal2 <- unique(cas2_poly$TYPE_DISTURBANCE)

yt_poly <- st_read(bp_gpkg, 'bp_poly')
yt_poly$TYPE <- paste0(yt_poly$TYPE_INDUSTRY, ' *** ', yt_poly$TYPE_DISTURBANCE)
table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE %in% types1], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE %in% types1])
#                            forestry Forestry Mining Rural Transportation Urban Utility
#                                   0        0     13     0              5     0       0
#  Building                         0        1      0     3              2     0       0
#  Clearing                         0        2     19     2              0     0       1
#  Electric Utility Corridor        0        0      0     0              0     0       1
#  Forestry                         1        0      0     0              0     0       0
#  Gravel Pit / Quarry              0        0      0     1              0     0       0
#  Gravel Pit/Quarry                0        0      0     0              2     0       0
#  Industrial                       0        0      0     3              0     0       0
#  Pullout                          0        0      0     0              1     0       0
#  Pullout / Turn Area              0        3      0     0              0     0       0
#  Quartz Mining - Signif           0        0      5     0              0     0       0
#  Rural residential                0        0      0     0              0     4       0
#  Unknown                          0        0      3     0              3    10       0
#  Unpaved Road                     0        0      0     0              1     0       0

## TYPE_INDUSTRY
table(yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_INDUSTRY %in% industry_areal1], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_INDUSTRY %in% industry_areal1])
#           forestry Utility
#  forestry        1       0
#  Utility         0       2

yt_poly2 <- mutate(yt_poly,
    TYPE_INDUSTRY = case_when(
    TYPE_INDUSTRY=='forestry' ~ 'Forestry',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Clearing' ~ 'Transportation',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Electric Utility Corridor' ~ 'Transportation',
    .default = TYPE_INDUSTRY),
    TYPE_DISTURBANCE = case_when(
    TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Electric Utility Corridor' ~ 'Unknown',
    .default = TYPE_DISTURBANCE))

table(yt_poly2$TYPE_INDUSTRY[!yt_poly2$TYPE_INDUSTRY %in% industry_areal2], yt_poly2$TYPE_INDUSTRY[!yt_poly2$TYPE_INDUSTRY %in% industry_areal2])
#< table of extent 0 x 0 >

## TYPE_DISTURBANCE
# Validate and fix errors in disturbance type labels (2023-11-28)
#cas <- read_csv('code/cas.csv')
#disturb_list <- unique(cas$TYPE_DISTURBANCE)
#table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE_DISTURBANCE %in% disturb_list], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_DISTURBANCE %in% disturb_list])
table(yt_poly2$TYPE_DISTURBANCE[!yt_poly2$TYPE_DISTURBANCE %in% disturb_areal1], yt_poly2$TYPE_INDUSTRY[!yt_poly2$TYPE_DISTURBANCE %in% disturb_areal1])
#                            Mining Transportation Urban
#                                13              5     0
#  Gravel Pit/Quarry              0              2     0
#  Pullout                        0              1     0
#  Quartz Mining - Signif         5              0     0
#  Rural residential              0              0     4
#  Unpaved Road                   0              1     0
yt_poly3 <- mutate(yt_poly2,
  TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE=='Unpaved Road' ~ 'Unknown',
    TYPE_DISTURBANCE=='Pullout' ~ 'Pullout / Turn Area',
    TYPE_DISTURBANCE=='Gravel Pit/Quarry' ~ 'Gravel Pit / Quarry',
    TYPE_DISTURBANCE=='Rural residential' ~ 'Rural Residential',
    TYPE_DISTURBANCE=='Quartz Mining - Signif' ~ 'Quartz Mining - Significant',
    TYPE_DISTURBANCE=='' ~ 'Unknown',
    .default = TYPE_DISTURBANCE))
#table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE_DISTURBANCE %in% disturb_list], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_DISTURBANCE %in% disturb_list])
table(yt_poly3$TYPE_DISTURBANCE[!yt_poly3$TYPE_DISTURBANCE %in% disturb_areal2], yt_poly3$TYPE_INDUSTRY[!yt_poly3$TYPE_DISTURBANCE %in% disturb_areal2])
#< table of extent 0 x 0 >

# Save revised layer in bp_datasets.gpkg

####################################################################################################
