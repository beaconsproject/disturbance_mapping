# Delete sample feature, add unique IDs (REF_ID), and merge with YG data
# Pierre Vernier
# 2023-06-13

library(sf)
library(dplyr)

folder <- 'H:/Shared drives/Disturbance Mapping (digitizing)/Projects/'

####################################################################################################
# FDA 10AD
####################################################################################################

## LINEAR FEATURES

# Drop TYPE_DISTURBANCE_RETIRED and TYPE_INDUSTRY_RETIRED
yg_line <- st_read(paste0(folder, 'FDA_10AD_MM/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
    filter(is.na(TYPE_DISTURBANCE_RETIRED) & is.na(TYPE_INDUSTRY_RETIRED)) %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Mary: Calculate Shape_Length; drop if REF_ID==NRN322; add REF_ID values
bp_line_mm <- st_read(paste0(folder, 'FDA_10AD_MM/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_mm <- bp_line_mm %>%
    mutate(Shape_Length=st_length(bp_line_mm)) %>%
    filter(!REF_ID %in% 'NRN322') %>%
    mutate(REF_ID = paste0('L10AD',1:(nrow(bp_line_mm)-1)))
st_write(bp_line_mm, paste0(folder, 'FDA_10AD/Data_package.gpkg'), 'BP_Line', delete_layer=T)

# Merge BP and YG features
sd_line <- select(bp_line_mm, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, paste0(folder, 'FDA_10AD/Data_package.gpkg'), 'SD_Line', delete_layer=T)

## AREAL FEATURES

# Drop TYPE_DISTURBANCE_RETIRED
yg_poly <- st_read(paste0(folder, 'FDA_10AD_MM/Data_package.gpkg'), 'YG_poly', quiet=T) %>%
    filter(is.na(TYPE_DISTURBANCE_RETIRED)) %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL)

# Mary: Calculate Shape_Length and Shape_Area; drop if REF_ID==P11854; add REF_ID values
bp_poly_mm <- st_read(paste0(folder, 'FDA_10AD_MM/Data_package.gpkg'), 'BP_poly', quiet=T)
bp_poly_mm <- bp_poly_mm %>%
    mutate(Shape_Length=st_length(bp_poly_mm), Shape_Area=st_area(bp_poly_mm)) %>%
    filter(!REF_ID %in% 'P11854') %>%
    mutate(REF_ID = paste0('P10AD',1:(nrow(bp_poly_mm)-1)))
st_write(bp_poly_mm, paste0(folder, 'FDA_10AD/Data_package.gpkg'), 'BP_poly', delete_layer=T)

# Merge BP and YG features
sd_poly <- select(bp_poly_mm, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, paste0(folder, 'FDA_10AD/Data_package.gpkg'), 'SD_poly', delete_layer=T)

####################################################################################################
# FDA 10BC
####################################################################################################

## LINEAR FEATURES

# Hugues: Drop if DATABASE=='Retired'
yg_line_hb <- st_read(paste0(folder, 'FDA_10BC_HB/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL)

# Maegan: Drop if DATABASE=='Retired'
yg_line_me <- st_read(paste0(folder, 'FDA_10BC_ME/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
    filter(DATABASE=='Retired') %>%
    pull(REF_ID)

# Drop Meagan 'Retired' features from Hugues version of YG features
yg_line <- filter(yg_line_hb, !REF_ID %in% yg_line_me)

# Hugues: Calculate Shape_Length; drop if REF_ID==L72339; add REF_ID values
bp_line_hb <- st_read(paste0(folder, 'FDA_10BC_HB/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_hb <- bp_line_hb %>%
    mutate(Shape_Length=st_length(bp_line_hb)) %>%
    filter(!REF_ID %in% 'L72339') %>%
    mutate(REF_ID = paste0('L10AD',1:(nrow(bp_line_hb)-1)))

# Maegan: Calculate Shape_Length; drop if REF_ID==L72339; add REF_ID values
bp_line_me <- st_read(paste0(folder, 'FDA_10BC_ME/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_me <- bp_line_me %>%
    mutate(Shape_Length=st_length(bp_line_me)) %>%
    filter(!REF_ID %in% 'L72339') %>%
    mutate(REF_ID = paste0('L10AD',1:(nrow(bp_line_me)-1)))

# Merge HB and ME linear features
bp_line_hb_me <- rbind(bp_line_hb, bp_line_me)
st_write(bp_line_hb_me, paste0(folder, 'FDA_10BC/Data_package.gpkg'), 'BP_Line', delete_layer=T)

# Merge BP and YG features
sd_line <- select(bp_line_hb_me, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, paste0(folder, 'FDA_10BC/Data_package.gpkg'), 'SD_Line', delete_layer=T)

## AREAL FEATURES

# Hugues: Drop if DATABASE=='Retired'
yg_poly_hb <- st_read(paste0(folder, 'FDA_10BC_HB/Data_package.gpkg'), 'YG_poly', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL)

# Maegan: Drop if DATABASE=='Retired'
yg_poly_me <- st_read(paste0(folder, 'FDA_10BC_ME/Data_package.gpkg'), 'YG_Poly', quiet=T) %>%
    filter(DATABASE=='Retired') %>%
    pull(REF_ID)

# Drop Meagan 'Retired' features from Hugues version of YG features
yg_poly <- filter(yg_poly_hb, !REF_ID %in% yg_poly_me)

# Hugues: Calculate Shape_Length and Shape_Area; drop if REF_ID==P12100; add REF_ID values
bp_poly_hb <- st_read(paste0(folder, 'FDA_10BC_HB/Data_package.gpkg'), 'BP_poly', quiet=T)
bp_poly_hb <- bp_poly_hb %>%
    mutate(Shape_Length=st_length(bp_poly_hb), Shape_Area=st_area(bp_poly_hb)) %>%
    filter(!REF_ID %in% 'P12100') %>%
    mutate(REF_ID = paste0('P10AD',1:(nrow(bp_poly_hb)-1)))

# Maegan: Calculate Shape_Length and Shape_Area; drop if REF_ID==P12100; add REF_ID values
bp_poly_me <- st_read(paste0(folder, 'FDA_10BC_ME/Data_package.gpkg'), 'BP_poly', quiet=T)
bp_poly_me <- bp_poly_me %>%
    mutate(Shape_Length=st_length(bp_poly_me), Shape_Area=st_area(bp_poly_me)) %>%
    filter(!REF_ID %in% 'P12100') %>%
    mutate(REF_ID = paste0('P10AD',1:(nrow(bp_poly_me)-1)))

# Merge HB and ME areal features
bp_poly_hb_me <- rbind(bp_poly_hb, bp_poly_me)
st_write(bp_poly_hb_me, paste0(folder, 'FDA_10BC/Data_package.gpkg'), 'BP_poly', delete_layer=T)

# Merge BP and YG features
sd_poly <- select(bp_poly_hb_me, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, paste0(folder, 'FDA_10BC/Data_package.gpkg'), 'SD_poly', delete_layer=T)

####################################################################################################
# FDA 10AA 001
####################################################################################################

## LINEAR FEATURES

# Drop TYPE_DISTURBANCE_RETIRED and TYPE_INDUSTRY_RETIRED
yg_line <- st_read(paste0(folder, 'FDA_10AA_001_KL/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Kim: Calculate Shape_Length; drop if REF_ID==L15562; add REF_ID values
bp_line_kl <- st_read(paste0(folder, 'FDA_10AA_001_KL/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_kl <- bp_line_kl %>%
    mutate(Shape_Length=st_length(bp_line_kl)) %>%
    filter(!REF_ID %in% 'L15562') %>%
    mutate(REF_ID = paste0('L10AA001',1:(nrow(bp_line_kl)-1)))
st_write(bp_line_kl, paste0(folder, 'FDA_10AA_001/Data_package.gpkg'), 'BP_Line', delete_layer=T)

# Merge BP and YG features
sd_line <- select(bp_line_kl, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, paste0(folder, 'FDA_10AA_001/Data_package.gpkg'), 'SD_Line', delete_layer=T)

## AREAL FEATURES

# Drop TYPE_DISTURBANCE_RETIRED
yg_poly <- st_read(paste0(folder, 'FDA_10AA_001_KL/Data_package.gpkg'), 'YG_poly', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Kim: Calculate Shape_Length and Shape_Area; drop if REF_ID==P3359; add REF_ID values
bp_poly_kl <- st_read(paste0(folder, 'FDA_10AA_001_KL/Data_package.gpkg'), 'BP_poly', quiet=T)
bp_poly_kl <- bp_poly_kl %>%
    mutate(Shape_Length=st_length(bp_poly_kl), Shape_Area=st_area(bp_poly_kl)) %>%
    filter(!REF_ID %in% 'P3359') %>%
    mutate(REF_ID = paste0('P10AA001',1:(nrow(bp_poly_kl)-1)))
st_write(bp_poly_kl, paste0(folder, 'FDA_10AA_001/Data_package.gpkg'), 'BP_poly', delete_layer=T)

# Merge BP and YG features
sd_poly <- select(bp_poly_kl, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, paste0(folder, 'FDA_10AA_001/Data_package.gpkg'), 'SD_poly', delete_layer=T)

####################################################################################################
# FDA 10AA 002
####################################################################################################

## LINEAR FEATURES

# Maegan: Drop if DATABASE=='Retired'
yg_line_me <- st_read(paste0(folder, 'FDA_10AA_002_ME/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Kim: Drop if DATABASE=='Retired' [NO RETIRED FEATURES]
#yg_line_kl <- st_read(paste0(folder, 'FDA_10AA_002_KL/Data_package.gpkg'), 'YG_Line', quiet=T) %>%
#    filter(DATABASE=='Retired') %>%
#    pull(REF_ID)

# Drop Meagan 'Retired' features from Kim version of YG features
#yg_line <- filter(yg_line_kl, !REF_ID %in% yg_line_me)
yg_line <- yg_line_me

# Kim: Calculate Shape_Length; drop if REF_ID==L15389; add REF_ID values
bp_line_kl <- st_read(paste0(folder, 'FDA_10AA_002_KL/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_kl <- bp_line_kl %>%
    mutate(Shape_Length=st_length(bp_line_kl)) %>%
    filter(!REF_ID %in% 'L15389') %>%
    mutate(REF_ID = paste0('L10AA002',1:(nrow(bp_line_kl)-1)))

# Maegan: Calculate Shape_Length; drop if REF_ID==L15389; add REF_ID values
bp_line_me <- st_read(paste0(folder, 'FDA_10AA_002_ME/Data_package.gpkg'), 'BP_Line', quiet=T)
bp_line_me <- bp_line_me %>%
    mutate(Shape_Length=st_length(bp_line_me)) %>%
    #filter(!REF_ID %in% 'L15389') %>% # [MAEGAN HAD ALREADY DROPPED IT]
    mutate(REF_ID = paste0('L10AA002',1:nrow(bp_line_me)))

# Merge KL and ME linear features
bp_line_kl_me <- rbind(bp_line_kl, bp_line_me)
st_write(bp_line_kl_me, paste0(folder, 'FDA_10AA_002/Data_package.gpkg'), 'BP_Line', delete_layer=T)

# Merge BP and YG features
sd_line <- select(bp_line_kl_me, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, paste0(folder, 'FDA_10AA_002/Data_package.gpkg'), 'SD_Line', delete_layer=T)

## AREAL FEATURES

# Maegan: Drop if DATABASE=='Retired'
yg_poly_me <- st_read(paste0(folder, 'FDA_10AA_002_ME/Data_package.gpkg'), 'YG_poly', quiet=T) %>%
    filter(!DATABASE %in% 'Retired') %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Kim: Drop if DATABASE=='Retired' [NO RETIRED FEATURES]
#yg_poly_kl <- st_read(paste0(folder, 'FDA_10AA_002_KL/Data_package.gpkg'), 'YG_Poly', quiet=T) %>%
#    filter(DATABASE=='Retired') %>%
#    pull(REF_ID)

# Drop Meagan 'Retired' features from Kim version of YG features
#yg_poly <- filter(yg_poly_kl, !REF_ID %in% yg_poly_me)
yg_poly <- yg_poly_me

# Kim: Calculate Shape_Length and Shape_Area; drop if REF_ID==P2858; add REF_ID values [NO FEATURES DIGITIZED]
#bp_poly_kl <- st_read(paste0(folder, 'FDA_10AA_002_KL/Data_package.gpkg'), 'BP_poly', quiet=T)
#bp_poly_kl <- bp_poly_kl %>%
#    mutate(Shape_Length=st_length(bp_poly_kl), Shape_Area=st_area(bp_poly_kl)) %>%
#    filter(!REF_ID %in% 'P2858) %>%
#    mutate(REF_ID = paste0('P10AA002',1:(nrow(bp_poly_kl)-1)))

# Maegan: Calculate Shape_Length and Shape_Area; drop if REF_ID==P2858; add REF_ID values
bp_poly_me <- st_read(paste0(folder, 'FDA_10AA_002_ME/Data_package.gpkg'), 'BP_poly', quiet=T)
bp_poly_me <- bp_poly_me %>%
    mutate(Shape_Length=st_length(bp_poly_me), Shape_Area=st_area(bp_poly_me)) %>%
    filter(!REF_ID %in% 'P2858') %>%
    mutate(REF_ID = paste0('P10AA002',1:(nrow(bp_poly_me)-1)))

# Merge KL and ME areal features
#bp_poly_kl_me <- rbind(bp_poly_kl, bp_poly_me)
bp_poly_kl_me <- bp_poly_me
st_write(bp_poly_kl_me, paste0(folder, 'FDA_10AA_002/Data_package.gpkg'), 'BP_poly', delete_layer=T)

# Merge BP and YG features
sd_poly <- select(bp_poly_kl_me, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, paste0(folder, 'FDA_10AA_002/Data_package.gpkg'), 'SD_poly', delete_layer=T)
