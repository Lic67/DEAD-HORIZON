# GREYHAVEN MAP SYSTEM — prototype v2

Standalone static map console isolated on branch `greyhaven-map-system`.

## Features
- Leaflet map using OpenStreetMap tiles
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
Data currently lives in browser localStorage and is NOT synchronized, encrypted, or protected by authentication. Export backups. Do not enter sensitive secrets or private master notes. OSM tile service usage limits and attribution apply.
