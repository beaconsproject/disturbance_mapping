# Regional Disturbance Mapping

## Introduction

September 8, 2026

The Regional Disturbance Mapping project provides access to data, methods and tools to develop and validate regional-scale anthropogenic disturbance maps that can then be used to generate footprint and/or intactness maps for use in conservation and land use planning.

The main components of the website are:

- A growing list of regional and national disturbance and ancillary datasets
- A procedures manual for digitizing linear and areal surface disturbances from satellite imagery
- A detailed workflow for conducting a mapping project in a study area located in the Yukon and/or BC
- A Shiny app for validating disturbance database attributes
- Additional resources relevant to regional disturbance mapping

## Disturbance mapping manual

An important part of a mapping project is to fill gaps in the coverage of anthropogenic disturbances using high resolution remote sensing imagery. The procedures to do so were adapted from the YG Government Surface Disturbance Mapping protocol and are described in detail here:

- [Download general procedures](manuals/general_procedures.pdf)
- [Download temporal mapping manual - simplified approach](manuals/temporal_mapping_simplified.pdf)

The following links are password protected:

- [Edit General Procedures manual](https://docs.google.com/document/d/1pVEeJe09dDMEV8KVDPm5VlvCeTs8LtK8vEzI-lGqiC8/edit?tab=t.0)
- [Edit Temporal Mapping manual](https://docs.google.com/document/d/1oDJ6o4FXfsW5BCbC9TFq7ZCFeMOre9kbJpcuAXtwJgE/edit?tab=t.0)

For reference, the original Yukon Government's manuals can be viewed here:

- [Summary document](https://drive.google.com/file/d/1LUja-JRxFI0Q2jeqqi8j-X0G0QRrzGEI/view?usp=sharing)
- [Standards and guidelines](https://drive.google.com/file/d/1mwLDDqO4COUW-2n3l09A_Q9fu04yLp71/view?usp=sharing)
- [Feature interpretation key](https://drive.google.com/file/d/1SpcR-r_lQn_urERG8_CUl7oRQRJUxOri/view?usp=sharing)


## QGIS mapping template

To facilitate the creation of a project, we created a [QGIS project template](template) that includes two empty map layers for digitizing areal and linear disturbances. The layers include all of the required attributes. The project template also includes links to Yukon SPOT imagery as well as ESRI imagery to help with the digitization process.

## Disturbance datasets

A number of existing disturbance and related datasets exist in both Yukon and British Columbia. We are currently compiling a list of the most relevant datasets:

- [Disturbance datasets lists](https://docs.google.com/spreadsheets/d/1jrF-9GxjVUxCpmETts-CGrAiqsv6Wm407Qsez8uCN8k/edit#gid=506214747)

For convenience, we bundled some of those layers into downloadable datasets (please email vernier@ualberta.ca for access):

- [bp_datasets.gpkg](https://drive.google.com/file/d/1-b3v0q-zI8Wf1URShyfxVyGxtdZOYGWF/view?usp=sharing) - core datasets for use with `geopackage_creator` app. Coverage includes all of Yukon and portions of BC and NT.
- [projected.gpkg](https://drive.google.com/file/d/1elO7hPsHipDAnMMLg8xLXkrum1kKMuMa/view?usp=sharing) - quartz and placer mining claims in the Yukon
- [species.gpkg](https://drive.google.com/file/d/1-yosX3t0I4JJ8vLVit4vuUwKFhLib-Ut/view?usp=sharing) - various species ranges in the Yukon

## Shiny apps

We have developed several R/Shiny apps that can be used to assist in conducting a mapping project. They are referenced in the general procedures 

**Geopackage Creator**

- Assists users to upload a study area boundary map and create a disturbance mapping database for use in QGIS
- https://beaconsproject.shinyapps.io/geopackage_creator/

**Disturbance Validation**

- Enables users to interactively examine linear and areal surface disturbance features, validate industry and disturbance type attributes, edit values that are found to be in error, and view and fix spatial overlaps.
- https://beaconsproject.shinyapps.io/disturbance_validation/

**Disturbance Explorer**
- Allows users to upload their new disturbance data to create human footprint and/or undisturbed areas maps for their study region
- https://beaconsproject.shinyapps.io/disturbance_explorer/

## Disturbance mapping paper

We are in the process of writing a paper that describes the regional disturbance mapping workflow. We will provide a link as soon as it is available as a preprint and subsequently as a peer reviewed paper.

- [Manuscript - in prep (private)](https://docs.google.com/document/d/1odYaCYmW05E3kvzcx0dSBb5RGP6l5cOvKXGkJjK26jQ/edit?pli=1)


## Master's thesis

Maegan Elliot recently completed her thesis on the effects of anthropogenic disturbances on caribou within the Klaza and Clear Creek herds. A link to her thesis is available [here](https://ualberta.scholaris.ca/items/c2591947-7bc7-4f91-b9e1-b2f5a7f9aac8) while the disturbance data that she prepared as part of her thesis is available [here](https://drive.google.com/drive/folders/1YBxloqOukWPX2mQOD0hb30a_7vmfDlDs).

- [Learn about the temporal surface disturbance database](Readme_surface_disturbance.md)


**Temporal Surface Disturbance Database**

The temporal surface disturbance database includes the following shapefiles for the study areas for the Clear Creek and Klaza caribou herds in Yukon, Canada. 
* Clear Creek study area mapping boundary
* Clear Creek polygonal surface disturbances
* Clear Creek linear surface disturbances
* Klaza study area mapping boundary
* Klaza polygonal surface disturbances
* Klaza linear surface disturbances

The temporal aspect of the database is captured under the DISTURBANC field, where the year a feature appeared in satellite imagery from 1972 – 2021 is recorded. In some cases, there are multiple overlapping features where a disturbance changed over time. Users may choose to filter the database to a specific time period. The database can be accessed here: https://drive.google.com/drive/folders/1YBxloqOukWPX2mQOD0hb30a_7vmfDlDs 

For the complete description of the methods used and a list of industry and disturbance types, please see: 
Procedures manual: https://github.com/beaconsproject/disturbance_mapping/blob/master/manual/general_procedures.md

Master’s thesis for which the disturbance database was developed: https://ualberta.scholaris.ca/items/c2591947-7bc7-4f91-b9e1-b2f5a7f9aac8

* Related github repository for caribou location analysis: https://github.com/maeganelliott/CCCH_KCH_distribution/tree/main 

Questions: email maeganrelliott@gmail.com 

