# Récolte for Taurens · Assets

`taurens/concepts` contains three generated UI design illustrations with fictional data, not game screenshots. Direction 03, Guardians of the Plains, has been selected.

`taurens/svg` contains original vector UI assets authored for the functional prototype. The shared Button, Control and IconFrame are retained from Récolte 0.6.2; the Tauren banner, compass, arrow, window and totem are new. No textures from another addon are copied. The game loads their straight-alpha TGA exports from RecolteTaurens/Media. Render with scripts/render_media.swift.

The selected direction is implemented with painted production frames in taurens/art (original generated textures derived from concept 03). Their uncompressed straight-alpha TGA exports are used for the window, banner and compass. The ivory arrow and shared controls retain their original vector sources. The client draws all text and interactive controls. In-game visual validation is still required.
