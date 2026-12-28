# Gathering effect media

Twelve original white alpha masks are tinted and layered at runtime: EffectHalo, EffectWisp, EffectMote, EffectRune1/2/3, EffectBloom, EffectCorona, EffectSeal, EffectBeam, EffectDiamond and EffectVortex. All are uncompressed 512×512 32-bit straight-alpha TGA, loaded with trilinear filtering.

The authoritative CoreGraphics generator is scripts/render_effect_media.swift. Compile it on macOS and run it from the project root, passing Recolte/Media as the destination. Nine styles reuse these masks with clamped additive alpha, resource colour and pale highlights. No external helper is used at runtime.

The PNG in assets/previews renders actual texture masks and Lua poses outside the game, using illustrative resource silhouettes. The addon uses only its own media and native game resource icons.
