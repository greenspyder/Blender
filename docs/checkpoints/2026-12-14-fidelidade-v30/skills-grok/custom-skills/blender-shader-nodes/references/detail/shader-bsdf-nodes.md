# Shader / BSDF Nodes — Full Detail

Open when: choosing a BSDF/closure, checking its inputs, or looking up Principled BSDF defaults. Source: `node_reference.md` §3 and Principled detailed tables (Blender 5.0).

## Shader Nodes (BSDFs and Closures)

| Node | Type String | Description |
|---|---|---|
| Principled BSDF | ShaderNodeBsdfPrincipled | All-in-one physically-based shader. Inputs: Base Color, Metallic, Roughness, IOR, Transmission, Subsurface Weight/Radius/Scale/IOR/Anisotropy, Specular IOR Level/Tint, Anisotropic/Rotation, Coat Weight/Roughness/IOR/Tint, Sheen Weight/Roughness/Tint, Emission Color/Strength, Alpha, Normal, Coat Normal, Tangent |
| Diffuse BSDF | ShaderNodeBsdfDiffuse | Lambertian diffuse reflection. Inputs: Color, Roughness, Normal |
| Glossy BSDF | ShaderNodeBsdfGlossy | Specular/glossy reflection (GGX, Beckmann, Ashikhmin-Shirley, Multi-GGX). Inputs: Color, Roughness, Anisotropy, Rotation, Normal, Tangent |
| Glass BSDF | ShaderNodeBsdfGlass | Combined reflection + refraction. Inputs: Color, Roughness, IOR, Normal |
| Metallic BSDF | ShaderNodeBsdfMetallic | Physically-based metallic shader using complex IOR. Inputs: Base Color, Edge Tint, Roughness, Anisotropy, Rotation, Normal, Tangent (4.x) |
| Refraction BSDF | ShaderNodeBsdfRefraction | Pure refraction. Inputs: Color, Roughness, IOR, Normal |
| Translucent BSDF | ShaderNodeBsdfTranslucent | Diffuse transmission through surface. Inputs: Color, Normal |
| Transparent BSDF | ShaderNodeBsdfTransparent | Pure transparency (no refraction). Inputs: Color |
| Sheen BSDF | ShaderNodeBsdfSheen | Micro-surface detail reflection (cloth, dust). Inputs: Color, Roughness, Normal |
| Subsurface Scattering | ShaderNodeSubsurfaceScattering | Light scattering beneath surface (skin, wax, marble). Inputs: Color, Scale, Radius, IOR, Roughness, Anisotropy, Normal |
| Emission | ShaderNodeEmission | Light-emitting surface. Inputs: Color, Strength |
| Hair BSDF | ShaderNodeBsdfHair | Hair/fur shading (reflection + transmission). Inputs: Color, Offset, Roughness U/V, Tangent |
| Principled Hair BSDF | ShaderNodeBsdfHairPrincipled | Physically-based hair shader. Inputs: Color, Melanin/Melanin Redness/Tint, Roughness, Radial Roughness, Coat, IOR, Offset, Random Roughness, Random Color, Random |
| Toon BSDF | ShaderNodeBsdfToon | Non-photorealistic toon shading (Diffuse or Glossy). Inputs: Color, Size, Smooth, Normal |
| Volume Absorption | ShaderNodeVolumeAbsorption | Light absorption within volume. Inputs: Color, Density |
| Volume Scatter | ShaderNodeVolumeScatter | Light scattering within volume. Inputs: Color, Density, Anisotropy |
| Principled Volume | ShaderNodeVolumePrincipled | All-in-one volume shader. Inputs: Color, Color Attribute, Density, Density Attribute, Anisotropy, Absorption Color, Emission Strength, Emission Color, Blackbody Intensity, Temperature, Temperature Attribute |
| Volume Coefficients | ShaderNodeVolumeCoefficients | Low-level volume coefficients for advanced volume control (4.x/5.0) |
| Ray Portal BSDF | ShaderNodeBsdfRayPortal | Teleports rays to another location/direction (Cycles only). Inputs: Color, Position, Direction |
| Mix Shader | ShaderNodeMixShader | Blends two shaders by a factor. Inputs: Fac, Shader, Shader |
| Add Shader | ShaderNodeAddShader | Adds two shader outputs together. Inputs: Shader, Shader |
| Holdout | ShaderNodeHoldout | Makes surface a holdout mask (transparent in render, blocks light) |
| Background | ShaderNodeBackground | World background shader. Inputs: Color, Strength |
| Specular BSDF (EEVEE) | ShaderNodeEeveeSpecular | EEVEE-specific specular shader with direct control over specular color |

## Principled BSDF — Detailed Input Reference

### Surface
| Input | Type | Default | Description |
|---|---|---|---|
| Base Color | Color | (0.8, 0.8, 0.8) | Diffuse/albedo color |
| Metallic | Float | 0.0 | 0 = dielectric, 1 = metal (uses Base Color as specular) |
| Roughness | Float | 0.5 | Microsurface roughness (0 = mirror, 1 = fully rough) |
| IOR | Float | 1.5 | Index of refraction |
| Alpha | Float | 1.0 | Surface opacity (0 = transparent, 1 = opaque) |
| Normal | Vector | - | Surface normal (connect Normal Map or Bump) |
| Weight | Float | 0.0 | Blend weight when layering with other shaders |

### Subsurface
| Input | Type | Default | Description |
|---|---|---|---|
| Subsurface Weight | Float | 0.0 | Amount of subsurface scattering |
| Subsurface Radius | Vector | (1,0.2,0.1) | Per-channel scattering radius (RGB) |
| Subsurface Scale | Float | 0.05 | Scale of subsurface scattering effect |
| Subsurface IOR | Float | 1.4 | IOR for subsurface scattering |
| Subsurface Anisotropy | Float | 0.0 | Direction bias for subsurface scattering |

### Specular
| Input | Type | Default | Description |
|---|---|---|---|
| Specular IOR Level | Float | 0.5 | Specular reflection intensity relative to IOR |
| Specular Tint | Color | White | Tints specular reflection |
| Anisotropic | Float | 0.0 | Amount of anisotropy for specular reflection |
| Anisotropic Rotation | Float | 0.0 | Rotation of anisotropic direction |
| Tangent | Vector | - | Tangent direction for anisotropy |

### Transmission
| Input | Type | Default | Description |
|---|---|---|---|
| Transmission Weight | Float | 0.0 | Amount of light transmitted through surface |

### Coat
| Input | Type | Default | Description |
|---|---|---|---|
| Coat Weight | Float | 0.0 | Clear coat layer intensity |
| Coat Roughness | Float | 0.03 | Roughness of the clear coat layer |
| Coat IOR | Float | 1.5 | IOR of the coat layer |
| Coat Tint | Color | White | Color tint of the coat layer |
| Coat Normal | Vector | - | Normal direction for the coat layer |

### Sheen
| Input | Type | Default | Description |
|---|---|---|---|
| Sheen Weight | Float | 0.0 | Sheen layer intensity (fabric/velvet look) |
| Sheen Roughness | Float | 0.5 | Roughness of sheen reflection |
| Sheen Tint | Color | White | Color of the sheen layer |

### Emission
| Input | Type | Default | Description |
|---|---|---|---|
| Emission Color | Color | Black | Color of emitted light |
| Emission Strength | Float | 1.0 | Intensity of emitted light |
