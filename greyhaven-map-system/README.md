# GREYHAVEN MAP SYSTEM — prototype v2

Standalone static map console isolated on branch `greyhaven-map-system`.

## Features
- Leaflet map using OpenStreetMap tiles
- Layer visibility, color, opacity, lock, rename, delete, reorder
- Marker placement, editing, popup and deletion
- Basic NPC entries and map pinning
- JSON import/export
- Browser local storage
- Responsive layout

## Hosting
GitHub Pages workflow included. Requires Pages to be enabled in repository settings (Settings > Pages > Build and deployment > GitHub Actions).

## Important
Data currently lives in browser localStorage and is NOT synchronized, encrypted, or protected by authentication. Export backups. Do not enter sensitive secrets or private master notes. OSM tile service usage limits and attribution apply.