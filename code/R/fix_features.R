fix_linear_features <- function(x) {
  x <- x %>%
  mutate(
    TYPE_INDUSTRY = case_when(
      # BP specific
      TYPE_INDUSTRY=='Transporation' ~ 'Transportation',
      TYPE_INDUSTRY=='Mining ' ~ 'Mining',
      TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road') ~ 'Transportation',
      # YG specific
      TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road','Right of Way','Trail','Unpaved Road') ~ 'Transportation',
      TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Access Assumed' ~ 'Transportation',
      TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Pipeline' ~ 'Oil and Gas',
      TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Survey / Cutline - Quartz' ~ 'Mining',
      TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Driveway' ~ 'Rural',
      TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE=='Trail' ~ 'Transportation',
      TYPE_INDUSTRY=='Unknown' & TYPE_DISTURBANCE=='Access Road' ~ 'Transportation',
      TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE %in% c('Access Road','Access Assumed','Unpaved Road') ~ 'Transportation',
      TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE=='Survey / Cutline' ~ 'Unknown',
      TYPE_INDUSTRY=='Administration' & TYPE_DISTURBANCE=='Survey / Cutline' ~ 'Unknown',
      TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE %in% c('Access Assumed','Access Road','Trail','Unpaved Road') ~ 'Transportation',
      TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE == 'Survey / Cutline' ~ 'Unknown',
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
}

fix_areal_features <- function(x) {
  x <- x %>% 
    mutate(
      TYPE_INDUSTRY = case_when(
        # BP specific
        TYPE_INDUSTRY=='forestry' ~ 'Forestry',
        TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Clearing') ~ 'Transportation',
        TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Clearing' ~ 'Transportation',
        TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Electric Utility Corridor' ~ 'Transportation',
        TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE %in% c('Clearing','Industrial') ~ 'Urban',
        # YG specific
        TYPE_INDUSTRY=='Unknown' & TYPE_DISTURBANCE=='Building' ~ 'Urban',
        TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE %in% c('Clearing','Building') ~ 'Urban',
        TYPE_INDUSTRY=='Forestry' & TYPE_DISTURBANCE=='Pullout / Turn Area' ~ 'Transportation',
        TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE %in% c('Building','Clearing','Dam','Industrial','Pond','Recreation Area','Rural Residential','Tower') ~ 'Urban',
        TYPE_INDUSTRY=='Rural' & TYPE_DISTURBANCE %in% c('Gravel Pit / Quarry') ~ 'Unknown',
        TYPE_INDUSTRY=='Urban' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
        TYPE_INDUSTRY=='Urban' & TYPE_DISTURBANCE=='Airstrip' ~ 'Transportation',
        TYPE_INDUSTRY=='Tranportation' & TYPE_DISTURBANCE=='Clearing' ~ 'Transportation',
        TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE=='Building' ~ 'Urban',
        TYPE_INDUSTRY=='Transportation' & TYPE_DISTURBANCE %in% c('Pond','Cul-de-sac / Turn Area') ~ 'Urban',
        TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
        TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE %in% c('Airstrip','Clearing','Pullout / Turn Area','Road Cut and Fill') ~ 'Transportation',
        TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE=='Cul-de-sac / Turn Area' ~ 'Urban',
        TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
        TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE=='Camp' ~ 'Mining',
        TYPE_INDUSTRY=='Oil and Gas' & TYPE_DISTURBANCE %in% c('Clearing','Road Cut and Fill') ~ 'Transportation',
        TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Unknown' ~ 'Unknown',
        TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Clearing' ~ 'Urban',
        TYPE_INDUSTRY=='Utility' & TYPE_DISTURBANCE=='Building' ~ 'Urban',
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
        TYPE_INDUSTRY=='Mining' & TYPE_DISTURBANCE=='' ~ 'Mining', # 2024-08-22 (because of BP_poly in FDA_10AA_001_YT)
        TYPE_DISTURBANCE=='' ~ 'Unknown',
        # YG specific
        TYPE_DISTURBANCE=='Road Corridor' ~ 'Unknown',
        TYPE_DISTURBANCE=='Roadside Gravel' ~ 'Gravel Pit / Quarry',
        is.na(TYPE_DISTURBANCE) ~ 'Unknown',
        .default = TYPE_DISTURBANCE))
}