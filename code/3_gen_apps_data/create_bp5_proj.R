# -----------------------------------------------------------------------------
# Build a GeoPackage with two layers, clipped to the "bnd" layer of bp_aoi.gpkg:
#   1) quartz_claims  - Yukon quartz claims + BC "Mineral" tenures
#   2) placer_claims  - Yukon placer claims + BC "Placer" tenures
#
# Output fields (both layers): TENURE_STATUS, EXPIRY_DATE
#   - Yukon: TENURE_STATUS and EXPIRY_DATE kept from the source data
#   - BC:    TNRSBTPDSC -> TENURE_STATUS
#            GDTDT      -> EXPIRY_DATE (year only)
# Output CRS: EPSG:3578 (NAD83 / Yukon Albers)
# -----------------------------------------------------------------------------

library(sf)

# ---- 1. Paths: edit these to match your machine ------------------------------
gisdata  <- "G:/Shared drives/gisdata"
aoi_gpkg <- "../data/bp_aoi.gpkg"          # <-- set to where bp_aoi.gpkg lives
out_gpkg <- "../data/mining_claims_bp_aoi.gpkg"

yt_dir   <- file.path(gisdata, "YT", "Mining")
bc_shp   <- file.path(gisdata, "BC", "Mining", "MTA_ACQUIRED_TENURE_SVW",
                      "MTA_ACQ_TE_polygon.shp")

# Yukon source layers. The script finds them by name in yt_dir: any .shp, .gpkg
# or .gdb whose file or layer name contains "quartz" or "placer". If it picks
# the wrong one, or finds none, set the file path (and layer name for
# gdb/gpkg) here directly, e.g.
#   yt_quartz <- list(dsn = file.path(yt_dir, "Quartz_Claims.gdb"), layer = "Quartz_Claims")
yt_quartz <- NULL
yt_placer <- NULL

target_crs <- 3578
sf_use_s2(FALSE)   # planar operations; everything is projected

# ---- 2. Helpers --------------------------------------------------------------

# Find a vector layer in a folder whose file or layer name matches a pattern
find_layer <- function(dir, pattern) {
  cands <- c(
    list.files(dir, "\\.(shp|gpkg)$", recursive = TRUE, full.names = TRUE,
               ignore.case = TRUE),
    list.dirs(dir, recursive = TRUE)[grepl("\\.gdb$", list.dirs(dir, recursive = TRUE),
                                           ignore.case = TRUE)]
  )
  hits <- list()
  for (f in cands) {
    lyrs <- tryCatch(st_layers(f)$name, error = function(e) character(0))
    for (l in lyrs) {
      if (grepl(pattern, basename(f), ignore.case = TRUE) ||
          grepl(pattern, l, ignore.case = TRUE)) {
        hits[[length(hits) + 1]] <- list(dsn = f, layer = l)
      }
    }
  }
  if (length(hits) == 0)
    stop("No layer matching '", pattern, "' found in ", dir,
         ". Set yt_quartz / yt_placer manually.")
  if (length(hits) > 1)
    message("Several layers match '", pattern, "'; using the first:\n  ",
            paste(sapply(hits, function(h) paste0(h$dsn, " [", h$layer, "]")),
                  collapse = "\n  "))
  hits[[1]]
}

# Read only features that intersect the boundary (much faster on big layers)
read_in_bnd <- function(dsn, layer = NULL, bnd) {
  lyr <- if (is.null(layer)) st_layers(dsn)$name[1] else layer
  src_crs <- st_layers(dsn)$crs[[match(lyr, st_layers(dsn)$name)]]
  wkt <- st_as_text(st_geometry(st_transform(bnd, src_crs)))
  st_read(dsn, layer = lyr, wkt_filter = wkt, quiet = TRUE)
}

# Case-insensitive column lookup (handles shapefile/gdb name differences)
col_of <- function(x, name) {
  hit <- names(x)[toupper(names(x)) == toupper(name)]
  if (length(hit) == 0)
    stop("Field '", name, "' not found. Available: ",
         paste(names(x), collapse = ", "))
  hit[1]
}

# Turn any date-like value into a 4-digit integer year
to_year <- function(v) {
  if (inherits(v, c("Date", "POSIXt"))) return(as.integer(format(v, "%Y")))
  as.integer(substr(trimws(as.character(v)), 1, 4))
}

# Standardise to TENURE_STATUS / EXPIRY_DATE / geom, reproject, clip
finish <- function(x, status_col, expiry_col, bnd) {
  x <- st_make_valid(x)
  out <- st_sf(
    TENURE_STATUS = as.character(x[[col_of(x, status_col)]]),
    EXPIRY_DATE   = to_year(x[[col_of(x, expiry_col)]]),
    geom          = st_geometry(x)
  )
  out <- st_transform(out, target_crs)
  st_agr(out) <- "constant"
  out <- st_intersection(out, bnd)
  # keep polygons only (clipping can leave slivers as lines/points)
  out <- out[st_geometry_type(out) %in% c("POLYGON", "MULTIPOLYGON",
                                          "GEOMETRYCOLLECTION"), ]
  if (any(st_geometry_type(out) == "GEOMETRYCOLLECTION"))
    out <- st_collection_extract(out, "POLYGON", warn = FALSE)
  st_cast(out, "MULTIPOLYGON", warn = FALSE)
}

# ---- 3. Boundary -------------------------------------------------------------
bnd <- st_read(aoi_gpkg, layer = "bnd", quiet = TRUE) |>
  st_make_valid() |>
  st_transform(target_crs) |>
  st_union() |>
  st_sf(geom = _)
st_agr(bnd) <- "constant"

# ---- 4. Yukon ----------------------------------------------------------------
if (is.null(yt_quartz)) yt_quartz <- find_layer(yt_dir, "quartz")
if (is.null(yt_placer)) yt_placer <- find_layer(yt_dir, "placer")

yt_q <- read_in_bnd(yt_quartz$dsn, yt_quartz$layer, bnd)
yt_p <- read_in_bnd(yt_placer$dsn, yt_placer$layer, bnd)

yt_q <- finish(yt_q, "TENURE_STATUS", "EXPIRY_DATE", bnd)
yt_p <- finish(yt_p, "TENURE_STATUS", "EXPIRY_DATE", bnd)

# ---- 5. British Columbia -----------------------------------------------------
bc <- read_in_bnd(bc_shp, NULL, bnd)
bc_type <- trimws(bc[[col_of(bc, "TNRTPDSCRP")]])

bc_q <- finish(bc[bc_type == "Mineral", ], "TNRSBTPDSC", "GDTDT", bnd)
bc_p <- finish(bc[bc_type == "Placer",  ], "TNRSBTPDSC", "GDTDT", bnd)

# ---- 6. Combine and write ----------------------------------------------------
quartz_claims <- rbind(yt_q, bc_q)
placer_claims <- rbind(yt_p, bc_p)

if (file.exists(out_gpkg)) invisible(file.remove(out_gpkg))
st_write(quartz_claims, out_gpkg, layer = "quartz_claims", quiet = TRUE)
st_write(placer_claims, out_gpkg, layer = "placer_claims", quiet = TRUE)

message(sprintf(
  "Wrote %s\n  quartz_claims: %d features (YT %d, BC %d)\n  placer_claims: %d features (YT %d, BC %d)",
  out_gpkg,
  nrow(quartz_claims), nrow(yt_q), nrow(bc_q),
  nrow(placer_claims), nrow(yt_p), nrow(bc_p)))
