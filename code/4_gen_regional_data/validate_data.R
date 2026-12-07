library(sf)
library(tidyverse)
library(terra)

cas <- read_csv('code/cas.csv')
disturb_list <- unique(paste0(cas$TYPE_INDUSTRY,' *** ',cas$TYPE_DISTURBANCE))

yt_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/yt_datasets.gdb'
yt_line <- st_read(yt_gdb, 'Surface_Disturbance_Linear_Features')
yt_line$TYPE <- paste0(yt_line$TYPE_INDUSTRY, ' *** ', yt_line$TYPE_DISTURBANCE)
table(yt_line$TYPE_DISTURBANCE[!yt_line$TYPE %in% disturb_list], yt_line$TYPE_INDUSTRY[!yt_line$TYPE %in% disturb_list])

                    Forestry Mining Oil and Gas Transportation Urban Utility
  Access Assumed          48    358           8              0     0       7
  Access Road            347   4323          11              0     0       0
  Collector Road           0      0           0            196     0       0
  Diversion Channel        0      4           0              0     0       0
  Driveway                 0      0           0              0    49       0
  Highway                  0      0           0           1634     0       0
  Laneway                  0      0           0            308     0       0
  Local Road               0      0           0              0    22       0
  Pipeline                 0      0           0              0     0       8
  Railway                  0      0           0             11     0       0
  Right of Way             0      3           0              0     0       0
  Survey / Cutline         6      0        3563              2     0       0
  Trail                   85    317           0              0     0       0
  Unknown                  0      0           0             59     0       0
  Unknown NRN              0      0           0            194     0       0
  Unpaved Road            17     14        1349              0     3       0

####################################################################################################
# Validate and fix errors in disturbance type labels (2023-11-28)
cas <- read_csv('code/cas.csv')
disturb_list <- unique(cas$TYPE_DISTURBANCE)
table(yt_line$TYPE_DISTURBANCE[!yt_line$TYPE_DISTURBANCE %in% disturb_list], yt_line$TYPE_INDUSTRY[!yt_line$TYPE_DISTURBANCE %in% disturb_list])
#                    Mining Transportation New_industry   New_disturbance
#  Collector Road         0            196 Transportation Local Road
#  Diversion Channel      4              0 Transportation Unknown
#  Highway                0           1634 Transportation Arterial Road
#  Laneway                0            308 Rural          Driveway
#  Railway                0             11 Transportation Railway
#  Unknown NRN            0            194 Transportation Unknown
yt_line2 <- mutate(yt_line,
  TYPE_INDUSTRY = case_when(
    TYPE_DISTURBANCE=='Laneway' ~ 'Rural',
    .default = TYPE_INDUSTRY),
  TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE %in% c('Diversion Channel','Unknown NRN') ~ 'Unknown',
    TYPE_DISTURBANCE=='Collector Road' ~ 'Local Road',
    TYPE_DISTURBANCE=='Laneway' ~ 'Driveway',
    TYPE_DISTURBANCE=='Highway' ~ 'Arterial Road',
    .default = TYPE_DISTURBANCE))
table(yt_line$TYPE_DISTURBANCE[!yt_line$TYPE_DISTURBANCE %in% disturb_list], yt_line$TYPE_INDUSTRY[!yt_line$TYPE_DISTURBANCE %in% disturb_list])
#< table of extent 0 x 0 >
####################################################################################################

yt_poly <- vect(yt_gdb, 'Surface_Disturbance_Areal_Features')
yt_poly$TYPE <- paste0(yt_poly$TYPE_INDUSTRY, ' *** ', yt_poly$TYPE_DISTURBANCE)
table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE %in% disturb_list], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE %in% disturb_list])

                         Forestry Mining Oil and Gas Rural Transportation Unknown Urban Utility
  Airstrip                      0     19           0     0              0       0     1       0
  Building                      1      0           0    39              6       2     0       4
  Camp                          0      0           2     0              0       0     0       0
  Clearing                      9    341           5     3              0       0     0       3
  Cul-de-sac / Turn Area        0      5           0     0             26       0     0       0
  Dam                           0      0           0     1              0       0     0       0
  Industrial                    0      0           0     5              0       0     0       0
  Pond                          0      0           0     5              1       0     0       0
  Pullout / Turn Area           4      5           0     0              0       0     0       0
  Recreation Area               0      0           0    25              0       0     0       0
  Road Corridor                 0      0           0     0              2       0     0       0
  Road Cut and Fill             0     24           1     0              0       0     0       0
  Roadside Gravel               0    137           0     0             67       0     0       0
  Rural Residential             0      0           0    49              0       0     0       0
  Tower                         0      0           0     3              0       0     0       0
  Unknown                       0      0          19     0              0       0     0       0

####################################################################################################
# Validate and fix errors in disturbance type labels (2023-11-28)
cas <- read_csv('code/cas.csv')
disturb_list <- unique(cas$TYPE_DISTURBANCE)
table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE_DISTURBANCE %in% disturb_list], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_DISTURBANCE %in% disturb_list])
#                  Mining Transportation New_name
#  Road Corridor        0              2 Unknown
#  Roadside Gravel    137             67 Gravel Pit / Quarry
yt_poly <- mutate(yt_poly,
  TYPE_DISTURBANCE = case_when(
    TYPE_DISTURBANCE=='Road Corridor' ~ 'Unknown',
    TYPE_DISTURBANCE=='Roadside Gravel' ~ 'Gravel Pit / Quarry',
    .default = TYPE_DISTURBANCE))
table(yt_poly$TYPE_DISTURBANCE[!yt_poly$TYPE_DISTURBANCE %in% disturb_list], yt_poly$TYPE_INDUSTRY[!yt_poly$TYPE_DISTURBANCE %in% disturb_list])
#< table of extent 0 x 0 >
####################################################################################################
