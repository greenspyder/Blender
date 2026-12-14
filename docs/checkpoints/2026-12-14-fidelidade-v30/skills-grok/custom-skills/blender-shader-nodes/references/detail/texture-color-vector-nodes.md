# Texture, Color and Vector Nodes — Full Detail

Open when: checking texture inputs/outputs, color blending modes, or vector operations. Source: `node_reference.md` §4–6 (Blender 5.0).

## 4. Texture Nodes

| Node | Type String | Description |
|---|---|---|
| Image Texture | ShaderNodeTexImage | Loads and samples an image texture. Settings: Interpolation, Projection, Extension |
| Environment Texture | ShaderNodeTexEnvironment | Loads HDR/EXR environment maps for world lighting |
| Sky Texture | ShaderNodeTexSky | Procedural physically-based sky (Preetham, Hosek-Wilkie, Nishita). Inputs: Sun direction, Turbidity |
| Noise Texture | ShaderNodeTexNoise | Perlin/fBm noise. Inputs: Vector, Scale, Detail, Roughness, Lacunarity, Distortion. Outputs: Fac, Color |
| Voronoi Texture | ShaderNodeTexVoronoi | Voronoi/Worley cell patterns. Modes: F1, F2, Smooth F1, Distance to Edge, N-Sphere Radius. Inputs: Vector, Scale, Detail, Roughness, Lacunarity, Randomness |
| Wave Texture | ShaderNodeTexWave | Procedural bands or rings. Inputs: Vector, Scale, Distortion, Detail, Detail Scale, Detail Roughness, Phase Offset |
| Musgrave Texture | ShaderNodeTexMusgrave | (Deprecated in 4.x+, merged into Noise Texture) fBm, Multifractal, Hetero Terrain, Hybrid, Ridged — use Noise Texture instead |
| Magic Texture | ShaderNodeTexMagic | Psychedelic turbulent patterns. Inputs: Vector, Scale, Distortion |
| Checker Texture | ShaderNodeTexChecker | Checkerboard pattern. Inputs: Vector, Color1, Color2, Scale |
| Brick Texture | ShaderNodeTexBrick | Procedural brick wall pattern. Inputs: Vector, Color1, Color2, Mortar, Scale, Mortar Size, etc. |
| Gradient Texture | ShaderNodeTexGradient | Gradient patterns (Linear, Quadratic, Easing, Diagonal, Spherical, Radial) |
| White Noise Texture | ShaderNodeTexWhiteNoise | Per-point random values. Dimensions: 1D, 2D, 3D, 4D. Outputs: Value, Color |
| Gabor Texture | ShaderNodeTexGabor | Directional anisotropic noise (4.2). Inputs: Vector, Scale, Frequency, Anisotropy, Orientation |
| IES Texture | ShaderNodeTexIES | IES light distribution profile for photometric lights |
| Point Density | ShaderNodeTexPointDensity | Generates texture from point cloud density (particles, vertices) |

## 5. Color Nodes

Color Ramp, Combine/Separate Color, and Shader to RGB are defined here; the Converter category cross-references them.

| Node | Type String | Description |
|---|---|---|
| Mix Color | ShaderNodeMix | Blends two colors using various modes (Mix, Darken, Multiply, Screen, Dodge, Burn, Add, Subtract, Overlay, Soft Light, Linear Light, Difference, Exclusion, Hue, Saturation, Value, Color). Unified node that replaced legacy MixRGB. |
| Color Ramp | ShaderNodeValToRGB | Maps float to color via customizable gradient with multiple stops |
| RGB Curves | ShaderNodeRGBCurve | Per-channel curve adjustment (R, G, B, Combined) |
| Invert Color | ShaderNodeInvert | Inverts color (1 - color). Inputs: Fac, Color |
| Hue/Saturation/Value | ShaderNodeHueSaturation | Adjusts hue, saturation, value, and fac of a color |
| Brightness/Contrast | ShaderNodeBrightContrast | Adjusts brightness and contrast |
| Gamma | ShaderNodeGamma | Applies gamma correction |
| Light Falloff | ShaderNodeLightFalloff | Controls light attenuation curves (Quadratic, Linear, Constant) |
| Shader to RGB | ShaderNodeShaderToRGB | Converts shader/BSDF output to color (EEVEE only, enables toon shading) |
| Combine Color | ShaderNodeCombineColor | Combines channels into color (RGB, HSV, HSL modes) |
| Separate Color | ShaderNodeSeparateColor | Splits color into channels (RGB, HSV, HSL modes) |

## 6. Vector Nodes

| Node | Type String | Description |
|---|---|---|
| Bump | ShaderNodeBump | Generates bump-mapped normals from a height texture. Inputs: Strength, Distance, Height, Normal |
| Displacement | ShaderNodeDisplacement | Generates displacement for the Displacement output. Inputs: Height, Midlevel, Scale, Normal |
| Vector Displacement | ShaderNodeVectorDisplacement | Vector-based displacement (Object, World, or Tangent space). Inputs: Vector, Midlevel, Scale |
| Normal | ShaderNodeNormal | Generates a fixed normal direction with dot product output |
| Normal Map | ShaderNodeNormalMap | Converts normal map image to shading normals (Tangent, Object, World, Blender Object, Blender World space) |
| Vector Transform | ShaderNodeVectorTransform | Transforms vectors between coordinate spaces (World, Object, Camera) |
| Vector Curves | ShaderNodeVectorCurve | Remaps vector components using curve widgets |
| Vector Math | ShaderNodeVectorMath | Vector operations: Add, Subtract, Multiply, Divide, Cross Product, Project, Reflect, Dot Product, Distance, Length, Scale, Normalize, Snap, Floor, Ceil, Modulo, Fraction, Absolute, Minimum, Maximum, Wrap, Sine, Cosine, Tangent, Refract, Faceforward, Multiply Add |
| Vector Rotate | ShaderNodeVectorRotate | Rotates a vector around an axis (Axis Angle, X/Y/Z Axis, Euler) |
| Mapping | ShaderNodeMapping | Transforms texture coordinates (Point, Texture, Vector, Normal). Inputs: Vector, Location, Rotation, Scale |
| Radial Tiling | ShaderNodeRadialTiling | Tiles textures in a radial pattern (4.x/5.0); outputs segment coordinates for radially symmetric patterns |
