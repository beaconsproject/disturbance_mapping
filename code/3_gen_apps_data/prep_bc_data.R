bc_gdb <- 'C:/Users/PIVER37/Documents/gisdata/123/bc_datasets.gdb'

# BC surface disturbances
bc_line <- st_read(bc_gdb, 'Roads') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTILINESTRING') %>%
  select(CAPTURE_DATE, TRANSPORT_LINE_TYPE_CODE) %>%
  mutate(TYPE_INDUSTRY='Transportation',
    TYPE_DISTURBANCE = 'Access Road') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_write(bc_line, gpkg_out, 'bc_line', delete_layer=T)


bc_poly <- vect(bc_gdb, 'cef_2021') %>%
  st_as_sf() %>%
  st_transform(crs) %>%
  st_cast('MULTIPOLYGON') %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  select(CEF_DISTURB_GROUP_RANK) %>%
  filter(CEF_DISTURB_GROUP_RANK <= 10) %>% # keep disturbed classes
  mutate(
    TYPE_INDUSTRY = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ 'Mining',
      CEF_DISTURB_GROUP_RANK==3 ~ 'Oil and Gas',
      CEF_DISTURB_GROUP_RANK==4 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==5 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==6 ~ 'Urban',
      CEF_DISTURB_GROUP_RANK==9 ~ 'Forestry'),
    TYPE_DISTURBANCE = case_when(
      CEF_DISTURB_GROUP_RANK==1 ~ 'Mining',
      CEF_DISTURB_GROUP_RANK==3 ~ 'Well Pad',
      CEF_DISTURB_GROUP_RANK==4 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==5 ~ 'Unknown',
      CEF_DISTURB_GROUP_RANK==6 ~ 'Urban',
      CEF_DISTURB_GROUP_RANK==9 ~ 'Forestry')) %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
#st_write(bc_poly, gpkg_out, 'bc_poly', delete_layer=T)

# Global mining
bc_mines <- st_read(bc_gdb, 'mines') %>%
  st_transform(crs) %>%
  st_intersection(bnd) %>%
  st_cast('MULTIPOLYGON') %>%
  mutate(TYPE_INDUSTRY='Mining', TYPE_DISTURBANCE='Mining') %>%
  select(TYPE_INDUSTRY, TYPE_DISTURBANCE)
st_geometry(bc_mines) <- "geometry"
#st_write(bc_mines, gpkg_out, 'bc_mines_2022', delete_layer=T)
