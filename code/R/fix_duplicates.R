# Report how many exact-duplicate geometry groups exist, and how many of
# those groups also share the same TYPE_INDUSTRY and TYPE_DISTURBANCE.
report_dup_groups <- function(x, label) {
  eq <- st_equals(x)
  seen <- rep(FALSE, nrow(x))
  n_groups <- 0
  n_same_type <- 0
  for (i in seq_len(nrow(x))) {
    if (seen[i]) next
    grp <- eq[[i]]
    seen[grp] <- TRUE
    if (length(grp) > 1) {
      n_groups <- n_groups + 1
      if (n_distinct(x$TYPE_INDUSTRY[grp]) == 1 && n_distinct(x$TYPE_DISTURBANCE[grp]) == 1) {
        n_same_type <- n_same_type + 1
      }
    }
  }
  message(label, ": ", n_groups, " duplicate group(s), of which ", n_same_type,
          " have matching TYPE_INDUSTRY and TYPE_DISTURBANCE")
}

# Drop exact-duplicate geometries, keeping the feature with the most recent
# IMAGE_DATE in each duplicate set (ties keep the first feature).
# Exactly one feature is always kept per group, even when IMAGE_DATE is NA.
dedupe_by_image_date <- function(x) {
  eq <- st_equals(x)
  keep <- rep(TRUE, nrow(x))
  seen <- rep(FALSE, nrow(x))
  for (i in seq_len(nrow(x))) {
    if (seen[i]) next
    grp <- sort(union(i, eq[[i]]))
    seen[grp] <- TRUE
    if (length(grp) > 1) {
      # order() is stable, so ties keep the first feature; NAs go last, and an
      # all-NA group still yields one index (which.max would return integer(0)
      # there, making setdiff() drop the whole group).
      best <- grp[order(x$IMAGE_DATE[grp], decreasing = TRUE, na.last = TRUE)[1]]
      keep[setdiff(grp, best)] <- FALSE
    }
  }
  x[keep, ]
}