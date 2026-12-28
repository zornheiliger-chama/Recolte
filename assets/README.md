# Récolte media sources

Original vector artwork authored for the approved Récolte visual design. The eleven SVGs render the gold-framed banner, faction colour backgrounds, compass, needle, buttons and icon border. Text, resource icons and faction emblems are supplied at runtime by the addon and client, rather than baked into artwork.

The installable addon loads the corresponding `Recolte/Media/*.tga` files. Banners are 2048×512 with transparent vertical padding; the UI samples the middle 80%. Compass, needle and icon border are 512×512; button artwork is 512×128. StatusDot is a 128×128 white circular alpha mask tinted at runtime with the progression colour. It has no button background or border. All files are uncompressed 32-bit true-color TGA with straight alpha and power-of-two dimensions, loaded using trilinear filtering.

To regenerate on macOS, compile `scripts/render_media.swift` with Swift and AppKit, then pass each SVG and its destination TGA path. The Python release builder packages the already generated TGA files; players do not need Swift or SVG support.


The gathering effects use twelve original Effect*.tga masks. See effects/README.md and scripts/render_effect_media.swift for their reproducible source. The nine-style board is in previews/Recolte_Effets_Visuels.png.
