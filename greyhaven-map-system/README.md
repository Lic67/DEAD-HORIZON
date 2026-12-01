# GREYHAVEN MAP SYSTEM — prototype v2

Standalone static map console isolated on branch `greyhaven-map-system`.

## Features
- Leaflet map using a local SVG base artwork and local X/Y coordinate system
- Layer visibility, color, opacity, lock, rename, delete, arrow and drag-and-drop reorder with stable map panes
- Marker placement with layer selection, faction, category, description and optional image URL
- Marker/NPC/territory inspection and editing
- Territory polygons, including image URL, notes, faction ownership and selectable target layer
- Map locate actions: zoom to polygon bounds or jump to placed object coordinates
- Dedicated NPC placement mode with on-map coordinates and role/image fields
- Coordinate validation when editing map objects
- Search, faction and object-type filters
- JSON import/export and NPC registry import
- Browser local storage
- Responsive layout/mobile controls

## Hosting
Deployment is intentionally isolated from the main DEAD-HORIZON website. Do not configure this branch to overwrite the main Pages deployment.

## Data and privacy
Data currently lives in browser localStorage and is NOT synchronized, encrypted, or protected by authentication. Export backups. Do not enter sensitive secrets or private master notes. No external basemap tile service is used.


## Original Greyhaven cartography

The map editor now uses a self-contained SVG artwork at `map-art.svg` and Leaflet's simple image coordinate system. It does not request OpenStreetMap, Carto, Esri, or real-world geospatial tiles. The base is a self-contained dark-green SVG vector map traced from the user's approved seven-district Greyhaven reference. It contains independent district shapes, road and bridge linework, coastline strokes, and Russian district labels. The editor uses a 1536×1536 local coordinate plane, not latitude/longitude. X increases from left to right; Leaflet's Y coordinate increases from the bottom edge upward. Older saved coordinates are migrated to the current coordinate plane automatically. A legacy raster override stored under `greyhaven_map_art_data` is cleared at startup so the former paper map cannot reappear. No external basemap or real-world city data is used.


## ZIP bundle import (single-file workflow)

The Data tab accepts a ZIP archive containing a root-level `greyhaven-bundle.json` (also accepts `bundle.json` or `manifest.json`). Example:

```json
{
  "version": 1,
  "name": "Greyhaven content update",
  "layers": [
    {"id": "buildings", "name": "ЗДАНИЯ", "color": "#c5a36a", "opacity": 0.8, "visible": true}
  ],
  "portraitAtlas": "assets/npc-portraits.jpg",
  "npcs": [
    {
      "id": "npc-001",
      "name": "Example NPC",
      "faction": "Железный дозор",
      "role": "Дозорный",
      "description": "Описание персонажа",
      "lat": 240,
      "lng": 520,
      "layer": "npcs",
      "portraitIndex": 0
    }
  ],
  "markers": [],
  "zones": []
}
```

- Optional image files can be stored in the ZIP and referenced by `imageAsset`, e.g. `"imageAsset": "assets/warehouse.jpg"`.
- `portraitAtlas` points to a local image in the ZIP. The atlas is stored locally in this browser and used for NPC `portraitIndex` values (the current atlas layout is 5 columns by 7 rows).
- Layers are added if their IDs do not already exist. Existing layer settings are not overwritten.
- Objects are merged by ID when supplied, otherwise by name; existing object IDs are preserved.
- Supported bundle collections: `npcs`, `markers`, `zones`, and `roads`, plus thematic marker collections `buildings`, `locations`, `loot`, `resources`, `events`, and `factionObjects`. Roads are true polylines, not point markers: each road needs `points: [[Y, X], [Y, X], ...]` with at least two points. Territory contours need at least three points. Coordinates use the editor's local image system (Y: 0–1206, X: 0–1305), not geographic latitude/longitude. Set `mapSize: {"width": 1536, "height": 1536}` in new bundles to prevent legacy-coordinate scaling.
- Import is additive/update-oriented. Back up the map before importing large updates. Browser storage limits still apply.


## Road line example

```json
{
  "collections": {
    "roads": [
      {
        "id": "industrial-main-road",
        "name": "Промышленная магистраль",
        "category": "МАГИСТРАЛЬ",
        "layer": "roads",
        "width": 4,
        "points": [[420, 180], [435, 330], [470, 510]]
      }
    ]
  }
}
```

The coordinates above are only an illustrative schema example, not canonical Greyhaven geography. Do not import sample coordinates into the production map.


## Default thematic layers

The editor migrates existing browser data forward and ensures these layers exist without deleting user layers: `zones`, `roads`, `buildings`, `locations`, `loot`, `resources`, `events`, `factionObjects`, `npcs`, and `factions`. Layer rows can be reordered by drag-and-drop or the arrow controls. The base street network is controlled by the `roads` layer; any roads drawn by the user remain editable map objects. Each layer has its own Leaflet pane; markers, territory polygons, and route polylines follow the same visibility and stacking rules.


### Canonical map image in ZIP bundles

A bundle manifest may include `mapImage` with a path to a JPG, JPEG, PNG, WebP, GIF, or SVG asset inside the ZIP. Legacy `mapImage` fields are ignored: the map background is now the canonical repository SVG and cannot be replaced by an imported raster. `mapSize` must describe the coordinate dimensions used by the bundled NPCs, markers, zones, and roads; the importer scales them to the editor's current 1536×1536 map canvas.


## Canonical Greyhaven content seed

On first load after the vector-map update, the editor adds the seven district polygons as editable territory objects, adds the separate vector road overlay with 440 traced road and bridge segments, adds 21 faction and city-service reference markers, and adds 12 supplemental independent survivors, traders, mutants, and false-NPC records. Existing NPC records are retained; their old coordinates are replaced once with distributed points inside the district associated with their faction. The existing portrait atlas remains supported through `portraitIndex` as a fallback when an NPC does not have a direct image URL. The faction distribution is: Iron Watch—Northwest Contour; Kurogane—Northern Plateau coastal area; Last Light—Central District; Crimson Pack—Southwest Sector; Jade Lantern—Eastern Shore; independent records—West District and Southern Port. The Southern Port remains a neutral zone with no dominant faction. The one-time NPC placement marker is stored in the browser state to avoid moving NPCs again after a user edits their positions.


## Supplemental visual assets

The 12 supplemental NPC records receive dedicated portraits from `npc-extra-portraits.svg` (4×3 atlas): four independent survivors, three traders, three mutants, and two false-NPC anomalies. The original 35-NPC portrait atlas remains available through the existing `portraitIndex` fallback. City landmarks use category-specific external SVG symbols from `map-icons.svg` for hospitals, medical points, markets, fuel, warehouses, police, fire, schools, water, power, transport, workshops, community sites, and faction bases.
