# Merge YG and BP data
# Pierre Vernier
# 2023-07-31

library(sf)
library(dplyr)

# Get YG clipped line and poly features
nhn <- st_read('../Data/yt_priority_areas.gpkg', 'nhn_yt')
yg_line <- st_read('../Data/yt_priority_areas.gpkg', 'sd_linear_features')
yg_poly <- st_read('../Data/yt_priority_areas.gpkg', 'sd_areal_features')
yg_extent <- st_read('../Data/yt_priority_areas.gpkg', 'sd_mapping_extent')
#nhn_minus_10ab <- st_read('../Data/yt_priority_areas.gpkg', 'nhn_yt_grid') %>%
#    filter(!DATASETNAM=='10AB000') %>%
#    st_union()

################################################################################
# YG DISTURBANCES
################################################################################

# Get a list of all "Retired" features from each project

# FDA 10AD Mary
yg_line_10ad_mm <- st_read('../Projects/FDA_10AD_MM/Data_package.gpkg', 'YG_Line') %>%
    filter(!is.na(TYPE_DISTURBANCE_RETIRED) | !is.na(TYPE_INDUSTRY_RETIRED)) %>%
    pull(REF_ID)
yg_poly_10ad_mm <- st_read('../Projects/FDA_10AD_MM/Data_package.gpkg', 'YG_Poly') %>%
    filter(!is.na(TYPE_DISTURBANCE_RETIRED)) %>%
    pull(REF_ID)

# FDA 10BC Hugues
yg_line_10bc_hb <- st_read('../Projects/FDA_10BC_HB/Data_package.gpkg', 'YG_Line') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)
yg_poly_10bc_hb <- st_read('../Projects/FDA_10BC_HB/Data_package.gpkg', 'YG_Poly') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)

# FDA 10BC Maegan
yg_line_10bc_me <- st_read('../Projects/FDA_10BC_ME/Data_package.gpkg', 'YG_Line') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)
yg_poly_10bc_me <- st_read('../Projects/FDA_10BC_ME/Data_package.gpkg', 'YG_Poly') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)

# FDA 10AA 001 Kim
yg_line_10aa_001_kl <- st_read('../Projects/FDA_10AA_001_KL/Data_package.gpkg', 'YG_Line') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)
yg_poly_10aa_001_kl <- st_read('../Projects/FDA_10AA_001_KL/Data_package.gpkg', 'YG_poly') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)

# FDA 10AA 002 Maegan
yg_line_me_10aa_002_me <- st_read('../Projects/FDA_10AA_002_ME/Data_package.gpkg', 'YG_Line') %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)
yg_poly_me_10aa_002_me <- st_read('../Projects/FDA_10AA_002_ME/Data_package.gpkg', 'YG_poly', quiet=T) %>%
    filter(DATABASE %in% 'Retired') %>%
    pull(REF_ID)

# FDA 10AA 002 Kim: No retired features
#yg_line_me_10aa_002_kl <- st_read('../Projects/FDA_10AA_002_KL/Data_package.gpkg', 'YG_Line') %>%
#    filter(DATABASE=='Retired') %>%
#    pull(REF_ID)
#yg_poly_me_10aa_002_kl <- st_read('../Projects/FDA_10AA_002_KL/Data_package.gpkg', 'YG_Poly') %>%
#    filter(DATABASE=='Retired') %>%
#    pull(REF_ID)

# Merge REF_IDs from all projects
yg_line_retired <- c(yg_line_10ad_mm, yg_line_10bc_hb, yg_line_10bc_me, yg_line_10aa_001_kl, yg_line_me_10aa_002_me)
yg_poly_retired <- c(yg_poly_10ad_mm, yg_poly_10bc_hb, yg_poly_10bc_me, yg_poly_10aa_001_kl, yg_poly_me_10aa_002_me)

# Drop 'Retired' features from YG layers
yg_line <- filter(yg_line, !REF_ID %in% yg_line_retired)
yg_poly <- filter(yg_poly, !REF_ID %in% yg_poly_retired)


################################################################################
# BP DISTURBANCES
################################################################################

# Merge newly digitized features
bnd_10ab <- st_read('2_post_digitizing/data/fda_10ab.gpkg', 'FDA') %>%
    st_transform(3579) %>%
    select(FDA)
bp_line_10ab <- st_read('2_post_digitizing/data/fda_10ab.gpkg', 'SD_Line') %>%
    st_intersection(bnd_10ab) %>%
    select(-FDA)
bp_line_10ad_mm <- st_read('../Projects/FDA_10AD_MM/Data_package.gpkg', 'BP_Line')
bp_line_10bc_hb <- st_read('../Projects/FDA_10BC_HB/Data_package.gpkg', 'BP_Line')
bp_line_10bc_me <- st_read('../Projects/FDA_10BC_ME/Data_package.gpkg', 'BP_Line')
bp_line_10aa_001_kl <- st_read('../Projects/FDA_10AA_001_KL/Data_package.gpkg', 'BP_Line')
bp_line_10aa_002_me <- st_read('../Projects/FDA_10AA_002_ME/Data_package.gpkg', 'BP_Line')
bp_line_10aa_002_kl <- st_read('../Projects/FDA_10AA_002_KL/Data_package.gpkg', 'BP_Line')
bp_line <- rbind(bp_line_10ab, bp_line_10ad_mm, bp_line_10bc_hb, bp_line_10bc_me,
    bp_line_10aa_001_kl, bp_line_10aa_002_me, bp_line_10aa_002_kl)    

bp_poly_10ab <- st_read('2_post_digitizing/data/fda_10ab.gpkg', 'SD_Poly') %>% 
    st_intersection(bnd_10ab) %>%
    select(-FDA)
bp_poly_10ad_mm <- st_read('../Projects/FDA_10AD_MM/Data_package.gpkg', 'BP_poly')
bp_poly_10bc_hb <- st_read('../Projects/FDA_10BC_HB/Data_package.gpkg', 'BP_Poly')
bp_poly_10bc_me <- st_read('../Projects/FDA_10BC_ME/Data_package.gpkg', 'BP_Poly')
bp_poly_10aa_001_kl <- st_read('../Projects/FDA_10AA_001_KL/Data_package.gpkg', 'BP_Poly')
bp_poly_10aa_002_me <- st_read('../Projects/FDA_10AA_002_ME/Data_package.gpkg', 'BP_Poly')
bp_poly_10aa_002_kl <- st_read('../Projects/FDA_10AA_002_KL/Data_package.gpkg', 'BP_Poly')
bp_poly <- rbind(bp_poly_10ab, bp_poly_10ad_mm, bp_poly_10bc_hb, bp_poly_10bc_me,
    bp_poly_10aa_001_kl, bp_poly_10aa_002_me, bp_poly_10aa_002_kl)

# Calculate length and area; drop "fake" features; add REF_ID values
bp_line <- bp_line %>%
    mutate(Shape_Length=st_length(bp_line)) %>%
    filter(!REF_ID %in% c('L15389','L15562','L72339','NRN322'))
bp_line <- bp_line %>%
    mutate(REF_ID = paste0('LBP',1:nrow(bp_line)))

bp_poly <- bp_poly %>%
    mutate(Shape_Length=st_length(bp_poly), Shape_Area=st_area(bp_poly)) %>%
    filter(!REF_ID %in% c('P11854','P12100','P2858','P3359'))
bp_poly <- bp_poly %>%
    mutate(REF_ID = paste0('PPB',1:nrow(bp_poly)))


################################################################################
# MERGE YG AND BP FEATURES, AND SAVE
################################################################################

sd_line <- select(bp_line, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, '../Data/sd_disturbances_2023-07-31.gpkg', 'sd_line', delete_layer=T)

sd_poly <- select(bp_poly, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, '../Data/sd_disturbances_2023-07-31.gpkg', 'sd_poly', delete_layer=T)

################################################################################
# SAVE AS INDIVIDUAL FDAs
################################################################################

#sd_line <- st_read('../Data/sd_disturbances_2023-07-31.gpkg', 'sd_line')
#sd_poly <- st_read('../Data/sd_disturbances_2023-07-31.gpkg', 'sd_poly')

# FDA 10AB
fda <- filter(nhn, FDA=='10AB')
st_write(fda, '5_validation/data/fda_10ab.gpkg', 'fda', delete_layer=T)
xl <- st_intersection(sd_line, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area"))
st_write(xl, '5_validation/data/fda_10ab.gpkg', 'sd_line', delete_layer=T)
xp <- st_intersection(sd_poly, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area.1"))
st_write(xp, '5_validation/data/fda_10ab.gpkg', 'sd_poly', delete_layer=T)

# FDA 10AD
fda <- filter(nhn, FDA=='10AD')
st_write(fda, '5_validation/data/fda_10ad.gpkg', 'fda', delete_layer=T)
xl <- st_intersection(sd_line, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area"))
st_write(xl, '5_validation/data/fda_10ad.gpkg', 'sd_line', delete_layer=T)
xp <- st_intersection(sd_poly, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area.1"))
st_write(xp, '5_validation/data/fda_10ad.gpkg', 'sd_poly', delete_layer=T)

# FDA 10BC
fda <- filter(nhn, FDA=='10BC')
st_write(fda, '5_validation/data/fda_10bc.gpkg', 'fda', delete_layer=T)
xl <- st_intersection(sd_line, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area"))
st_write(xl, '5_validation/data/fda_10bc.gpkg', 'sd_line', delete_layer=T)
xp <- st_intersection(sd_poly, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area.1"))
st_write(xp, '5_validation/data/fda_10bc.gpkg', 'sd_poly', delete_layer=T)

# FDA 10AA
fda <- filter(nhn, FDA=='10AA')
st_write(fda, '5_validation/data/fda_10aa.gpkg', 'fda', delete_layer=T)
xl <- st_intersection(sd_line, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area"))
st_write(xl, '5_validation/data/fda_10aa.gpkg', 'sd_line', delete_layer=T)
xp <- st_intersection(sd_poly, fda) %>%
  select(-c(names(fda[1:17]),"Shape_Length.1","Shape_Area.1"))
st_write(xp, '5_validation/data/fda_10aa.gpkg', 'sd_poly', delete_layer=T)
