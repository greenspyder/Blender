# Hand model credits

`hands_vr.fbx` and `hands_vr_base_color.png`: "Free Pack - VR Hands
(Rigged)" by PolyOne Studio (@polyone) on Sketchfab, licensed under
Creative Commons Attribution 4.0 (CC BY 4.0).
https://sketchfab.com/3d-models/free-pack-vr-hands-rigged-b3b8309e59c748e3956531c8f57dd233

The files are used unmodified. ROSE only reads them
(`gameplay/procedural_hands.gd`, `make_sketchfab_hand`) and, at run time,
hides one hand by collapsing its root bone, tints the material to the
game's skin tone, and curls the finger bones. The texture is imported
but the FBX material does not bind it; the skin tone comes from the tint.
