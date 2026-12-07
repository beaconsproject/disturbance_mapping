## Welcome to Disturbance Validation

This tool helps you check and clean up maps of human-made disturbances on the landscape - things like roads, tailing ponds, and clearings. You can look at them on a satellite map, fix any mistakes in their labels, check that every feature has been labelled correctly, and find and remove duplicate or overlapping features.

You don't need any technical or GIS background to use it. This guide walks you through everything step by step.

<center><img src="app.png" width="600"></center>

<hr>

### Before you start: what you'll need

- **A GeoPackage file** (a file ending in `.gpkg`). A single file that bundles together several map layers - in this case, the boundary of your study area, plus your linear and areal disturbance features.
- **(Optional) A CSV file of approved labels**, if you want to check that every feature has been given an acceptable "Industry" and "Disturbance" label. An example is linked at the bottom of this page.

If you don't have your own data yet, a sample GeoPackage and CSV are also linked at the bottom of this page, so you can try the tool out first.

<hr>

### Quick start

1. Go to the **View features** tab.
2. Upload your GeoPackage file.
3. Check that the three dropdown boxes point to the right layers (they're usually filled in automatically).
4. Click **Map features**.
5. Explore the map and tables, and fix any details that need editing.
6. When you're finished, click **Export reviewed GeoPackage** at the top right to download a copy with all your changes.

Two more tabs let you go further: **Validate attributes** checks every label against a list of approved values, and **Check overlaps** finds and removes duplicate or overlapping features. Both reuse the GeoPackage you uploaded on the View features tab.

<hr>

### Viewing and editing your data (View features tab)

**1. Upload data** - Click "Geopackage" and choose your `.gpkg` file.

**2. Select layers** - The app tries to guess which layer is your study area, which is your linear disturbances, and which is your areal disturbances. Double-check the three dropdowns and correct them if needed.

**3. View disturbances** - Click **Map features**. Your data will appear in the main panel, which has three tabs:

- **Map view** - an interactive satellite/topographic map. Use the control in the top-right corner to switch background imagery or turn layers on and off.
- **Attribute tables** - two tables listing every linear and every areal feature in your data, one above the other.
- **Help** — this page.

**Click any feature** - whether on the map or in a row of the Attribute tables - and it will light up in yellow in both places at once, and its details will appear in the "Linear attributes" or "Areal attributes" card on the right.

**4. Edit attributes** - Once a feature is selected, click directly on a value in its card on the right to change it. Click elsewhere to confirm the change.

<hr>

### Saving your changes

Everything you change - attribute edits on any tab, and overlaps you mark for removal - is held together for the whole session. There is **one** save control, **Export reviewed GeoPackage**, at the top right of every tab.

- The label next to it shows **● unsaved review changes** whenever you have edits that haven't been exported yet, and how many features are marked for removal.
- Click it to download a new `.gpkg` containing your study area, both disturbance layers with all your edits applied and marked features removed, and any other layers from your original file. Your original file is never changed.
- Your work lives only in the browser until you export, so **export before closing the tab** - the app will warn you if you try to leave with unsaved changes.

<hr>

### Checking your labels (Validate attributes tab)

This section checks that every feature's "Industry" and "Disturbance" labels match a list of values you consider acceptable.

**1. Upload reference file** - Upload a CSV file listing the approved combinations of labels. It needs three columns: `TYPE_FEATURE`, `TYPE_INDUSTRY`, and `TYPE_DISTURBANCE`. Then click **Validate attributes**.

Your results appear in three tabs:

- **Linear errors** - linear features whose labels don't match the approved list.
- **Areal errors** - the same, for areal (polygon) features.
- **Permitted values** - the full list of approved label combinations, for reference.

In the error tables, each row is checked in three ways, shown as `ok` or a message telling you what's wrong:
- does the **Industry** label match an approved value?
- does the **Disturbance** label match an approved value?
- does the **combination** of the two match an approved pairing?

**2. Edit corrections** - Click directly on an Industry or Disturbance value in the error tables to fix it. The row re-checks itself as soon as you confirm the change and drops off the list once it passes. Your corrections are kept with the rest of your session; download them with **Export reviewed GeoPackage** at the top right.

<hr>

### Finding and removing overlaps (Check overlaps tab)

This section looks for features that sit on top of one another - either exact duplicates (two features with the same shape) or partial overlaps (features that share only part of their area) - and lets you remove the extras.

It works on the **same GeoPackage you uploaded on the View features tab**, so there is nothing new to upload here.

**1. View overlaps**

- **Layer to check** - choose **Linear disturbances** or **Areal disturbances**.
- Click **Calculate and view overlaps**. The app checks every feature against every other feature in that layer and shows the result on the map and in the tables:
  - **Map** - the study area boundary is outlined in blue, and features are coloured red (exact duplicate), orange (partial overlap) or blue (no overlap), with a legend in the bottom-right corner.
  - **Overlap summary** - counts of how many exact duplicates and partial overlaps were found, split by whether their attributes also match.
  - **Overlapping feature attributes** - one row per overlapping feature. Features that overlap each other share an **Overlap id** and are labelled as an *Exact* or *Partial* group. Click any row to outline that whole group on the map in bright blue and zoom to it.

**2. Fix overlaps**

- **Include partial overlaps** - when ticked, both exact duplicates and partial overlaps are cleaned up. Untick it to remove only exact duplicates.
- **Only fix if attributes identical** - when ticked, features are only treated as duplicates if *all* of their attribute values also match, not just their shape.
- Click **Remove selected overlaps**. Within each cluster of overlapping features the first one is kept and the rest are marked for removal. Marked features turn grey on the map, the summary gains an **After** column, and the attribute table gains a **Kept / Removed** status.

**3. Save changes**

Marked features aren't deleted yet - they are removed from the layer when you click **Export reviewed GeoPackage** at the top right, which also carries your attribute edits. The count of features marked for removal is shown next to that button. Nothing is changed in your original file.

- **Include overlap columns** - when ticked, the exported linear and areal layers gain two extra fields, **Overlap_id** and **Overlap_type**, taken from the most recent overlap check you ran on each layer. Features that weren't part of any overlap are left blank. Leave it unticked to keep the exported layers exactly as they were.

<hr>

### What your GeoPackage needs to contain

Your `.gpkg` file should include three layers:

- **A study area layer** - a single polygon outlining the boundary of the area you're working in (e.g. a watershed or region).
- **A linear disturbances layer** - line features such as roads, trails, or seismic lines.
- **An areal disturbances layer** - polygon features such as well pads, clearings, or borrow pits.

Each feature in the linear and areal layers should have two text labels attached to it:
- **TYPE_INDUSTRY** - the industry responsible, e.g. *Mining*, *Transportation*.
- **TYPE_DISTURBANCE** - the type of disturbance, e.g. *Access Road*, *Drill Pad*.

<hr>

### Getting started with sample data

If you'd like to try the tool before using your own data, these are available on GitHub:

- A [demo GeoPackage](https://github.com/beaconsproject/disturbance_validation/tree/main/www) to explore how the tool works.
- A [template CSV of approved Industry and Disturbance labels](https://github.com/beaconsproject/disturbance_validation/blob/main/www/yg_industry_disturbance_types.csv), based on Yukon Government's standard values.

<hr>

### Quick glossary

- **GeoPackage (`.gpkg`)** - a single file format that can hold multiple map layers at once.
- **Layer** - one set of map features, e.g. all your linear disturbances.
- **Feature** - one individual item on the map, e.g. a single road segment or a single well pad.
- **Attribute** - a piece of information attached to a feature, like a label or category (shown in the tables and cards as columns).
- **Exact duplicate** - two or more features that have exactly the same shape and position.
- **Partial overlap** - two features that share only part of their area, rather than matching exactly.
