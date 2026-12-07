library(sf)

#data_dir <- "."
data_dir <- "projects"
#data_dir <- "jurisdictions"
#data_dir <- "G:/Shared drives/Beacons data/Public/geopackage_creator"
out_file <- "METADATA.md"

gpkgs <- list.files(data_dir, pattern = "\\.gpkg$", full.names = FALSE)

old_width <- options(width = 200)
on.exit(options(old_width), add = TRUE)

sink(file.path(data_dir, out_file))

cat(sprintf("# Datasets - layers\n# %s\n\n", format(Sys.Date(), "%Y-%m-%d")))

for (f in gpkgs) {
  path <- file.path(data_dir, f)
  mod_date <- format(file.info(path)$mtime, "%Y-%m-%d")
  cat(sprintf("## %s (%s)\n\n", f, mod_date))

  layers <- capture.output(print(st_layers(path)))
  layers <- layers[!grepl("^Driver:", layers)]
  cat(layers, sep = "\n")
  cat("\n\n")
}

sink()
