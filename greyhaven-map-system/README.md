# GREYHAVEN MAP SYSTEM — prototype v2

Standalone static map console isolated on branch `greyhaven-map-system`.

## Features
- Leaflet map using a local SVG base artwork and local X/Y coordinate system
- Layer visibility, color, opacity, lock, rename, delete, reorder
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

The map editor now uses a self-contained SVG artwork at `map-art.svg` and Leaflet's simple image coordinate system. It does not request OpenStreetMap, Carto, Esri, or real-world geospatial tiles. Coordinates are local image coordinates (Y: 0–1180, X: 0–1280), not latitude/longitude. The visible map is a first coded cartographic draft informed by the archived Greyhaven district-map reference; its district and road geometry must be checked against the canonical source before it is treated as an exact final trace.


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
- Supported bundle collections: `npcs`, `markers`, `zones`, and `roads`, plus thematic marker collections `buildings`, `locations`, `loot`, `resources`, `events`, and `factionObjects`. Roads are true polylines, not point markers: each road needs `points: [[Y, X], [Y, X], ...]` with at least two points. Territory contours need at least three points. Coordinates use the editor's local image system (Y: 0–1180, X: 0–1280), not geographic latitude/longitude.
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
