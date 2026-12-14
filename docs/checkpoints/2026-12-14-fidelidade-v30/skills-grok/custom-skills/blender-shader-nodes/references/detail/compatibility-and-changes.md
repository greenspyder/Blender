# Render Compatibility and 4.x/5.0 Changes — Full Detail

Open when: a node works in one engine but not the other, or checking what is new/deprecated in Blender 4.x–5.0. Source: `node_reference.md` compatibility and new-features sections.

## Render Engine Compatibility

| Feature | Cycles | EEVEE (Next) |
|---|---|---|
| Principled BSDF | Full support | Full support |
| Metallic BSDF | Full support | Full support |
| Subsurface Scattering | Full (Random Walk) | Approximated (screen-space) |
| Shader to RGB | Not supported | Supported (toon/NPR workflows) |
| Bevel node | Supported | Not supported |
| Raycast node | Supported | Not supported |
| Ray Portal BSDF | Supported | Not supported |
| Toon BSDF | Supported | Not supported |
| OSL Script | Supported (CPU + GPU in 4.x+) | Not supported |
| Specular BSDF (EEVEE) | Not supported | Supported |
| Volume rendering | Full volumetrics | Basic support |
| Adaptive Displacement | Supported (Experimental) | Not supported (use Normal Map) |

### EEVEE Specific Limitations
- Diffuse BSDF: Roughness not supported (Lambertian only)
- Glossy BSDF: Only GGX distribution
- No true volumetric shadows (approximated)
- Max 8 Object/Instancer attributes per material
- Max 512 View Layer attributes per scene

## Blender 4.x/5.0 New Shader Features

### New Nodes (4.0+)
| Node | Version | Details |
|---|---|---|
| Sheen BSDF | 4.0 | Standalone velvet/cloth sheen shader (previously only a parameter in Principled BSDF) |
| Ray Portal BSDF | 4.0 | Teleports rays to another location for portals, periscopes, artistic effects (Cycles only) |
| Repeat Zone | 4.0+ | Loop construct for iterative computation in shader graphs |
| Gabor Texture | 4.2 | Anisotropic procedural noise for directional patterns (brushed metal, wood grain, fabric) |
| Metallic BSDF | 4.x | Dedicated metallic shader using complex IOR / edge tint, more physically accurate than Principled BSDF with Metallic=1.0 |
| Volume Coefficients | 4.x/5.0 | Low-level volume node with direct coefficient control over absorption, scattering, emission |
| Radial Tiling | 4.x/5.0 | Tiles textures radially, outputs segment coordinates for radially symmetric patterns |
| Closure Zone | 5.0 | New closure encapsulation system for modular shader building |
| Bundle Nodes | 5.0 | Combine Bundle, Separate Bundle, Join Bundle for grouped data passing |
| Evaluate Closure | 5.0 | Evaluates closures created by Closure Zones |

### Significant Changes
- **Principled BSDF**: Major refactor in 4.0 with new socket layout, renamed inputs (Subsurface Weight replaces Subsurface, Coat replaces Clearcoat), improved energy conservation
- **Mix node** (`ShaderNodeMix`): Replaced legacy MixRGB node with unified float/vector/color/rotation mixing
- **Combine/Separate Color**: Replaced old Combine/Separate RGB/HSV nodes with unified node supporting RGB, HSV, HSL modes
- **Voronoi Texture**: Gained N-Sphere Radius output and Smooth F1 feature
- **Musgrave Texture**: Fully deprecated (functionality merged into Noise Texture Detail/Roughness/Lacunarity controls)
- **OSL on GPU**: Expanded GPU support for OSL scripts in Cycles
- **EEVEE Next**: New EEVEE rendering engine in 4.x/5.0 supports more shader nodes than legacy EEVEE
