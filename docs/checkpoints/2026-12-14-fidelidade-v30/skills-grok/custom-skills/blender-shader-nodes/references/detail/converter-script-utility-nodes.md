# Converter, Script and Utility/Group Nodes — Full Detail

Open when: checking Math operations, converter type strings, the OSL Script node, or utility/group nodes (Repeat/Closure/Bundles). Source: `node_reference.md` §7–9 (Blender 5.0).

## 7. Converter Nodes

Color Ramp (`ShaderNodeValToRGB`), Combine Color (`ShaderNodeCombineColor`), Separate Color (`ShaderNodeSeparateColor`), and Shader to RGB (`ShaderNodeShaderToRGB`) are defined in the Color category — see `texture-color-vector-nodes.md`.

| Node | Type String | Description |
|---|---|---|
| Math | ShaderNodeMath | Float math operations: Add, Subtract, Multiply, Divide, Multiply Add, Power, Logarithm, Square Root, Inverse Square Root, Absolute, Exponent, Minimum, Maximum, Less Than, Greater Than, Sign, Compare, Smooth Minimum, Smooth Maximum, Round, Floor, Ceil, Truncate, Fraction, Modulo, Floored Modulo, Wrap, Snap, Ping-Pong, Sine, Cosine, Tangent, Arcsine, Arccosine, Arctangent, Arctan2, Sinh, Cosh, Tanh, To Radians, To Degrees |
| Combine XYZ | ShaderNodeCombineXYZ | Combines three floats into a vector |
| Separate XYZ | ShaderNodeSeparateXYZ | Splits vector into X, Y, Z float components |
| Map Range | ShaderNodeMapRange | Remaps value from one range to another (Linear, Stepped, Smooth Step, Smoother Step) |
| Float Curve | ShaderNodeFloatCurve | Remaps float using a curve widget |
| Clamp | ShaderNodeClamp | Restricts value between min and max (Min Max or Range) |
| RGB to BW | ShaderNodeRGBToBW | Converts color to grayscale luminance value |
| Blackbody | ShaderNodeBlackbody | Converts temperature (Kelvin) to RGB color |
| Wavelength | ShaderNodeWavelength | Converts light wavelength (nm) to RGB color |
| Mix | ShaderNodeMix | Interpolates between values (Float, Vector, Color, Rotation modes). Same type string as Mix Color; mode selects the data type. Distinct from Mix Shader (`ShaderNodeMixShader`). |

## 8. Script Node

| Node | Type String | Description |
|---|---|---|
| Script | ShaderNodeScript | Open Shading Language (OSL) script node (Cycles CPU only, GPU supported in recent versions; not supported in EEVEE) |

## 9. Utility / Group Nodes

These appear in the shader node Add menu as utility entries for organization and advanced workflows.

| Node / Zone | Type String (where given) | Description |
|---|---|---|
| Repeat Zone | — | Looping construct for iterative shader computations |
| Closure Zone | — | Encapsulates a shader closure for modular reuse (new in 5.0) |
| Evaluate Closure | — | Evaluates a closure created by a Closure Zone (new in 5.0) |
| Combine Bundle | — | Combines multiple values into a bundle (new in 5.0) |
| Separate Bundle | — | Extracts values from a bundle (new in 5.0) |
| Join Bundle | — | Joins bundles together (new in 5.0) |
| Menu Switch | GeometryNodeMenuSwitch | Menu-driven switch between multiple inputs |
| Node Group | — | User-defined reusable node groups |
| Frame | NodeFrame | Visual grouping frame for organizing nodes |
| Reroute | NodeReroute | Route a connection through a point for cleaner graph layout |
