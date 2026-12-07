# FDA 10AD (digitized by Mary McMillan in March 2023)
# Drop "Retired" YG features, drop BP sample feature, add unique IDs (REF_ID), merge with YG data
# Pierre Vernier
# 2023-07-07

library(sf)
library(dplyr)

dp <- '../Projects/FDA_10AD/Data_package.gpkg' # input data package
mm <- '../Projects/FDA_10AD_MM/Data_package.gpkg' # Mary's modified data package
out <- '2_post_digitizing/data/fda_10ad.gpkg' # output data package

# Create output geopackage with boundary
bnd <- st_read(dp, 'Boundary')
st_write(bnd, out, 'bnd', delete_dsn=T)


# LINEAR FEATURES

# Drop TYPE_DISTURBANCE_RETIRED and TYPE_INDUSTRY_RETIRED (19 features retired)
yg_line <- st_read(mm, 'YG_Line', quiet=T) %>%
    st_intersection(bnd) %>%
    mutate(FDA=NULL, Shape_Length.1=NULL, Shape_Area=NULL) %>%
    st_cast('MULTILINESTRING')
st_write(yg_line, out, 'YG_Line', delete_layer=T)
yg_line <- yg_line %>%
    filter(is.na(TYPE_DISTURBANCE_RETIRED) & is.na(TYPE_INDUSTRY_RETIRED)) %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL, TYPE_INDUSTRY_RETIRED=NULL)

# Mary: Calculate Shape_Length; drop if REF_ID==NRN322; add REF_ID values
bp_line_mm <- st_read(mm, 'BP_Line', quiet=T)
bp_line_mm <- bp_line_mm %>%
    mutate(Shape_Length=st_length(bp_line_mm)) %>%
    filter(!REF_ID %in% 'NRN322') %>%
    mutate(REF_ID = paste0('L10AD',1:(nrow(bp_line_mm)-1)))
st_write(bp_line_mm, out, 'BP_Line', delete_layer=T)

# Merge BP and YG features
sd_line <- select(bp_line_mm, names(yg_line)) %>%
    rbind(yg_line)
st_write(sd_line, out, 'SD_Line', delete_layer=T)


## AREAL FEATURES

# Drop TYPE_DISTURBANCE_RETIRED (1 feature retired)
yg_poly <- st_read(mm, 'YG_poly', quiet=T) %>%
    st_intersection(bnd) %>%
    mutate(FDA=NULL, Shape_Length.1=NULL, Shape_Area.1=NULL)
st_write(yg_poly, out, 'YG_Poly', delete_layer=T)
yg_poly <- yg_poly %>%
    filter(is.na(TYPE_DISTURBANCE_RETIRED)) %>%
    mutate(TYPE_DISTURBANCE_RETIRED=NULL)

# Mary: Calculate Shape_Length and Shape_Area; drop if REF_ID==P11854; add REF_ID values
bp_poly_mm <- st_read(mm, 'BP_poly', quiet=T)
bp_poly_mm <- bp_poly_mm %>%
    mutate(Shape_Length=st_length(bp_poly_mm), Shape_Area=st_area(bp_poly_mm)) %>%
    filter(!REF_ID %in% 'P11854') %>%
    mutate(REF_ID = paste0('P10AD',1:(nrow(bp_poly_mm)-1)))
st_write(bp_poly_mm, out, 'BP_poly', delete_layer=T)

# Merge BP and YG features
sd_poly <- select(bp_poly_mm, names(yg_poly)) %>%
    rbind(yg_poly)
st_write(sd_poly, out, 'SD_poly', delete_layer=T)
