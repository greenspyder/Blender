# Geometry Nodes — Color, Texture, Utilities, Layout

Detail file for `node_reference.md`. Sections 12–15 and the Blender 5.0 new-features list (summarised in the main document; full list here).

## 12. COLOR NODES

| Node                  | Description                                                   |
| --------------------- | ------------------------------------------------------------- |
| Blackbody             | Converts temperature (Kelvin) to RGB color                    |
| Gamma                 | Applies gamma correction to a color                           |
| Color Ramp (ValToRGB) | Maps a float value to a color using a customizable gradient   |
| RGB Curves            | Adjusts color channels using editable curve controls          |
| Color Mix             | Blends two colors using various blending modes                |
| Combine Color         | Combines individual channel values (RGB/HSV/HSL) into a color |
| Separate Color        | Splits a color into its individual channel components         |

---

## 13. TEXTURE NODES

| Node                | Description                                                               |
| ------------------- | ------------------------------------------------------------------------- |
| Brick Texture       | Procedural brick pattern                                                  |
| Checker Texture     | Checkerboard pattern                                                      |
| Gabor Texture       | Directional noise (new in 5.0)                                            |
| Gradient Texture    | Gradient pattern (linear, quadratic, easing, diagonal, spherical, radial) |
| Image Texture       | Samples colors from an image at specified coordinates                     |
| Magic Texture       | Psychedelic/turbulent color pattern                                       |
| Noise Texture       | Perlin/fBm noise                                                          |
| Voronoi Texture     | Voronoi/Worley cell noise patterns                                        |
| Wave Texture        | Procedural wave patterns (bands or rings)                                 |
| White Noise Texture | Per-point random values (uniform white noise)                             |

---

## 14. UTILITY NODES

### Math

| Node             | Description                                                                        |
| ---------------- | ---------------------------------------------------------------------------------- |
| Bit Math         | Bitwise operations on integers (AND, OR, XOR, NOT, shift)                          |
| Boolean Math     | Boolean logic (AND, OR, NOT, NAND, NOR, XNOR, XOR, NIMPLY)                         |
| Integer Math     | Integer arithmetic operations                                                      |
| Clamp            | Restricts a value to a min and max range                                           |
| Compare          | Compares two values, outputs boolean                                               |
| Float Curve      | Remaps a float value using a custom curve widget                                   |
| Float to Integer | Converts float to integer (round, floor, ceiling, truncate)                        |
| Hash Value       | Generates a deterministic hash from input values                                   |
| Map Range        | Remaps a value from one range to another                                           |
| Math             | Standard math operations (add, subtract, multiply, divide, power, log, trig, etc.) |
| Mix (Float)      | Linearly interpolates between two float values                                     |

### Text / String

| Node               | Description                                                          |
| ------------------ | -------------------------------------------------------------------- |
| Format String      | Creates a formatted string from template with variable substitutions |
| String Join        | Concatenates strings with optional delimiter                         |
| Match String       | Tests if a string matches a pattern                                  |
| Replace String     | Replaces occurrences of a substring                                  |
| Slice String       | Extracts a substring by start position and length                    |
| Find in String     | Finds the position of a substring                                    |
| String Length      | Number of characters in a string                                     |
| String to Curves   | Converts text into curve geometry using a font                       |
| String to Value    | Parses a string as a numerical value                                 |
| Value to String    | Converts a number to string                                          |
| Special Characters | Outputs special characters (newline, tab, etc.)                      |

### Vector

| Node             | Description                                                            |
| ---------------- | ---------------------------------------------------------------------- |
| Combine XYZ      | Combines three floats into a vector                                    |
| Vector Map Range | Remaps vector components from one range to another                     |
| Mix Vector       | Linearly interpolates between two vectors                              |
| Separate XYZ     | Splits a vector into X, Y, Z components                                |
| Radial Tiling    | Tiles geometry or values in a radial pattern                           |
| Vector Curves    | Remaps vector components using curve widgets                           |
| Vector Math      | Vector operations (add, subtract, dot, cross, normalize, length, etc.) |
| Vector Rotate    | Rotates a vector around an axis                                        |

### Field

| Node               | Description                                                      |
| ------------------ | ---------------------------------------------------------------- |
| Accumulate Field   | Running total (prefix sum) of a field over a domain              |
| Evaluate at Index  | Evaluates a field at a specific element index                    |
| Evaluate on Domain | Evaluates a field on a different domain than the current context |
| Field Average      | Average of a field over a domain                                 |
| Field Min and Max  | Minimum and maximum values of a field                            |
| Field Variance     | Variance of a field over a domain                                |

### Rotation

| Node                     | Description                                                   |
| ------------------------ | ------------------------------------------------------------- |
| Align Rotation to Vector | Adjusts a rotation so an axis points toward a target vector   |
| Axes to Rotation         | Creates a rotation from primary and secondary axis directions |
| Axis Angle to Rotation   | Creates a rotation from an axis and angle                     |
| Euler to Rotation        | Converts Euler angles to a rotation value                     |
| Invert Rotation          | Inverts/negates a rotation                                    |
| Mix Rotation             | Interpolates between two rotations (slerp)                    |
| Rotate Rotation          | Combines two rotations                                        |
| Rotate Vector            | Applies a rotation to a vector                                |
| Rotation to Axis Angle   | Decomposes a rotation into axis and angle                     |
| Rotation to Euler        | Converts a rotation to Euler angles                           |
| Rotation to Quaternion   | Converts a rotation to quaternion components (W, X, Y, Z)     |
| Quaternion to Rotation   | Creates a rotation from quaternion components                 |

### Matrix

| Node                | Description                                                         |
| ------------------- | ------------------------------------------------------------------- |
| Combine Matrix      | Creates a 4x4 matrix from column vectors                            |
| Combine Transform   | Creates a transform matrix from translation, rotation, and scale    |
| Determinant         | Computes the determinant of a matrix                                |
| Invert Matrix       | Computes the inverse of a matrix                                    |
| Matrix Multiply     | Multiplies two matrices                                             |
| Matrix SVD          | Singular Value Decomposition of a matrix                            |
| Project Point       | Projects a 3D point using a projection matrix                       |
| Separate Matrix     | Splits a 4x4 matrix into column vectors                             |
| Separate Transform  | Decomposes a transform matrix into translation, rotation, and scale |
| Transform Direction | Transforms a direction vector by a matrix (ignoring translation)    |
| Transform Point     | Transforms a point by a matrix                                      |
| Transpose Matrix    | Transposes a matrix                                                 |

### Bundle

| Node              | Description                                     |
| ----------------- | ----------------------------------------------- |
| Combine Bundle    | Creates a bundle from multiple named data items |
| Separate Bundle   | Extracts named data items from a bundle         |
| Get Bundle Item   | Retrieves a specific item from a bundle by name |
| Store Bundle Item | Stores a data item into a bundle                |
| Join Bundle       | Merges multiple bundles                         |

### Closure

| Node             | Description                                                                |
| ---------------- | -------------------------------------------------------------------------- |
| Closure Zone     | Defines a reusable sub-graph that can be passed around and evaluated later |
| Evaluate Closure | Evaluates/executes a closure with provided inputs                          |

### List

| Node          | Description                                        |
| ------------- | -------------------------------------------------- |
| Field to List | Converts a field (per-element) to an explicit list |
| List Get Item | Retrieves an item from a list by index             |
| List Length   | Number of items in a list                          |

### Flow Control

| Node                  | Description                                                                  |
| --------------------- | ---------------------------------------------------------------------------- |
| For Each Element Zone | Iterates over each element, executing zone body per element                  |
| Index Switch          | Selects one of several inputs based on an integer index                      |
| Menu Switch           | Selects one of several inputs based on a dropdown menu                       |
| Random Value          | Generates random values (float, integer, vector, boolean) with optional seed |
| Repeat Zone           | Executes contained nodes a specified number of iterations (loop)             |
| Switch                | Selects between two inputs based on a boolean condition                      |

---

## 15. LAYOUT NODES

| Node    | Description                                  |
| ------- | -------------------------------------------- |
| Frame   | Groups nodes visually inside a labeled box   |
| Reroute | Pass-through node for cleaner noodle routing |

---

## Blender 5.0 New Features (vs 4.x)

### New Node Types

- **Bundle system**: Combine Bundle, Separate Bundle, Get/Store Bundle Item, Join Bundle
- **Closure system**: Closure Zone, Evaluate Closure
- **For Each Element Zone**: Per-element iteration
- **Import nodes**: CSV, OBJ, PLY, STL, Text, VDB file import directly in geometry nodes
- **Gizmo nodes**: Dial, Linear, Transform gizmos for interactive viewport input
- **Matrix nodes**: Full 4x4 matrix math (combine, separate, multiply, SVD, determinant, invert, transpose, transform point/direction, project)
- **List operations**: Field to List, List Get Item, List Length
- **Grid/SDF operations**: Extensive volume grid manipulation (advect, curl, divergence, gradient, laplacian, clip, dilate/erode, mean, median, prune, voxelize, SDF boolean/fillet/offset)
- **Gabor Texture**: Directional procedural noise
- **Radial Tiling**: Radial pattern creation
- **Bit Math**: Bitwise integer operations
- **Format String, Match String, Find in String**: String processing
- **Field Average, Field Min and Max, Field Variance**: Statistical field analysis
- **Hash Value**: Deterministic hashing
- **Integer Math**: Separate from float Math
- **Camera Info, Bone Info**: Scene input nodes
- **Warning, Enable Output**: Output control
- **Set Geometry Name, Viewport Transform, Mouse Position, Image Info, Collection Children**

### New Socket Types

- **Bundle**: Heterogeneous named data container
- **Closure**: Deferred computation / callable sub-graph
- **Font**: Font data-block reference
- **Matrix**: 4x4 transformation matrix
