# Blender 5.0 Shader Nodes — Reference

Approximately 95 shader node implementations across 8 top-level categories (§1–8) plus utility/group nodes (§9), supported in both Cycles and EEVEE with the exceptions noted under Compatibility. This page is the index used every session; full per-node input/output tables live in the detail files listed at the end.

**Socket types:** Shader (Closure), Color (RGBA), Float, Vector, Normal, String, Image, Object.

## How to use this reference

- Find a node by category below; the name is followed by its Python type string (`bl_idname`).
- For a node's full inputs, outputs, modes and defaults, open the detail file for its category.
- Watch for three look-alike type strings: `ShaderNodeMix` is the unified value/color/vector Mix; `ShaderNodeMixShader` blends two shader closures; `ShaderNodeAddShader` adds closures. They are distinct nodes.
- Color Ramp (`ShaderNodeValToRGB`), Combine/Separate Color (`ShaderNodeCombineColor` / `ShaderNodeSeparateColor`), and Shader to RGB (`ShaderNodeShaderToRGB`) sit between the Color and Converter categories in Blender's menus. They are defined once, under Color (§5).
- `ShaderNodeRGB` is one node ("RGB / Color", a constant color picker).

## 1. Input nodes

Ambient Occlusion `ShaderNodeAmbientOcclusion` · Attribute `ShaderNodeAttribute` · Bevel `ShaderNodeBevel` (Cycles only) · Camera Data `ShaderNodeCameraData` · RGB/Color `ShaderNodeRGB` · Curves Info `ShaderNodeHairInfo` · Fresnel `ShaderNodeFresnel` · Geometry `ShaderNodeNewGeometry` · Layer Weight `ShaderNodeLayerWeight` · Light Path `ShaderNodeLightPath` · Object Info `ShaderNodeObjectInfo` · Particle Info `ShaderNodeParticleInfo` · Point Info `ShaderNodePointInfo` · Tangent `ShaderNodeTangent` · Texture Coordinate `ShaderNodeTexCoord` · UV Map `ShaderNodeUVMap` · Value `ShaderNodeValue` · Color Attribute `ShaderNodeVertexColor` · Volume Info `ShaderNodeVolumeInfo` · Wireframe `ShaderNodeWireframe` · UV Along Stroke `ShaderNodeUVAlongStroke` (Line Style shading only) · Raycast `ShaderNodeRaycast` (Cycles only)

Key outputs: Geometry gives Position, Normal, Tangent, True Normal, Incoming, Parametric, Backfacing, Pointiness and a random value per island. Light Path gives ray-type booleans (Is Camera/Shadow/Diffuse/Glossy/Singular/Reflection/Transmission) plus Ray Length and Ray Depth. Texture Coordinate gives Generated, Normal, UV, Object, Camera, Window and Reflection coordinates.

## 2. Output nodes

Material Output `ShaderNodeOutputMaterial` (Surface, Volume, Displacement) · Light Output `ShaderNodeOutputLight` · World Output `ShaderNodeOutputWorld` · AOV Output `ShaderNodeOutputAOV` (Arbitrary Output Variables) · Line Style Output `ShaderNodeOutputLineStyle`

## 3. Shader nodes (BSDFs and closures)

Principled BSDF `ShaderNodeBsdfPrincipled` · Diffuse `ShaderNodeBsdfDiffuse` · Glossy `ShaderNodeBsdfGlossy` · Glass `ShaderNodeBsdfGlass` · Metallic `ShaderNodeBsdfMetallic` · Refraction `ShaderNodeBsdfRefraction` · Translucent `ShaderNodeBsdfTranslucent` · Transparent `ShaderNodeBsdfTransparent` · Sheen `ShaderNodeBsdfSheen` · Subsurface Scattering `ShaderNodeSubsurfaceScattering` · Emission `ShaderNodeEmission` · Hair `ShaderNodeBsdfHair` · Principled Hair `ShaderNodeBsdfHairPrincipled` · Toon `ShaderNodeBsdfToon` · Volume Absorption `ShaderNodeVolumeAbsorption` · Volume Scatter `ShaderNodeVolumeScatter` · Principled Volume `ShaderNodeVolumePrincipled` · Volume Coefficients `ShaderNodeVolumeCoefficients` · Ray Portal `ShaderNodeBsdfRayPortal` (Cycles only) · Mix Shader `ShaderNodeMixShader` · Add Shader `ShaderNodeAddShader` · Holdout `ShaderNodeHoldout` · Background `ShaderNodeBackground` · Specular BSDF (EEVEE) `ShaderNodeEeveeSpecular` (EEVEE only)

### Principled BSDF — the default surface shader

All-in-one physically-based shader, fully supported in both engines. Input groups: **Surface** (Base Color, Metallic, Roughness, IOR, Alpha, Normal, Weight), **Subsurface** (Weight, Radius, Scale, IOR, Anisotropy), **Specular** (Specular IOR Level, Specular Tint, Anisotropic, Anisotropic Rotation, Tangent), **Transmission** (Transmission Weight), **Coat** (Coat Weight/Roughness/IOR/Tint, Coat Normal), **Sheen** (Sheen Weight/Roughness/Tint), **Emission** (Emission Color/Strength).

Defaults that matter most: Base Color (0.8, 0.8, 0.8), Metallic 0.0, Roughness 0.5, IOR 1.5, Alpha 1.0; Subsurface Weight 0.0, Radius (1, 0.2, 0.1), Scale 0.05, IOR 1.4; Specular IOR Level 0.5; Coat Roughness 0.03, Coat IOR 1.5; Sheen Roughness 0.5; Emission Strength 1.0. Every layer defaults to weight 0.0 (off) except the surface itself. Full per-input defaults are in the detail file.

Since the 4.0 refactor, inputs are named "Subsurface Weight" (not "Subsurface") and "Coat …" (not "Clearcoat …"), with improved energy conservation.

### Other shaders in one line each

Diffuse is Lambertian (Color, Roughness, Normal). Glossy offers GGX, Beckmann, Ashikhmin-Shirley and Multi-GGX distributions with anisotropy. Glass combines reflection and refraction. Metallic BSDF (4.x) uses a complex IOR and Edge Tint and is more physically accurate for metals than Principled with Metallic = 1.0. Refraction is pure refraction; Translucent is diffuse transmission; Transparent is pure transparency with no refraction. Sheen BSDF (4.0) is a standalone micro-surface shader for cloth/dust, formerly only a Principled parameter. Subsurface Scattering suits skin, wax and marble. Emission emits light (Color, Strength). Hair BSDF and Principled Hair BSDF handle reflection + transmission in hair, the latter with melanin, radial roughness and coat controls. Toon BSDF is non-photorealistic (Diffuse or Glossy component, Size, Smooth) and is Cycles-only in practice (see Compatibility). Volume Absorption/Scatter and Principled Volume cover media; Volume Coefficients (4.x/5.0) gives low-level direct control over absorption, scattering and emission coefficients. Ray Portal BSDF teleports a ray to another location/direction for portals and periscopes (Cycles only). Holdout makes a surface transparent in the render while blocking light. Background is the world shader (Color, Strength). Specular BSDF (EEVEE) gives direct control over specular color and exists only in EEVEE.

## 4. Texture nodes

Image Texture `ShaderNodeTexImage` (Interpolation, Projection, Extension) · Environment Texture `ShaderNodeTexEnvironment` (HDR/EXR for world lighting) · Sky Texture `ShaderNodeTexSky` (Preetham, Hosek-Wilkie, Nishita; sun direction, turbidity) · Noise Texture `ShaderNodeTexNoise` (Vector, Scale, Detail, Roughness, Lacunarity, Distortion; outputs Fac, Color) · Voronoi Texture `ShaderNodeTexVoronoi` (F1, F2, Smooth F1, Distance to Edge, N-Sphere Radius) · Wave Texture `ShaderNodeTexWave` (bands or rings) · Magic Texture `ShaderNodeTexMagic` · Checker Texture `ShaderNodeTexChecker` · Brick Texture `ShaderNodeTexBrick` · Gradient Texture `ShaderNodeTexGradient` (Linear, Quadratic, Easing, Diagonal, Spherical, Radial) · White Noise Texture `ShaderNodeTexWhiteNoise` (1D–4D; outputs Value, Color) · Gabor Texture `ShaderNodeTexGabor` (directional anisotropic noise; brushed metal, wood grain, fabric) · IES Texture `ShaderNodeTexIES` (photometric light profiles) · Point Density `ShaderNodeTexPointDensity` (texture from point-cloud density)

Musgrave Texture `ShaderNodeTexMusgrave` is **deprecated since 4.x**: its fBm, Multifractal, Hetero Terrain, Hybrid and Ridged modes were merged into Noise Texture's Detail/Roughness/Lacunarity controls. Use Noise Texture for new work.

## 5. Color nodes

Mix Color `ShaderNodeMix` (Mix, Darken, Multiply, Screen, Dodge, Burn, Add, Subtract, Overlay, Soft Light, Linear Light, Difference, Exclusion, Hue, Saturation, Value, Color) · Color Ramp `ShaderNodeValToRGB` · RGB Curves `ShaderNodeRGBCurve` (per-channel R/G/B/Combined) · Invert Color `ShaderNodeInvert` · Hue/Saturation/Value `ShaderNodeHueSaturation` · Brightness/Contrast `ShaderNodeBrightContrast` · Gamma `ShaderNodeGamma` · Light Falloff `ShaderNodeLightFalloff` (Quadratic, Linear, Constant attenuation) · Shader to RGB `ShaderNodeShaderToRGB` (EEVEE only; enables toon/NPR shading) · Combine Color `ShaderNodeCombineColor` (RGB, HSV, HSL) · Separate Color `ShaderNodeSeparateColor` (RGB, HSV, HSL)

`ShaderNodeMix` also serves as the Float/Vector/Rotation Mix (see §7).

## 6. Vector nodes

Bump `ShaderNodeBump` (Strength, Distance, Height, Normal) · Displacement `ShaderNodeDisplacement` (Height, Midlevel, Scale, Normal) · Vector Displacement `ShaderNodeVectorDisplacement` (Object, World or Tangent space) · Normal `ShaderNodeNormal` (fixed direction plus dot product) · Normal Map `ShaderNodeNormalMap` (Tangent, Object, World, Blender Object, Blender World spaces) · Vector Transform `ShaderNodeVectorTransform` (World, Object, Camera) · Vector Curves `ShaderNodeVectorCurve` · Vector Math `ShaderNodeVectorMath` · Vector Rotate `ShaderNodeVectorRotate` (Axis Angle, X/Y/Z Axis, Euler) · Mapping `ShaderNodeMapping` (Point, Texture, Vector, Normal; Location, Rotation, Scale) · Radial Tiling `ShaderNodeRadialTiling` (radial texture tiling, outputs segment coordinates)

The full Vector Math operation list is in the detail file.

## 7. Converter nodes

Math `ShaderNodeMath` · Combine XYZ `ShaderNodeCombineXYZ` · Separate XYZ `ShaderNodeSeparateXYZ` · Map Range `ShaderNodeMapRange` (Linear, Stepped, Smooth Step, Smoother Step) · Float Curve `ShaderNodeFloatCurve` · Clamp `ShaderNodeClamp` (Min Max or Range) · RGB to BW `ShaderNodeRGBToBW` · Blackbody `ShaderNodeBlackbody` (Kelvin temperature to RGB) · Wavelength `ShaderNodeWavelength` (nanometres to RGB) · Mix `ShaderNodeMix` (Float, Vector, Color, Rotation modes)

Plus the four cross-listed nodes defined in §5: Color Ramp, Combine Color, Separate Color, Shader to RGB. The full Math operation list is in the detail file.

## 8. Script node

Script `ShaderNodeScript` — Open Shading Language (OSL). Cycles only (CPU, and GPU in recent 4.x+ versions); not supported in EEVEE.

## 9. Utility and group nodes

Repeat Zone (looping construct for iterative shader computation, 4.0+) · Closure Zone (encapsulates a shader closure for modular reuse, new in 5.0) · Evaluate Closure (evaluates a Closure Zone's closure, new in 5.0) · Combine Bundle / Separate Bundle / Join Bundle (group multiple values into a bundle and back, new in 5.0) · Menu Switch `GeometryNodeMenuSwitch` (menu-driven switch between inputs) · Node Group (user-defined reusable groups) · Frame `NodeFrame` (visual grouping) · Reroute `NodeReroute` (routes a connection through a point for cleaner graphs)

## Render engine compatibility

Principled BSDF and Metallic BSDF have full support in both engines. Cycles-only: Bevel, Raycast, Ray Portal BSDF, Toon BSDF, and OSL Script (CPU + GPU in 4.x+); Cycles also gives full Random Walk subsurface scattering, full volumetrics, and experimental Adaptive Displacement, where EEVEE (Next) approximates subsurface scattering screen-space, offers basic volumetrics, and has no Adaptive Displacement (use Normal Map). EEVEE-only: Shader to RGB (toon/NPR) and Specular BSDF (EEVEE). EEVEE limits: Diffuse BSDF roughness ignored (Lambertian only), Glossy BSDF GGX only, no true volumetric shadows, at most 8 Object/Instancer attributes per material and 512 View Layer attributes per scene. EEVEE Next (4.x/5.0) supports more shader nodes than legacy EEVEE. The full per-feature table is in the detail file.

## What's new in 4.x / 5.0

New nodes: Sheen BSDF and Ray Portal BSDF (4.0, the latter Cycles-only); Repeat Zone (4.0+); Gabor Texture (4.2); Metallic BSDF (4.x, complex IOR / edge tint); Volume Coefficients and Radial Tiling (4.x/5.0); Closure Zone, Evaluate Closure and the Bundle nodes Combine/Separate/Join Bundle (5.0). Changed: Principled BSDF refactored in 4.0 (socket layout, "Subsurface Weight" and "Coat" naming, better energy conservation); Mix (`ShaderNodeMix`) replaced MixRGB; Combine/Separate Color unified RGB/HSV/HSL; Voronoi gained the N-Sphere Radius output and Smooth F1; Musgrave deprecated into Noise Texture; OSL gained expanded GPU support in Cycles.

## Detail Files

- `references/detail/input-output-nodes.md` — full §1–2 tables: every Input node (type string, outputs) and Output node. Open with `muse.read` when checking an input node's outputs or engine limits.
- `references/detail/shader-bsdf-nodes.md` — full §3 table plus the complete Principled BSDF input reference (every input, type, default and description, grouped by Surface/Subsurface/Specular/Transmission/Coat/Sheen/Emission). Open when choosing a BSDF, wiring its inputs, or checking a Principled default.
- `references/detail/texture-color-vector-nodes.md` — full §4–6 tables: texture nodes with modes/inputs, color nodes with blend modes, and vector nodes including the full Vector Math operation list. Open when checking texture inputs/outputs, color modes, or vector operations.
- `references/detail/converter-script-utility-nodes.md` — full §7–9 tables: converter nodes with the complete Math operation list, the OSL Script node, and utility/group nodes (Repeat/Closure Zones, Bundles, Menu Switch, Frame, Reroute). Open for Math operations, converters, or group/zone nodes.
- `references/detail/compatibility-and-changes.md` — full Cycles vs EEVEE (Next) compatibility table, EEVEE limitations, and the complete 4.x/5.0 new-node and change lists with versions. Open when a node behaves differently per engine or when checking what changed in 4.x/5.0.
