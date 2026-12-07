library(sf)
library(tidyverse)
library(terra)
library(mapview)

#gpkg <- "D:/disturbance/data/disturbances.gpkg"
gpkg <- "D:/disturbance/data/jurisdictions/bp_disturbances.gpkg"
csv_out <- "D:/disturbance/code/fix_overlaps/bp_disturbances.csv"

layers2 <- tribble(
  ~Jurisdiction, ~Feature_type, ~layer_name,
  "YG", "Linear", "yg_linear_disturbances",
  "YG", "Areal",  "yg_areal_disturbances",
  "BP", "Linear", "bp_linear_disturbances",
  "BP", "Areal",  "bp_areal_disturbances",
  "BC", "Linear", "bc_linear_disturbances",
  "BC", "Areal",  "bc_areal_disturbances"
)

layers <- tribble(
  ~Jurisdiction, ~Feature_type, ~layer_name,
  "BP", "Linear", "bp_line",
  "BP", "Areal",  "bp_poly",
)

# Repair geometries so overlap predicates don't fail on invalid inputs, then
# flag features that spatially overlap another feature in the same layer,
# either as an exact duplicate (st_equals) or a partial spatial overlap that
# shares area/length with another feature (st_overlaps). Flagged features are
# grouped into connected clusters of mutually overlapping features and every
# feature of the layer gets two fields:
#   overlap_id   - shared integer id for each cluster (NA when not flagged)
#   overlap_type - "Exact" when every cluster member is the same geometry,
#                  "Partial" otherwise (NA when not flagged)
add_overlap_fields <- function(x) {
  x <- st_make_valid(x)
  n <- nrow(x)

  overlaps <- st_overlaps(x)
  equals   <- st_equals(x)

  is_flagged <- lengths(overlaps) > 0 | lengths(equals) > 1 # equals incl. self

  # Undirected adjacency: two features are linked when they exactly match or
  # partially overlap. Both relations are symmetric, so every neighbour of a
  # flagged feature is itself flagged.
  adj <- map(seq_len(n), ~ union(overlaps[[.x]], setdiff(equals[[.x]], .x)))

  # Label each connected cluster of flagged features with a shared id by
  # walking the adjacency graph (breadth-first) from each unvisited feature.
  overlap_id <- rep(NA_integer_, n)
  next_id <- 0L
  for (i in seq_len(n)) {
    if (!is_flagged[i] || !is.na(overlap_id[i])) next
    next_id <- next_id + 1L
    queue <- i
    while (length(queue) > 0) {
      node <- queue[1]
      queue <- queue[-1]
      if (!is.na(overlap_id[node])) next
      overlap_id[node] <- next_id
      nb <- adj[[node]]
      queue <- c(queue, nb[is.na(overlap_id[nb])])
    }
  }

  # A cluster is "Exact" when every member is st_equals to every other member
  # of the cluster (i.e. they are all the same geometry).
  overlap_type <- rep(NA_character_, n)
  for (g in unique(na.omit(overlap_id))) {
    idx <- which(overlap_id == g)
    all_equal <- all(map_lgl(equals[idx], ~ setequal(.x, idx)))
    overlap_type[idx] <- if (all_equal) "Exact" else "Partial"
  }

  x$overlap_id   <- overlap_id
  x$overlap_type <- overlap_type
  x
}

# Resolve the overlaps that are safe to merge. Within each overlap cluster,
# features that share TYPE_INDUSTRY *and* TYPE_DISTURBANCE are dissolved into a
# single feature with st_union() - this collapses exact duplicates and merges
# partial overlaps so their shared area/length is only counted once (the union
# also drops the doubled portion of collinear lines). Overlaps between
# features of different type are left alone. Non-spatial attributes are taken
# from the first feature of each merged set. overlap_id / overlap_type are
# then recomputed on the cleaned layer so any overlap that still remains
# stays flagged.
fix_overlaps <- function(x) {
  miss <- setdiff(c("TYPE_INDUSTRY", "TYPE_DISTURBANCE"), names(x))
  if (length(miss) > 0) {
    stop("Layer is missing column(s): ", paste(miss, collapse = ", "))
  }

  # merge key: same cluster + same industry + same disturbance type
  merge_key <- paste(x$overlap_id, x$TYPE_INDUSTRY, x$TYPE_DISTURBANCE,
                     sep = "\u001f")
  merge_key[is.na(x$overlap_id)] <- NA_character_

  key_counts <- table(merge_key)
  mergeable  <- merge_key %in% names(key_counts)[key_counts > 1]

  if (any(mergeable)) {
    sets <- split(which(mergeable), merge_key[mergeable])
    dissolved <- lapply(sets, function(idx) {
      sub <- x[idx, ]
      out <- sub[1, ]
      st_geometry(out) <- st_union(st_geometry(sub))
      out
    })
    result <- rbind(x[!mergeable, ], do.call(rbind, dissolved))
  } else {
    result <- x
  }

  # Dissolving can turn a POLYGON into a MULTIPOLYGON (or a LINESTRING into a
  # MULTILINESTRING); promote the whole column to the multi type so the mix
  # writes cleanly to GeoPackage.
  gt <- as.character(st_geometry_type(result))
  if (all(gt %in% c("LINESTRING", "MULTILINESTRING"))) {
    st_geometry(result) <- st_cast(st_geometry(result), "MULTILINESTRING")
  } else if (all(gt %in% c("POLYGON", "MULTIPOLYGON"))) {
    st_geometry(result) <- st_cast(st_geometry(result), "MULTIPOLYGON")
  }

  result$overlap_id   <- NULL
  result$overlap_type <- NULL
  add_overlap_fields(result)
}

# Count the features / clusters still flagged in a layer.
issue_counts <- function(x) {
  tibble(
    Exact    = sum(x$overlap_type == "Exact",   na.rm = TRUE),
    Partial  = sum(x$overlap_type == "Partial", na.rm = TRUE),
    Features = sum(!is.na(x$overlap_id)),
    Groups   = n_distinct(na.omit(x$overlap_id))
  )
}

# Read every layer once and add the overlap fields (state before any fix).
disturbances <- layers$layer_name %>%
  set_names() %>%
  map(~ add_overlap_fields(st_read(gpkg, .x, quiet = TRUE)))

# --- 1. cleaned layers (in memory only) ----------------------------------
# Full layers with same-type exact/partial overlaps dissolved. overlap_id /
# overlap_type are kept so the remaining (different-type) overlaps can still
# be found.
disturbances_clean <- map(disturbances, fix_overlaps)

# flagged features (pre-fix) and cleaned layers (post-fix) as individual
# objects for quick inspection, e.g. mapview(bp_areal_disturbances_fixed)
list2env(set_names(map(disturbances, ~ .x[!is.na(.x$overlap_id), ]),
                   ~ paste0(.x, "_overlaps")), envir = .GlobalEnv)
list2env(set_names(disturbances_clean, ~ paste0(.x, "_fixed")),
         envir = .GlobalEnv)

# --- 2. summary: issues before the fix vs. issues that remain -------------
overlap_summary <- layers %>%
  select(-layer_name) %>%
  bind_cols(
    map_dfr(disturbances, issue_counts) %>%
      rename_with(~ paste0(.x, "_before")),
    map_dfr(disturbances_clean, issue_counts) %>%
      rename_with(~ paste0(.x, "_remaining"))
  )

# Transpose: one row per metric, one column per jurisdiction/feature-type layer.
overlap_summary_t <- overlap_summary %>%
  mutate(Layer = paste(Jurisdiction, Feature_type, sep = "_"), .keep = "unused") %>%
  pivot_longer(-Layer, names_to = "Metric") %>%
  pivot_wider(names_from = Layer, values_from = value)

write_csv(overlap_summary_t, csv_out)
message("Overlap summary written to ", csv_out)
