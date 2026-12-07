library(sf)
library(DT)
library(dplyr)
library(markdown)
library(leaflet)
library(bslib)

# Increase upload limit
#options(shiny.maxRequestSize = 1000 * 1024^2)
options(shiny.maxRequestSize = 2 * 1024^3)  # 2 GB

# Google imagery
google <- "https://mts1.google.com/vt/lyrs=s&hl=en&src=app&x={x}&y={y}&z={z}&s=G"

# Default startup view: Yukon-wide bounding box (given in EPSG:3578 / Yukon Albers),
# converted once to lon/lat for Leaflet's fitBounds()
default_bbox <- st_bbox(c(xmin = 19075.03,    ymin = 41301.30,
                           xmax = 1336668.75, ymax = 1631797.73),
                         crs = st_crs(3578)) |>
  st_as_sfc() |>
  st_transform(4326) |>
  st_bbox()

# ==============================================================================
# OVERLAP DETECTION / FIX HELPERS  (ported from overlap_dashboard.qmd)
# ==============================================================================

# Colour key shared by the "Fix overlaps" map and its legend.
PAL <- c(
  "Exact duplicate" = "#d62728",
  "Partial overlap" = "#ff7f0e",
  "No overlap"      = "#3186cc",
  "Removed"         = "#9e9e9e"
)

# Per-feature colours for the "Use different highlight colours" option on the
# Check overlaps tab. Cycled if an Overlap_id group has more members than
# colours. The ordinal used to pick a colour is the feature's position within
# its group in the "Overlapping feature attributes" table (ascending feature
# index), so the table row and the map feature always get the same colour.
HL_PALETTE <- c(
  "#1b9e77", "#d95f02", "#7570b3", "#e7298a", "#66a61e",
  "#e6ab02", "#a6761d", "#666666", "#1f78b4", "#33a02c",
  "#fb9a99", "#6a3d9a"
)

# st_make_valid() can turn a repaired feature into a GEOMETRYCOLLECTION
# (polygon slivers mixed with stray lines/points), which leaflet cannot draw.
# Replace any such geometry with just its polygon (or line) parts, one row at
# a time so row order / count stay aligned with the uploaded layer.
planar_only <- function(x) {
  g  <- st_geometry(x)
  gt <- as.character(st_geometry_type(g))
  gc <- which(gt == "GEOMETRYCOLLECTION")
  if (!length(gc)) return(x)
  want  <- if (any(grepl("POLYGON", gt))) "POLYGON" else "LINESTRING"
  empty <- if (want == "POLYGON") st_polygon() else st_linestring()
  crs   <- st_crs(x)
  gl <- lapply(seq_along(g), function(i) {
    if (!(i %in% gc)) return(g[[i]])
    out <- tryCatch(
      suppressWarnings(st_collection_extract(st_sfc(g[[i]], crs = crs), want)),
      error = function(e) NULL
    )
    if (is.null(out) || length(out) == 0) empty else out[[1]]
  })
  st_geometry(x) <- st_sfc(gl, crs = crs)
  x
}

# Repair geometries, then classify every feature against the rest of the layer:
#   exact_sp       - spatially equal to another feature (st_equals)
#   exact_spattr   - spatially equal AND all attributes identical
#   partial_sp     - partial spatial overlap with another feature (st_overlaps)
#   partial_spattr - partial overlap AND all attributes identical
# eq / ov keep the neighbour index lists so the fix step can group features.
overlap_analysis <- function(x) {
  x <- planar_only(st_make_valid(x))
  n <- nrow(x)
  nonempty <- !st_is_empty(x)

  eq_raw <- st_equals(x)
  ov     <- lapply(st_overlaps(x), as.integer)
  eq     <- lapply(seq_len(n), function(i) as.integer(setdiff(eq_raw[[i]], i)))

  adf  <- st_drop_geometry(x)
  akey <- if (ncol(adf) > 0) {
    do.call(paste, c(lapply(adf, as.character), sep = ""))
  } else {
    rep("", n)
  }

  attr_match <- function(nb, i) length(nb) > 0 && any(akey[nb] == akey[i])

  exact_sp       <- lengths(eq) > 0 & nonempty
  partial_sp     <- lengths(ov) > 0 & nonempty
  exact_spattr   <- vapply(seq_len(n), function(i) nonempty[i] && attr_match(eq[[i]], i), logical(1))
  partial_spattr <- vapply(seq_len(n), function(i) nonempty[i] && attr_match(ov[[i]], i), logical(1))
  flagged        <- exact_sp | partial_sp

  # Connected clusters of overlapping features (exact + partial links). Each
  # cluster gets a shared group_id; group_type is "Exact" when every member
  # shares the same geometry (all pairwise st_equals), otherwise "Partial".
  adj <- lapply(seq_len(n), function(i) union(eq[[i]], ov[[i]]))
  group_id <- rep(NA_integer_, n)
  k <- 0L
  for (i in seq_len(n)) {
    if (!flagged[i] || !is.na(group_id[i])) next
    k <- k + 1L
    stack <- i
    while (length(stack)) {
      v <- stack[[1]]
      stack <- stack[-1]
      if (!is.na(group_id[v])) next
      group_id[v] <- k
      nb <- adj[[v]]
      stack <- c(stack, nb[is.na(group_id[nb])])
    }
  }
  group_type <- rep(NA_character_, n)
  for (g in seq_len(k)) {
    idx <- which(group_id == g)
    all_equal <- all(vapply(idx, function(i) setequal(c(i, eq[[i]]), idx), logical(1)))
    group_type[idx] <- if (all_equal) "Exact" else "Partial"
  }

  list(
    x    = x,
    akey = akey,
    eq   = eq,
    ov   = ov,
    exact_sp       = exact_sp,
    exact_spattr   = exact_spattr,
    partial_sp     = partial_sp,
    partial_spattr = partial_spattr,
    group_id       = group_id,
    group_type     = group_type
  )
}

# The five summary rows for one analysis (feature counts).
counts_vec <- function(a) c(
  "Total features"                          = nrow(a$x),
  "Exact duplicates (spatial only)"         = sum(a$exact_sp),
  "Exact duplicates (spatial + attributes)" = sum(a$exact_spattr),
  "Partial overlaps (spatial only)"         = sum(a$partial_sp),
  "Partial overlaps (spatial + attributes)" = sum(a$partial_spattr)
)

# IMAGE_DATE as a sortable number (days or seconds), or NULL when the layer
# has no IMAGE_DATE field. Text dates are parsed as Y-M-D (with "-", "/" or no
# separator); values that cannot be parsed become NA.
image_date_num <- function(x) {
  if (!"IMAGE_DATE" %in% names(x)) return(NULL)
  d <- x$IMAGE_DATE
  if (inherits(d, c("Date", "POSIXt")) || is.numeric(d)) return(as.numeric(d))
  d <- trimws(as.character(d))
  d[d == ""] <- NA
  out <- rep(NA_real_, length(d))
  for (fmt in c("%Y-%m-%d", "%Y/%m/%d", "%Y%m%d")) {
    todo <- is.na(out) & !is.na(d)
    if (!any(todo)) break
    out[todo] <- as.numeric(as.Date(substr(d[todo], 1, 10), format = fmt))
  }
  out
}

# Row indices to drop. Build clusters of overlapping features (exact links
# always; partial links when fix_partial; keep only identical-attribute links
# when attr_only), then in each cluster keep the feature with the most recent
# IMAGE_DATE and drop the rest. Ties, missing dates or no IMAGE_DATE field
# fall back to the first feature, so exactly one feature per cluster is always
# kept. The saved layer is therefore the original features minus these rows.
removal_indices <- function(a, fix_partial, attr_only) {
  n <- nrow(a$x)
  if (n == 0) return(integer(0))
  dates <- image_date_num(a$x)

  adj <- vector("list", n)
  for (i in seq_len(n)) {
    nb <- a$eq[[i]]
    if (fix_partial) nb <- union(nb, a$ov[[i]])
    if (attr_only && length(nb)) nb <- nb[a$akey[nb] == a$akey[i]]
    adj[[i]] <- as.integer(nb)
  }

  comp <- rep(NA_integer_, n)
  k <- 0L
  for (i in seq_len(n)) {
    if (!is.na(comp[i]) || length(adj[[i]]) == 0) next
    k <- k + 1L
    stack <- i
    while (length(stack)) {
      v <- stack[[1]]
      stack <- stack[-1]
      if (!is.na(comp[v])) next
      comp[v] <- k
      nxt <- adj[[v]]
      stack <- c(stack, nxt[is.na(comp[nxt])])
    }
  }

  drop <- integer(0)
  for (g in seq_len(k)) {
    idx <- which(comp == g)
    if (length(idx) > 1) {
      idx  <- sort(idx)
      # order() is stable and puts NAs last, so it always returns one survivor.
      best <- if (is.null(dates)) idx[1] else
        idx[order(dates[idx], decreasing = TRUE, na.last = TRUE)[1]]
      drop <- c(drop, setdiff(idx, best))
    }
  }
  sort(unique(drop))
}

# Add a line or polygon layer to the map, coloured by category. Empty
# geometries (features dropped by geometry repair) are skipped.
add_features <- function(map, d, category, faded = FALSE, group = NULL) {
  ok <- !st_is_empty(d)
  d  <- d[ok, , drop = FALSE]
  category <- category[ok]
  if (nrow(d) == 0) return(map)
  col     <- unname(PAL[category])
  is_line <- any(grepl("LINESTRING", as.character(st_geometry_type(d))))
  if (is_line) {
    addPolylines(
      map, data = d, color = col, group = group,
      weight = if (faded) 2 else 3, opacity = if (faded) 0.4 else 0.9,
      dashArray = if (faded) "4" else NULL, label = category
    )
  } else {
    addPolygons(
      map, data = d, color = col, weight = 1, group = group,
      opacity = if (faded) 0.4 else 0.9,
      fillColor = col, fillOpacity = if (faded) 0.1 else 0.45,
      dashArray = if (faded) "4" else NULL, label = category
    )
  }
}

# ==============================================================================
# EXPORT HELPERS
# ==============================================================================

# Rebuild one disturbance layer for export: stored geometry (source CRS) +
# the edited attribute table, dropping features whose id is marked for removal.
# When `overlap_tab` (id / Overlap_id / Overlap_type) is supplied, its columns
# are joined on so the export carries the overlap grouping.
build_export_layer <- function(store, attrs, id_col, drop_ids, overlap_tab = NULL) {
  keep <- !(store[[id_col]] %in% drop_ids)
  cols <- attrs[, setdiff(names(attrs), id_col), drop = FALSE]
  if (!is.null(overlap_tab)) {
    m <- match(store[[id_col]], overlap_tab$id)
    cols$Overlap_id   <- overlap_tab$Overlap_id[m]
    cols$Overlap_type <- overlap_tab$Overlap_type[m]
  }
  out <- st_sf(cols, geometry = st_geometry(store))
  out[keep, ]
}

# Write the full reviewed GeoPackage: study area + rebuilt line / poly layers,
# then any other layers from the source file carried through unchanged.
write_reviewed_gpkg <- function(file, aoi, line_sf, poly_sf,
                                layer_bnd, layer_line, layer_poly, src_path) {
  st_write(aoi,     file, layer = layer_bnd,  driver = "GPKG", quiet = TRUE)
  st_write(line_sf, file, layer = layer_line, driver = "GPKG",
           append = TRUE, quiet = TRUE)
  st_write(poly_sf, file, layer = layer_poly, driver = "GPKG",
           append = TRUE, quiet = TRUE)
  done <- c(layer_bnd, layer_line, layer_poly)
  for (lyr in setdiff(st_layers(src_path)$name, done)) {
    other <- tryCatch(st_read(src_path, lyr, quiet = TRUE), error = function(e) NULL)
    if (!is.null(other))
      st_write(other, file, layer = lyr, driver = "GPKG",
               append = TRUE, quiet = TRUE)
  }
}

# ==============================================================================
# SHARED MAP
# ==============================================================================

# Basemaps offered by every map in the app, in switcher order (first = default).
BASE_GROUPS <- c("Esri.WorldTopoMap", "Esri.WorldImagery",
                 "Google.Imagery", "Esri.WorldGrayCanvas")

# Build the base map shared by the feature view and the overlap view: the same
# basemaps in the same order, the switcher expanded, framed on the Yukon.
# `overlay_groups` pre-registers overlay names so the switcher lists them even
# before the first proxy draw.
base_disturbance_map <- function(overlay_groups = character(0)) {
  leaflet(options = leafletOptions(attributionControl = FALSE)) |>
    addProviderTiles("Esri.WorldTopoMap",    group = "Esri.WorldTopoMap") |>
    addProviderTiles("Esri.WorldImagery",    group = "Esri.WorldImagery") |>
    addTiles(google,                         group = "Google.Imagery") |>
    addProviderTiles("Esri.WorldGrayCanvas", group = "Esri.WorldGrayCanvas") |>
    fitBounds(lng1 = default_bbox[["xmin"]], lat1 = default_bbox[["ymin"]],
              lng2 = default_bbox[["xmax"]], lat2 = default_bbox[["ymax"]]) |>
    addLayersControl(
      position      = "topright",
      baseGroups    = BASE_GROUPS,
      overlayGroups = overlay_groups,
      options       = layersControlOptions(collapsed = FALSE)
    )
}

ui <- page_navbar(
  title = "BEACONs Disturbance Viewer",
  theme = bs_theme(
    version    = 5,
    bootswatch = "cosmo"
  ) |>
    bs_add_rules("
  .navbar {
    background-color: #006400 !important;
  }
  .navbar .navbar-brand,
  .navbar .nav-link {
    color: #FFFFFF !important;
  }
  .navbar .nav-link:hover,
  .navbar .nav-link.active {
    color: #FFFFFF !important;
  }
  table.dataTable tbody tr.selected,
  table.dataTable tbody tr.selected td {
    background-color: #ffff00 !important;
    color: #000000 !important;
  }
  table.dataTable tbody tr.selected > * {
    box-shadow: inset 0 0 0 9999px rgba(255, 255, 0, 0.5) !important;
  }
  table.dataTable tbody tr.grp-hl td {
    background-color: #ffe08a !important;
  }
  .navbar .dv-export .navbar-text { color: #FFFFFF !important; font-size: .85rem; }
  .navbar .dv-export .btn { white-space: nowrap; }
"),

  # One-time page hooks: warn before leaving with unexported edits.
  nav_item(tags$script(HTML("
    if (!window.__dvInit) {
      window.__dvInit = true;
      window.__dvDirty = false;
      window.addEventListener('beforeunload', function (e) {
        if (window.__dvDirty) { e.preventDefault(); e.returnValue = ''; }
      });
      var reg = function () {
        Shiny.addCustomMessageHandler('dvDirty', function (v) {
          window.__dvDirty = !!v;
        });
      };
      if (window.Shiny && Shiny.addCustomMessageHandler) reg();
      else document.addEventListener('shiny:connected', reg);
    }
  "))),

  # 1. VIEW FEATURES TAB
  nav_panel(
    title = "View features",
    icon  = icon("check-circle"),
    layout_sidebar(
      sidebar = sidebar(width=280,
            markdown("**1. Upload data**"),
            fileInput("gpkg", "Geopackage:", accept = ".gpkg"),
            hr(),
            
            markdown("**2. Select layers**"),
            selectInput("bnd",  "Study area:",          choices = NULL),
            selectInput("line", "Linear disturbances:", choices = NULL),
            selectInput("poly",      "Areal disturbances:",  choices = NULL),
            hr(),
            
            markdown("**3. View disturbances**"),
            actionButton("mapButton", "Map features", class = "btn-primary w-100"),
            hr(),
            markdown("**4. Select random features**"),
            actionButton("randomLine", "Linear feature",
                         icon  = icon("shuffle"),
                         class = "btn-outline-primary w-100"),
            actionButton("randomPoly", "Areal feature",
                         icon  = icon("shuffle"),
                         class = "btn-outline-primary w-100"),
            hr(),
            markdown("**5. Edit attributes**"),
            markdown("Click any cell in the Linear or Areal attribute panels to edit its value. Changes are held for this session; use **Export reviewed GeoPackage** (top right) to download your work.")
      ),
      
      layout_columns(
        col_widths = c(9, 3),
        
        # Left: map + full attribute tables
        navset_card_tab(
          id          = "featureViewTabs",
          height      = 750,
          full_screen = TRUE,
          nav_panel("Map view",         leafletOutput("map", height = "100%")),
          nav_panel("Attribute tables",
            card(
              height      = "50%",
              full_screen = TRUE,
              card_header("Linear features"),
              DTOutput("table_line")
            ),
            card(
              height      = "50%",
              full_screen = TRUE,
              card_header("Areal features"),
              DTOutput("table_poly")
            )
          ),
          nav_panel("Help",        includeMarkdown("www/help.md")),
        ),
        
        # Right: per-feature attribute cards
        layout_columns(
          col_widths = 12,
          card(
            height      = 300,
            full_screen = TRUE,
            card_header("Linear attributes"),
            DTOutput("table1")
          ),
          card(
            height      = 300,
            full_screen = TRUE,
            card_header("Areal attributes"),
            DTOutput("table2")
          )
        )
      )
    )
  ),
  
  # 2. VALIDATE ATTRIBUTES TAB
  nav_panel(
    title = "Validate attributes",
    icon  = icon("check-circle"),
    layout_sidebar(
      sidebar = sidebar(width=280,
        markdown("**1. Upload reference file**"),
        markdown("Upload a CSV file containing the expected attribute values for validation. The CSV should have the following columns: TYPE_FEATURE, TYPE_INDUSTRY, TYPE_DISTURBANCE."),
        fileInput("csv", "Upload CSV file:", accept = ".csv"),
        hr(),
        markdown("**2. Validate attribute values**"),
        actionButton("valButton", "Validate values", class = "btn-success w-100"),
        hr(),
        markdown("**3. Edit values**"),
        markdown("Click any TYPE_INDUSTRY or TYPE_DISTURBANCE cell in the error tables to edit its value. The row re-checks itself and drops out once it passes. Use **Export reviewed GeoPackage** (top right) to download your work.")
      ),
      navset_card_tab(
        full_screen = TRUE,
        nav_panel("Linear errors",  DTOutput("linearTable")),
        nav_panel("Areal errors",   DTOutput("arealTable")),
        nav_panel("Permitted values", DTOutput("types"))
      )
    )
  ),

  # 3. CHECK OVERLAPS TAB
  nav_panel(
    title = "Check overlaps",
    icon  = icon("check-circle"),
    layout_sidebar(
      sidebar = sidebar(width = 300,
        markdown("**1. View overlaps**"),
        markdown("Uses the geopackage uploaded in the **View features** tab."),
        uiOutput("ov_layer_ui"),
        actionButton("ov_calc", "Calculate and view overlaps",
                     class = "btn-primary w-100"),
        checkboxInput("ov_distinct_hl",
                      "Use different highlight colours", value = FALSE),
        helpText(
          "When a row in the “Overlapping feature attributes” table is ",
          "clicked, give each feature in its Overlap_id group its own colour ",
          "- in the table and on the map - instead of one shared colour."
        ),
        hr(),

        markdown("**2. Fix overlaps**"),
        checkboxInput("ov_fix_pp", "Include partial overlaps", value = FALSE),
        checkboxInput("ov_attr_only", "Only fix if attributes identical", value = TRUE),
        actionButton("ov_fix", "Remove selected overlaps",
                     class = "btn-warning w-100"),
        helpText(
          "Unchecked “partial overlaps” removes only exact duplicates. ",
          "In each overlap cluster the feature with the most recent IMAGE_DATE ",
          "is kept (the first one if dates tie or are missing) and the rest removed; ",
          "“attributes identical” limits this to features whose attributes all match."
        ),
        hr(),

        markdown("**3. Save changes**"),
        helpText(
          "Features marked here are removed from the layer when you click ",
          "“Export reviewed GeoPackage” at the top right - the ",
          "count is shown there. Nothing is deleted from your original file. "
        ),
        checkboxInput("ov_incl_cols", "Include overlap columns", value = FALSE),
        helpText(
          "Adds Overlap_id and Overlap_type fields, ",
          "from the most recent overlap check of each layer, to the exported ",
          "disturbance layers."
        )
      ),

      layout_columns(
        col_widths = c(6, 6),

        card(
          full_screen = TRUE,
          height      = 750,
          card_header("Map"),
          leafletOutput("ov_map", height = "100%")
        ),

        layout_columns(
          col_widths = 12,
          card(
            full_screen = TRUE,
            height      = 260,
            card_header("Overlap summary"),
            DTOutput("ov_summary")
          ),
          card(
            full_screen = TRUE,
            height      = 480,
            card_header("Overlapping feature attributes"),
            DTOutput("ov_attributes")
          )
        )
      )
    )
  ),

  nav_spacer(),
  nav_item(div(class = "dv-export d-flex align-items-center gap-2",
               uiOutput("exportBar", inline = TRUE)))
)

# ==============================================================================
# SERVER
# ==============================================================================

server <- function(input, output, session) {
  
  # --- Reactive Reference table from File Input -------------------------------
  types <- reactive({
    req(input$csv)
    readr::read_csv(input$csv$datapath)
  })
  
  output$types <- renderDataTable({
    req(types())
    datatable(types(), rownames = FALSE,
              options = list(dom = 'tip', scrollX = TRUE,
                             scrollY = TRUE, pageLength = 25),
              class = "compact")
  })
  
  # --- Layer selection after upload -------------------------------------------
  observeEvent(input$gpkg, {
    lyrs <- st_layers(input$gpkg$datapath)$name
    updateSelectInput(session, "bnd",  choices = lyrs, selected = 'aoi')
    updateSelectInput(session, "line", choices = lyrs, selected = 'linear_disturbances')
    updateSelectInput(session, "poly", choices = lyrs, selected = 'areal_disturbances')
  })
  
  # --- Single data store -----------------------------------------------------
  # Every tab works on this one store, loaded once when "Map features" is
  # clicked. Geometry is held in the source CRS; each tab derives a 4326 copy
  # for its Leaflet map. `line_id` / `poly_id` are stable for the session and
  # are the key used to write edited attributes back onto the geometry.
  rv <- reactiveValues(aoi = NULL, line = NULL, poly = NULL, src_crs = NULL,
                       line_drop = character(0), poly_drop = character(0),
                       line_overlap = NULL, poly_overlap = NULL)

  # TRUE whenever the review holds edits not yet written out via Export.
  dirty <- reactiveVal(FALSE)

  observeEvent(input$mapButton, {
    req(input$gpkg, input$bnd, input$line, input$poly)
    dsn <- input$gpkg$datapath
    withProgress(message = "Loading layers…", {
      aoi  <- st_read(dsn, input$bnd,  quiet = TRUE)
      line <- st_read(dsn, input$line, quiet = TRUE) |>
        mutate(line_id = paste0("L", seq_len(n())))
      poly <- st_read(dsn, input$poly, quiet = TRUE) |>
        mutate(poly_id = paste0("P", seq_len(n())))
    })
    rv$src_crs   <- st_crs(line)
    rv$aoi       <- aoi
    rv$line      <- line
    rv$poly      <- poly
    rv$line_drop    <- character(0)
    rv$poly_drop    <- character(0)
    rv$line_overlap <- NULL
    rv$poly_overlap <- NULL
    dirty(FALSE)
  })

  # 4326 views for the maps. Back-compat aliases keep the rest of the code
  # (bnd(), line_base(), poly_base()) working unchanged.
  bnd       <- reactive({ req(rv$aoi);  st_transform(rv$aoi,  4326) })
  line_base <- reactive({ req(rv$line); st_transform(rv$line, 4326) })
  poly_base <- reactive({ req(rv$poly); st_transform(rv$poly, 4326) })

  # --- Editable attribute tables ----------------------------------------------
  line_attrs       <- reactiveVal(NULL)
  poly_attrs       <- reactiveVal(NULL)

  observeEvent(line_base(), { line_attrs(st_drop_geometry(line_base())) })
  observeEvent(poly_base(), { poly_attrs(st_drop_geometry(poly_base())) })

  selected_line_id   <- reactiveVal(NULL)
  selected_poly_id   <- reactiveVal(NULL)

  # --- Map --------------------------------------------------------------------
  output$map <- renderLeaflet({
    if (is.null(rv$line) && is.null(rv$poly)) return(base_disturbance_map())

    overlay_groups <- c("Study area", "Areal disturbances", "Linear disturbances")
    bbox <- st_bbox(bnd())
    base_disturbance_map(overlay_groups) |>
      addPolygons(data = bnd(), fill = FALSE, weight = 2, color = 'blue',
                  group = "Study area") |>
      addPolygons(data = poly_base(), fill = TRUE, weight = 1, color = 'red',
                  fillOpacity = 0.5, layerId = poly_base()$poly_id,
                  group = "Areal disturbances") |>
      addPolylines(data = line_base(), weight = 2, color = 'red',
                   layerId = line_base()$line_id,
                   group = "Linear disturbances") |>
      fitBounds(lng1 = bbox[["xmin"]], lat1 = bbox[["ymin"]],
                lng2 = bbox[["xmax"]], lat2 = bbox[["ymax"]])
  })
  
  # --- Full feature tables --------------------------------------------------
  # These render the live edited attributes directly (no separate "saved"
  # snapshot); stateSave keeps the search box and page after a re-render.
  output$table_line <- renderDT({
    req(line_attrs())
    datatable(line_attrs(), rownames = FALSE, selection = "single",
              options = list(dom = 'tip', pageLength = 15, stateSave = TRUE))
  })

  output$table_poly <- renderDT({
    req(poly_attrs())
    datatable(poly_attrs(), rownames = FALSE, selection = "single",
              options = list(dom = 'tip', pageLength = 15, stateSave = TRUE))
  })
  
  render_editable <- function(df_row) {
    tdf        <- as.data.frame(t(df_row), stringsAsFactors = FALSE)
    colnames(tdf) <- "Value"
    datatable(
      tdf,
      rownames = TRUE,
      editable = list(target = "cell", disable = list(columns = 0L)),
      options  = list(dom = 't', scrollY = TRUE, pageLength = nrow(tdf))
    )
  }
  
  output$table1 <- renderDT({
    req(line_attrs(), selected_line_id())
    row <- filter(line_attrs(), line_id == selected_line_id())
    req(nrow(row) > 0)
    render_editable(row)
  })
  
  output$table2 <- renderDT({
    req(poly_attrs(), selected_poly_id())
    row <- filter(poly_attrs(), poly_id == selected_poly_id())
    req(nrow(row) > 0)
    render_editable(row)
  })
  
  observeEvent(input$map_shape_click, {
    id <- input$map_shape_click$id
    req(id)
    if      (grepl("^P",   id)) selected_poly_id(id)
    else if (grepl("^L",   id)) selected_line_id(id)
  })

  # --- Selection highlighting (map <-> attribute tables) ----------------------
  line_table_proxy <- dataTableProxy("table_line")
  poly_table_proxy <- dataTableProxy("table_poly")

  observeEvent(input$table_line_rows_selected, {
    req(line_attrs())
    idx <- input$table_line_rows_selected
    if (length(idx) > 0) selected_line_id(line_attrs()$line_id[idx])
  })

  observeEvent(input$table_poly_rows_selected, {
    req(poly_attrs())
    idx <- input$table_poly_rows_selected
    if (length(idx) > 0) selected_poly_id(poly_attrs()$poly_id[idx])
  })

  observeEvent(selected_line_id(), {
    req(line_attrs())
    selectRows(line_table_proxy, which(line_attrs()$line_id == selected_line_id()))
  }, ignoreNULL = FALSE)

  observeEvent(selected_poly_id(), {
    req(poly_attrs())
    selectRows(poly_table_proxy, which(poly_attrs()$poly_id == selected_poly_id()))
  }, ignoreNULL = FALSE)

  observeEvent(selected_line_id(), {
    proxy <- leafletProxy("map") |> clearGroup("Selected linear")
    req(selected_line_id(), line_base())
    feat <- line_base() |> filter(line_id == selected_line_id())
    req(nrow(feat) > 0)
    proxy |> addPolylines(data = feat, color = "yellow", weight = 6, opacity = 1,
                           group = "Selected linear")
  }, ignoreNULL = FALSE)

  observeEvent(selected_poly_id(), {
    proxy <- leafletProxy("map") |> clearGroup("Selected areal")
    req(selected_poly_id(), poly_base())
    feat <- poly_base() |> filter(poly_id == selected_poly_id())
    req(nrow(feat) > 0)
    proxy |> addPolygons(data = feat, color = "yellow", weight = 5, fill = FALSE, opacity = 1,
                          group = "Selected areal")
  }, ignoreNULL = FALSE)

  # --- Random feature selection -------------------------------------------
  observeEvent(input$randomLine, {
    req(line_base())
    feat <- line_base() |> slice_sample(n = 1)
    req(nrow(feat) > 0)
    selected_line_id(feat$line_id)
    bbox <- st_bbox(feat)
    leafletProxy("map") |>
      flyToBounds(lng1 = bbox[["xmin"]], lat1 = bbox[["ymin"]],
                  lng2 = bbox[["xmax"]], lat2 = bbox[["ymax"]],
                  options = list(maxZoom = 16))
    nav_select("featureViewTabs", "Map view")
  })

  observeEvent(input$randomPoly, {
    req(poly_base())
    feat <- poly_base() |> slice_sample(n = 1)
    req(nrow(feat) > 0)
    selected_poly_id(feat$poly_id)
    bbox <- st_bbox(feat)
    leafletProxy("map") |>
      flyToBounds(lng1 = bbox[["xmin"]], lat1 = bbox[["ymin"]],
                  lng2 = bbox[["xmax"]], lat2 = bbox[["ymax"]],
                  options = list(maxZoom = 16))
    nav_select("featureViewTabs", "Map view")
  })

  apply_edit <- function(attrs, selected_id, id_col, info) {
    df        <- attrs()
    row_match <- df[[id_col]] == selected_id()
    attr_name <- names(df)[info$row]
    new_val   <- tryCatch(
      methods::as(info$value, class(df[[attr_name]])[1]),
      error = function(e) info$value
    )
    df[row_match, attr_name] <- new_val
    attrs(df)
  }
  
  observeEvent(input$table1_cell_edit, {
    req(line_attrs(), selected_line_id())
    apply_edit(line_attrs, selected_line_id, "line_id", input$table1_cell_edit)
    dirty(TRUE)
  })

  observeEvent(input$table2_cell_edit, {
    req(poly_attrs(), selected_poly_id())
    apply_edit(poly_attrs, selected_poly_id, "poly_id", input$table2_cell_edit)
    dirty(TRUE)
  })
  
  # --- Export: one reviewed GeoPackage ------------------------------------
  # Stored geometry (source CRS) + live edited attributes, minus the features
  # marked for removal on the Fix overlaps tab; other source layers pass
  # through unchanged.
  export_bar_counts <- reactive({
    list(line = length(rv$line_drop), poly = length(rv$poly_drop))
  })

  output$exportGpkg <- downloadHandler(
    filename = function() {
      stub <- if (is.null(input$gpkg)) "disturbance"
              else tools::file_path_sans_ext(input$gpkg$name)
      paste0(stub, "_reviewed_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".gpkg")
    },
    content = function(file) {
      req(rv$aoi, rv$line, rv$poly, line_attrs(), poly_attrs())
      incl <- isTRUE(input$ov_incl_cols)
      withProgress(message = "Writing reviewed GeoPackage…", {
        write_reviewed_gpkg(
          file, rv$aoi,
          build_export_layer(rv$line, line_attrs(), "line_id", rv$line_drop,
                             if (incl) rv$line_overlap),
          build_export_layer(rv$poly, poly_attrs(), "poly_id", rv$poly_drop,
                             if (incl) rv$poly_overlap),
          input$bnd, input$line, input$poly, input$gpkg$datapath
        )
      })
      dirty(FALSE)
      showNotification("Reviewed GeoPackage exported.", type = "message", duration = 4)
    }
  )

  output$exportBar <- renderUI({
    if (is.null(rv$line))
      return(span(class = "navbar-text", "Load a GeoPackage to begin"))
    d  <- export_bar_counts()
    nd <- d$line + d$poly
    tagList(
      span(class = "navbar-text",
        if (dirty()) "● unsaved review changes" else "✓ changes exported",
        if (nd) sprintf(" · %d marked for removal", nd) else ""),
      downloadButton("exportGpkg", "Export reviewed GeoPackage",
                     icon = icon("download"), class = "btn-light btn-sm")
    )
  })

  observe({ session$sendCustomMessage("dvDirty", isTRUE(dirty())) })

  # --- Validation -------------------------------------------------------------
  validate_df <- function(df, feature_type) {
    req(types()) # Ensures dynamic csv data is loaded before running validation
    indu  <- types() |> filter(TYPE_FEATURE == feature_type) |> pull(TYPE_INDUSTRY)   |> unique()
    dist  <- types() |> filter(TYPE_FEATURE == feature_type) |> pull(TYPE_DISTURBANCE)|> unique()
    combo <- types() |> filter(TYPE_FEATURE == feature_type) |>
      mutate(C = paste0(TYPE_INDUSTRY, "***", TYPE_DISTURBANCE)) |> pull(C) |> unique()
    df |>
      mutate(
        industry_test    = ifelse(TYPE_INDUSTRY    %in% indu,  'ok', 'please fix'),
        disturbance_test = ifelse(TYPE_DISTURBANCE %in% dist,  'ok', 'please fix'),
        combination_test = ifelse(paste0(TYPE_INDUSTRY, "***", TYPE_DISTURBANCE) %in% combo, 'ok', 'not expected')
      )
  }
  
  # --- Error tables: restricted columns, editable TYPE_INDUSTRY/TYPE_DISTURBANCE ----
  # id_col (line_id/poly_id) is shown (read-only) so rows can be traced back to source features.
  error_rows <- function(df, feature_type, id_col) {
    validate_df(df, feature_type) |>
      filter(industry_test != 'ok' | disturbance_test != 'ok' | combination_test != 'ok') |>
      select(all_of(c(id_col, "TYPE_INDUSTRY", "TYPE_DISTURBANCE",
                       "industry_test", "disturbance_test", "combination_test")))
  }

  linear_errors <- reactiveVal(NULL)
  areal_errors  <- reactiveVal(NULL)

  observeEvent(input$valButton, {
    req(line_attrs(), poly_attrs(), types())
    linear_errors(error_rows(line_attrs(), 'Linear', "line_id"))
    areal_errors(error_rows(poly_attrs(), 'Areal', "poly_id"))
  })

  output$linearTable <- renderDT({
    req(linear_errors())
    datatable(linear_errors(), rownames = FALSE,
              editable = list(target = "cell", disable = list(columns = c(0, 3, 4, 5))),
              options  = list(dom = 'tip', pageLength = 15))
  })

  output$arealTable <- renderDT({
    req(areal_errors())
    datatable(areal_errors(), rownames = FALSE,
              editable = list(target = "cell", disable = list(columns = c(0, 3, 4, 5))),
              options  = list(dom = 'tip', pageLength = 15))
  })

  # A cell edit is written straight back to the master attributes, then the
  # error table re-derives so the corrected row updates or drops out.
  propagate_val_edit <- function(err_rv, info, attrs_rv, id_col, feature_type) {
    er <- editData(err_rv(), info, rownames = FALSE)
    df <- attrs_rv()
    for (i in seq_len(nrow(er))) {
      df[df[[id_col]] == er[[id_col]][i], c("TYPE_INDUSTRY", "TYPE_DISTURBANCE")] <-
        er[i, c("TYPE_INDUSTRY", "TYPE_DISTURBANCE")]
    }
    attrs_rv(df)
    err_rv(error_rows(df, feature_type, id_col))
    dirty(TRUE)
  }

  observeEvent(input$linearTable_cell_edit, {
    req(linear_errors(), line_attrs())
    propagate_val_edit(linear_errors, input$linearTable_cell_edit,
                       line_attrs, "line_id", "Linear")
  })

  observeEvent(input$arealTable_cell_edit, {
    req(areal_errors(), poly_attrs())
    propagate_val_edit(areal_errors, input$arealTable_cell_edit,
                       poly_attrs, "poly_id", "Areal")
  })

  # ==========================================================================
  # FIX OVERLAPS TAB  (ported from overlap_dashboard.qmd)
  # Works on the shared data store (rv$line / rv$poly) loaded on the
  # "View features" tab; only the layer to check is chosen here.
  # ==========================================================================

  ov_vals <- reactiveValues(before = NULL, after = NULL, removed = integer(0),
                            hl_gid = NULL)

  # --- choose which stored layer to check --------------------------------
  output$ov_layer_ui <- renderUI({
    if (is.null(rv$line) && is.null(rv$poly))
      return(helpText("Load your layers on the “View features” tab first."))
    radioButtons("ov_layer", "Layer to check",
                 choices = c("Linear disturbances" = "line",
                             "Areal disturbances"  = "poly"),
                 selected = "line")
  })

  # --- the selected layer, straight from the store (source CRS) ----------
  # The session-only line_id / poly_id key is dropped here so it does not
  # count as an attribute during overlap matching or land in the export.
  ov_src <- reactive({
    req(input$ov_layer)
    x <- if (identical(input$ov_layer, "line")) rv$line else rv$poly
    req(x, nrow(x) > 0)
    x |> select(-any_of(c("line_id", "poly_id")))
  })

  # reset any earlier analysis when the chosen layer or the data changes
  observeEvent(list(input$ov_layer, rv$line, rv$poly), {
    ov_vals$before  <- NULL
    ov_vals$after   <- NULL
    ov_vals$removed <- integer(0)
    ov_vals$hl_gid  <- NULL
  }, ignoreInit = TRUE)

  # --- calculate and view overlaps -------------------------------------
  observeEvent(input$ov_calc, {
    req(ov_src())
    withProgress(message = "Detecting overlaps…", {
      a <- overlap_analysis(ov_src())
    })
    ov_vals$before  <- a
    ov_vals$after   <- NULL
    ov_vals$removed <- integer(0)
    ov_vals$hl_gid  <- NULL

    # Persist the per-feature overlap grouping, keyed by stable id, so the
    # export can optionally add Overlap_id / Overlap_type columns. Row order
    # is preserved by overlap_analysis(), so this aligns with rv$line/$poly.
    ids <- if (identical(input$ov_layer, "line")) rv$line$line_id else rv$poly$poly_id
    tab <- data.frame(id           = ids,
                      Overlap_id   = a$group_id,
                      Overlap_type = a$group_type,
                      stringsAsFactors = FALSE)
    if (identical(input$ov_layer, "line")) rv$line_overlap <- tab
    else                                   rv$poly_overlap <- tab
  })

  # --- remove selected overlaps --------------------------------------
  observeEvent(input$ov_fix, {
    req(ov_vals$before)
    rem <- removal_indices(ov_vals$before, isTRUE(input$ov_fix_pp), isTRUE(input$ov_attr_only))
    ov_vals$removed <- rem
    reduced <- if (length(rem)) ov_vals$before$x[-rem, ] else ov_vals$before$x
    withProgress(message = "Re-checking after fix…", {
      ov_vals$after <- overlap_analysis(reduced)
    })

    # Persist the removal set (by stable id) so the single Export applies it.
    # overlap_analysis keeps row order, so `rem` indexes rv$line / rv$poly.
    if (identical(input$ov_layer, "line")) {
      rv$line_drop <- rv$line$line_id[rem]
    } else {
      rv$poly_drop <- rv$poly$poly_id[rem]
    }
    dirty(TRUE)
    showNotification(
      sprintf("%d feature(s) marked for removal on export.", length(rem)),
      type = "message")
  })

  # --- summary table (Attribute / Before / After) ----------------------
  output$ov_summary <- renderDT({
    rb <- ov_vals$before
    req(rb)
    before <- counts_vec(rb)
    df <- data.frame(
      Attribute = names(before),
      Before    = as.integer(before),
      After     = if (is.null(ov_vals$after)) "" else as.integer(counts_vec(ov_vals$after)),
      check.names = FALSE, stringsAsFactors = FALSE
    )
    datatable(
      df, rownames = FALSE,
      options = list(
        dom = "t", paging = FALSE, ordering = FALSE,
        columnDefs = list(list(className = "dt-center", targets = 1:2))
      )
    )
  })

  # --- attributes of the overlapping features ------------------------
  output$ov_attributes <- renderDT({
    rb <- ov_vals$before
    req(rb)
    flagged <- which(rb$exact_sp | rb$partial_sp)
    if (!length(flagged)) {
      return(datatable(data.frame(Message = "No overlapping features."),
                       rownames = FALSE, options = list(dom = "t")))
    }
    ord <- flagged[order(rb$group_id[flagged], flagged)]
    tbl <- data.frame(
      Overlap_id   = rb$group_id[ord],
      Overlap_type = rb$group_type[ord],
      check.names = FALSE, stringsAsFactors = FALSE
    )
    if (length(ov_vals$removed)) {
      tbl$Status <- ifelse(ord %in% ov_vals$removed, "Removed", "Kept")
    }
    tbl <- cbind(tbl, st_drop_geometry(rb$x)[ord, , drop = FALSE])

    hl_pal_js <- paste0("[",
      paste(sprintf('"%s"', HL_PALETTE), collapse = ","), "]")

    datatable(
      tbl, rownames = FALSE, filter = "top", selection = "none",
      options = list(
        dom = "tip", pageLength = 15, scrollX = TRUE,
        drawCallback = JS(
          "function() { if (window._ovHlApply) window._ovHlApply(this.api()); }"
        )
      ),
      # Row click -> highlight every row sharing that Overlap_id. With the
      # "Use different highlight colours" box off, one CSS class (grp-hl);
      # with it on, one HL_PALETTE colour per group member, keyed by the
      # member's position within the group (matches the map). Flipping the
      # box re-applies via the change handler, no extra click needed.
      callback = JS(sprintf(
        "window._ovGrpHl = null;
         window._ovHlPal = %s;
         window._ovHlApply = function (t) {
           var body = $(t.table().body());
           body.find('tr').removeClass('grp-hl');
           body.find('tr > *').css('background-color', '');
           var gid = window._ovGrpHl;
           if (gid == null) return;
           var distinct = $('#ov_distinct_hl').prop('checked');
           var pal = window._ovHlPal || [];
           var pos = {}, seen = 0;
           t.rows({order: 'index', search: 'none'}).every(function () {
             var d = this.data();
             if (d && String(d[0]) === gid) { pos[this.index()] = seen; seen++; }
           });
           t.rows({page: 'current'}).every(function () {
             var d = this.data();
             if (!d || String(d[0]) !== gid) return;
             var node = $(this.node());
             if (distinct && pal.length)
               node.children().css('background-color',
                                   pal[pos[this.index()] %% pal.length]);
             else
               node.addClass('grp-hl');
           });
         };
         table.on('click', 'tbody tr', function () {
           var d = table.row(this).data();
           if (!d) return;
           window._ovGrpHl = String(d[0]);
           window._ovHlApply(table);
           Shiny.setInputValue('ov_attr_group_click', window._ovGrpHl,
                               {priority: 'event'});
         });
         $(document).off('change.ovhl').on('change.ovhl', '#ov_distinct_hl',
           function () { window._ovHlApply(table); });",
        hl_pal_js
      ))
    )
  })

  # --- map ------------------------------------------------------------
  # The base map (tiles + basemap switcher) is built once; features and the
  # legend are drawn through a proxy so they refresh on every Calculate / fix
  # without rebuilding the widget or losing the current zoom.
  output$ov_map <- renderLeaflet({ base_disturbance_map() })

  observe({
    proxy <- leafletProxy("ov_map")
    proxy |>
      clearGroup("features") |>
      clearGroup("removed") |>
      clearGroup("highlight") |>
      clearGroup("boundary") |>
      removeControl("legend")

    # Study area boundary, underneath the overlap features.
    if (!is.null(rv$aoi)) {
      proxy |> addPolygons(data = st_transform(rv$aoi, 4326), fill = FALSE,
                           weight = 2, color = "blue", group = "boundary")
    }

    rb  <- ov_vals$before
    src <- tryCatch(ov_src(), error = function(e) NULL)

    # before "Calculate": show the raw layer (or nothing yet), no legend
    if (is.null(rb)) {
      if (!is.null(src)) {
        d0 <- planar_only(st_transform(src, 4326))
        add_features(proxy, d0, rep("No overlap", nrow(d0)), group = "features")
        bb <- as.numeric(st_bbox(d0))
        if (all(is.finite(bb))) proxy |> fitBounds(bb[1], bb[2], bb[3], bb[4])
      }
      return()
    }

    disp <- st_transform(rb$x, 4326)
    n    <- nrow(disp)
    ra   <- ov_vals$after
    rem  <- ov_vals$removed

    if (is.null(ra)) {
      category <- ifelse(rb$exact_sp, "Exact duplicate",
                  ifelse(rb$partial_sp, "Partial overlap", "No overlap"))
      keep_idx <- seq_len(n)
    } else {
      category <- rep("No overlap", n)
      keep_idx <- if (length(rem)) setdiff(seq_len(n), rem) else seq_len(n)
      category[keep_idx] <- ifelse(ra$exact_sp, "Exact duplicate",
                            ifelse(ra$partial_sp, "Partial overlap", "No overlap"))
    }

    if (!is.null(ra) && length(rem)) {
      add_features(proxy, disp[rem, , drop = FALSE],
                   rep("Removed", length(rem)), faded = TRUE, group = "removed")
    }
    add_features(proxy, disp[keep_idx, , drop = FALSE], category[keep_idx],
                 group = "features")

    # Overlap status legend: shown on the first Calculate and every redraw after.
    proxy |> addLegend(
      layerId = "legend", position = "bottomright",
      colors = unname(PAL), labels = names(PAL),
      title = "Overlap status", opacity = 1
    )

    # fit on the raw view and right after Calculate; keep the user's zoom after a fix
    if (is.null(ra)) {
      bb <- as.numeric(st_bbox(disp))
      if (all(is.finite(bb))) proxy |> fitBounds(bb[1], bb[2], bb[3], bb[4])
    }
  })

  # --- table row click: record the group, then zoom the map to it ---
  observeEvent(input$ov_attr_group_click, {
    ov_vals$hl_gid <- suppressWarnings(as.integer(input$ov_attr_group_click))

    rb <- ov_vals$before
    req(rb, !is.na(ov_vals$hl_gid))
    feats <- which(rb$group_id == ov_vals$hl_gid)
    if (!length(feats)) return()
    d <- st_transform(rb$x[feats, , drop = FALSE], 4326)
    d <- d[!st_is_empty(d), , drop = FALSE]
    if (nrow(d) == 0) return()
    bb <- as.numeric(st_bbox(d))
    if (all(is.finite(bb))) {
      leafletProxy("ov_map") |>
        fitBounds(bb[1], bb[2], bb[3], bb[4],
                  options = list(padding = c(40, 40), maxZoom = 18))
    }
  })

  # --- outline the clicked Overlap_id group on the map ---
  # Reacts to the "Use different highlight colours" toggle too, so flipping it
  # re-colours without another click. One shared colour (cyan) when off; one
  # HL_PALETTE colour per group member - in the table's within-group row order,
  # so table and map agree - when on.
  observe({
    proxy <- leafletProxy("ov_map") |> clearGroup("highlight")
    rb  <- ov_vals$before
    gid <- ov_vals$hl_gid
    if (is.null(rb) || is.null(gid) || is.na(gid)) return()

    feats <- which(rb$group_id == gid)
    if (!length(feats)) return()
    d     <- st_transform(rb$x[feats, , drop = FALSE], 4326)
    ordk  <- seq_along(feats)                      # position within the group
    keep  <- !st_is_empty(d)
    d     <- d[keep, , drop = FALSE]
    ordk  <- ordk[keep]
    if (nrow(d) == 0) return()

    is_line <- any(grepl("LINESTRING", as.character(st_geometry_type(d))))
    draw_one <- function(g, col) {
      if (is_line)
        proxy |> addPolylines(data = g, group = "highlight",
                              color = col, weight = 6, opacity = 1)
      else
        proxy |> addPolygons(data = g, group = "highlight",
                             color = col, weight = 4, opacity = 1, fill = FALSE)
    }

    if (isTRUE(input$ov_distinct_hl)) {
      for (i in seq_len(nrow(d))) {
        col <- HL_PALETTE[(ordk[i] - 1) %% length(HL_PALETTE) + 1]
        draw_one(d[i, , drop = FALSE], col)
      }
    } else {
      draw_one(d, "#00e5ff")
    }
  })

  # Overlap removals are written out by the single Export handler above,
  # together with attribute edits, as one reviewed GeoPackage.
}

shinyApp(ui, server)