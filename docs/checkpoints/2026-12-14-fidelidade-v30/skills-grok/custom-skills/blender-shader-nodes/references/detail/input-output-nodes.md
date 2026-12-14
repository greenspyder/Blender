# Input and Output Nodes — Full Detail

Open when: checking an Input node's type string, outputs, or engine limits, or an Output node's role. Source document: `node_reference.md` §1–2 (Blender 5.0).

## 1. Input Nodes

| Node | Type String | Description |
|---|---|---|
| Ambient Occlusion | ShaderNodeAmbientOcclusion | Computes ambient occlusion at each surface point |
| Attribute | ShaderNodeAttribute | Retrieves attributes (UV maps, vertex colors, custom attributes) by name |
| Bevel | ShaderNodeBevel | Computes rounded edge normals based on ray distance (Cycles only) |
| Camera Data | ShaderNodeCameraData | Outputs camera-relative data (view vector, view Z depth, view distance) |
| RGB / Color | ShaderNodeRGB | Constant RGBA color picker |
| Curves Info | ShaderNodeHairInfo | Hair/curves rendering data (Is Strand, Intercept, Length, Thickness, etc.) |
| Fresnel | ShaderNodeFresnel | Computes Fresnel reflectance factor based on viewing angle and IOR |
| Geometry | ShaderNodeNewGeometry | Outputs geometric data (position, normal, tangent, true normal, incoming, parametric, backfacing, pointiness, random per island) |
| Layer Weight | ShaderNodeLayerWeight | Blend/facing weight for layering shaders (Blend and Facing outputs) |
| Light Path | ShaderNodeLightPath | Outputs booleans for current ray type (Is Camera, Is Shadow, Is Diffuse, Is Glossy, Is Singular, Is Reflection, Is Transmission, Ray Length, Ray Depth, etc.) |
| Object Info | ShaderNodeObjectInfo | Outputs object data (Location, Color, Alpha, Object Index, Random) |
| Particle Info | ShaderNodeParticleInfo | Outputs particle data (Index, Random, Age, Lifetime, Location, Size, Velocity, Angular Velocity) |
| Point Info | ShaderNodePointInfo | Outputs point cloud data (Position, Radius, Random) |
| Tangent | ShaderNodeTangent | Outputs tangent direction for anisotropic shading (radial or UV map) |
| Texture Coordinate | ShaderNodeTexCoord | Outputs various coordinate systems (Generated, Normal, UV, Object, Camera, Window, Reflection) |
| UV Map | ShaderNodeUVMap | Outputs specific UV map coordinates by name |
| Value | ShaderNodeValue | Constant float value |
| Color Attribute | ShaderNodeVertexColor | Reads vertex color / color attribute data by name |
| Volume Info | ShaderNodeVolumeInfo | Outputs volume data (Color, Density, Flame, Temperature) |
| Wireframe | ShaderNodeWireframe | Outputs a mask for wireframe rendering (edge distance factor) |
| UV Along Stroke | ShaderNodeUVAlongStroke | UV coordinates along Freestyle strokes (Line Style shading only) |
| Raycast | ShaderNodeRaycast | Casts a ray and returns hit information (Cycles only) |

## 2. Output Nodes

| Node | Type String | Description |
|---|---|---|
| Material Output | ShaderNodeOutputMaterial | Final material output with Surface, Volume, and Displacement |
| Light Output | ShaderNodeOutputLight | Light shader output |
| World Output | ShaderNodeOutputWorld | World/environment shader output |
| AOV Output | ShaderNodeOutputAOV | Outputs custom render passes (Arbitrary Output Variables) |
| Line Style Output | ShaderNodeOutputLineStyle | Freestyle line style output |
