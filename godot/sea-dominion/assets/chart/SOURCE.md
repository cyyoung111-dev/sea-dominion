## Daylight chart
The coast mask rasterizes every original campaign coastline ring in data/world_land.json.
Each vertex is placed at the original normalized coordinate. The original harbor positions
and route logic are unchanged. Rasterization avoids runtime triangulation rejecting the
936-vertex Eurasia/Africa ring. Hand-painted atlas styling uses non-navigational gradients
and noise; the tint is artistic, not actual elevation or political territory. The optional
soft relief grain reuses legacy-relief.png from the original Sea Dominion v0.9090 terrainTexture
(c070824486ce104c74e6cf82eca5c712268db500).

Build tool: `python scripts/tools/build_daylight_atlas.py` (Pillow and NumPy). The game loads the committed WebP directly; Python is not needed to play or export it.
