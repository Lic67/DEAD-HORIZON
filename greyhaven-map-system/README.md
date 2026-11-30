# GREYHAVEN MAP SYSTEM — prototype

An experimental standalone map console developed as a separate branch in DEAD-HORIZON.

## Prototype features
- Leaflet + OpenStreetMap base layer
- Layer visibility toggles and layer creation/removal
- Marker placement, popup, deletion
- JSON export/import
- Browser-local persistence (localStorage)
- Responsive sidebar layout

## Run
Open `index.html` in a browser. Network access is required for Leaflet and map tiles.

## Important limitations
- This is a prototype, not yet deployed to GitHub Pages.
- Data is stored locally in the current browser; it is not synchronized or secured.
- Do not use this prototype to store secrets or master-only information.
- Map attribution and OpenStreetMap tile usage policies apply.
- This project branch does not alter main.

## Next
Improve editing UX, layer sorting/color/opacity, mobile interactions, authentication and persistent backend, then deploy after testing.