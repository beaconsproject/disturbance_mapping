library(sf)

# count_exact_overlaps() -----------------------------------------------------
#
# Reads/accepts an sf object of MULTILINESTRING or MULTIPOLYGON geometries and
# returns two counts:
#   1) n_exact_overlaps            - number of feature PAIRS whose geometries
#                                     are exactly equal (st_equals), i.e. true
#                                     geometric duplicates.
#   2) n_exact_overlaps_same_attrs - the subset of those pairs that ALSO have
#                                     identical values in every non-geometry
#                                     column (i.e. fully duplicate rows, not
#                                     just duplicate geometry).
#
# "Exact overlap" here uses the same definition as st_equals()/"Exact" in
# flag_overlapping_features.R: two geometries are exact duplicates, not
# merely touching or partially overlapping (that would be st_overlaps()).
# Pairs are counted, not features or clusters, so a group of k mutually
# identical geometries contributes choose(k, 2) pairs.
#
# Arguments:
#   x           - an sf object, OR a file path (e.g. a .gpkg) to be read with
#                 st_read(). If a path, `layer` selects which layer to read.
#   layer       - layer name, only used when `x` is a file path. Passed to
#                 st_read(). Ignored when `x` is already an sf object.
#   ignore_cols - character vector of non-geometry column names to EXCLUDE
#                 from the attribute-identity check (e.g. a unique feature
#                 ID / OBJECTID / fid column). Two exactly-overlapping
#                 features will almost always have different unique IDs, so
#                 leaving such a column in the comparison will make
#                 n_exact_overlaps_same_attributes always 0 whenever the
#                 layer carries one. Default: none excluded (all
#                 non-geometry columns are compared).
#
# Returns:
#   A list with elements n_exact_overlaps (integer) and
#   n_exact_overlaps_same_attributes (integer).
#
# Example:
#   res <- count_exact_overlaps(sf_object, ignore_cols = "OBJECTID")
#   res <- count_exact_overlaps("D:/disturbance/data/disturbances.gpkg",
#                                layer = "yg_linear_disturbances")

count_exact_overlaps <- function(x, layer = NULL, ignore_cols = NULL) {

  # Accept a file path as a convenience, otherwise expect an sf object.
  if (is.character(x)) {
    x <- if (is.null(layer)) st_read(x, quiet = TRUE) else st_read(x, layer, quiet = TRUE)
  }
  if (!inherits(x, "sf")) {
    stop("`x` must be an sf object or a path to a spatial data source.")
  }

  # Restrict to the two geometry types the function is meant for.
  geom_types <- unique(as.character(st_geometry_type(x)))
  allowed    <- c("MULTILINESTRING", "MULTIPOLYGON")
  if (!all(geom_types %in% allowed)) {
    stop("x must contain only MULTILINESTRING or MULTIPOLYGON geometries; found: ",
         paste(setdiff(geom_types, allowed), collapse = ", "))
  }

  # Repair geometries first so st_equals() doesn't fail/misbehave on invalid
  # input (mirrors the approach in flag_overlapping_features.R).
  x <- st_make_valid(x)
  n <- nrow(x)

  if (n < 2) {
    return(list(n_exact_overlaps = 0L, n_exact_overlaps_same_attributes = 0L))
  }

  equals <- st_equals(x)  # equals[[i]] includes i itself

  # Build the set of unordered pairs (i, j), i < j, that are exact
  # geometric duplicates.
  pair_list <- lapply(seq_len(n), function(i) {
    js <- equals[[i]]
    js <- js[js > i]
    if (length(js) == 0) return(NULL)
    cbind(i = i, j = js)
  })
  pairs <- do.call(rbind, pair_list)

  if (is.null(pairs)) {
    return(list(n_exact_overlaps = 0L, n_exact_overlaps_same_attributes = 0L))
  }

  n_exact_overlaps <- nrow(pairs)

  # Attribute comparison: every column except the geometry column (and any
  # caller-specified columns to ignore, e.g. a unique ID).
  attrs <- st_drop_geometry(x)
  if (!is.null(ignore_cols)) {
    attrs <- attrs[, setdiff(names(attrs), ignore_cols), drop = FALSE]
  }

  # NA-safe row comparison: identical() treats NA == NA as TRUE, so two rows
  # that are missing the same field in the same way still count as matching.
  row_identical <- function(i, j) {
    if (ncol(attrs) == 0) return(TRUE)  # no attributes to compare
    all(mapply(identical, attrs[i, ], attrs[j, ]))
  }

  same_attrs <- vapply(
    seq_len(nrow(pairs)),
    function(k) row_identical(pairs[k, "i"], pairs[k, "j"]),
    logical(1)
  )

  list(
    n_exact_overlaps = n_exact_overlaps,
    n_exact_overlaps_same_attributes = sum(same_attrs)
  )
}
