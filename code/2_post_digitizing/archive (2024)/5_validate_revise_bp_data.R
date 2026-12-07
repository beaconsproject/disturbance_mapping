# Fix BP linear and areal disturbances data
# PV 2024-02-06

library(sf)
library(tidyverse)
library(terra)

# Location of Beacons geopackage
bp_gpkg <- 'data/projects/bp_disturbances.gpkg'

# Output name and location of data package
gpkg_out <- 'data/projects/bp_disturbances_fixed.gpkg'

nhn_yt_grid <- st_read(bp_gpkg, 'nhn_yt_grid')
st_write(nhn_yt_grid, gpkg_out, 'nhn_yt_grid', delete_layer=T)
bp_extent <- st_read(bp_gpkg, 'bp_extent')
st_write(bp_extent, gpkg_out, 'bp_extent', delete_layer=T)

################################################################################
# BP LINEAR DISTURBANCES

# Fix errors found in 5a_validate_explore_bp_data.R
bp_line <- st_read(bp_gpkg, 'bp_line') %>%
  mutate(
    TYPE_INDUSTRY = case_when(
    # BP specific
    TYPE_INDUSTRY=='Transporation' ~ 'Transportation',
    TYPE_INDUSTRY=='Mining ' ~ 'Mining',
    TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road') ~ 'Transportation',
    # YG specific
    TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road') ~ 'Transportation',
    TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE=='Access Road' ~ 'Transportation',
    TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE=='Trail' ~ 'Transportation',
    TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Survey / Cutline - Quartz' ~ 'Mining',
    TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Driveway' ~ 'Rural',
    TYPE_INDUSTRY=='Unknown' & TYPE_DISTURBANCE=='Access Road' ~ 'Transportation',
    TYPE_INDUSTRY=='Administration' & TYPE_DISTURBANCE=='Survey / Cutline' ~ 'Unknown',
    TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road','Survey / Cutline','Trail','Unpaved Road') ~ 'Transportation',
    TYPE_INDUSTRY=='Urban' & TYPE_DISTURBANCE=='Driveway' ~ 'Rural',
    TYPE_INDUSTRY=='Urban' & TYPE_DISTURBANCE %in% c('Local Road','Unpaved Road') ~ 'Transportation',
    .default = TYPE_INDUSTRY),
    TYPE_DISTURBANCE = case_when(
    # BP specific
    TYPE_DISTURBANCE=='Unknown NRN' ~ 'Unknown',
    TYPE_DISTURBANCE=='Laneway' ~ 'Local Road', # or 'Driveway' but would required changed TYPE_INDUSTRY,
    TYPE_DISTURBANCE %in% c('Mining','Transportation','Pullout / Turn Area') ~ 'Unknown',
    TYPE_DISTURBANCE=='Highway' ~ 'Arterial Road',
    TYPE_DISTURBANCE=='' ~ 'Unknown',
    # YG specific
    TYPE_DISTURBANCE %in% c('Diversion Channel','Unknown NRN') ~ 'Unknown',
    TYPE_DISTURBANCE=='Collector Road' ~ 'Local Road',
    TYPE_DISTURBANCE=='Laneway' ~ 'Local Road',
    TYPE_DISTURBANCE=='Railway' ~ 'Railway',
    TYPE_DISTURBANCE=='Highway' ~ 'Arterial Road',
    .default = TYPE_DISTURBANCE))
st_write(bp_line, gpkg_out, 'bp_line', delete_layer=T)

################################################################################
# BP AREAL DISTURBANCES

# Fix errors found in 5a_validate_explore_bp_data.R
bp_poly <- st_read(bp_gpkg, 'bp_poly') %>% 
  mutate(
    TYPE_INDUSTRY = case_when(
    # BP specific
    TYPE_INDUSTRY=='forestry' ~ 'Forestry',
    TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Clearing') ~ 'Transportation',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Clearing' ~ 'Transportation',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Electric Utility Corridor' ~ 'Transportation',
    TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE %in% c('Clearing','Industrial') ~ 'Urban',
    # YG specific
    TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE %in% c('Clearing','Building') ~ 'Unknown',
    TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE=='Pullout / Turn Area' ~ 'Transportation',
    TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE %in% c('Building','Gravel Pit / Quarry') ~ 'Unknown',
    TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Building' ~ 'Unknown',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Clearing' ~ 'Urban',
    TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Building' ~ 'Urban',
    TYPE_INDUSTRY=='Urban' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
    TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
    is.na(TYPE_INDUSTRY) & is.na(TYPE_DISTURBANCE) ~ 'Unknown',
    .default = TYPE_INDUSTRY),
    TYPE_DISTURBANCE = case_when(
    # BP specific
    TYPE_DISTURBANCE=='Electric Utility Corridor' ~ 'Unknown',
    TYPE_DISTURBANCE=='Unpaved Road' ~ 'Unknown',
    TYPE_DISTURBANCE=='Pullout' ~ 'Pullout / Turn Area',
    TYPE_DISTURBANCE=='Gravel Pit/Quarry' ~ 'Gravel Pit / Quarry',
    TYPE_DISTURBANCE=='Rural residential' ~ 'Rural Residential',
    TYPE_DISTURBANCE=='Quartz Mining - Signif' ~ 'Quartz Mining - Significant',
    TYPE_DISTURBANCE=='' ~ 'Unknown',
    # YG specific
    TYPE_DISTURBANCE=='Road Corridor' ~ 'Unknown',
    TYPE_DISTURBANCE=='Roadside Gravel' ~ 'Gravel Pit / Quarry',
    is.na(TYPE_DISTURBANCE) ~ 'Unknown',
    .default = TYPE_DISTURBANCE))
st_write(bp_poly, gpkg_out, 'bp_poly', delete_layer=T)

################################################################################
# CHECK YG LAYERS

st_layers(gpkg_out)
