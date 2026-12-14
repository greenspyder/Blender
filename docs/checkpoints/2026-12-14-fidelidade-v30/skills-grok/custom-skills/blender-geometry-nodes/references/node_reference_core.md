# Geometry Nodes — Core: Input, Output, Attribute, Geometry

Detail file for `node_reference.md`. Sections 1–3 and 6 (Input, Output, Attribute, Geometry operations, Material). Socket data types and geometry domains are in `node_reference.md`.

## 1. INPUT NODES

### Constant

| Node          | Description                        |
| ------------- | ---------------------------------- |
| Bool          | Constant boolean value             |
| Collection    | References a collection data-block |
| Color         | Constant RGBA color value          |
| Image         | References an image data-block     |
| Integer       | Constant integer value             |
| Material      | References a material data-block   |
| Object        | References an object data-block    |
| Rotation      | Constant rotation value            |
| String        | Constant string value              |
| Value (Float) | Constant float value               |
| Vector        | Constant 3D vector value           |

### Gizmo (Tool mode only)

| Node            | Description                                                 |
| --------------- | ----------------------------------------------------------- |
| Dial Gizmo      | Interactive dial gizmo for rotation input in viewport       |
| Linear Gizmo    | Interactive linear gizmo for distance/translation input     |
| Transform Gizmo | Full transform gizmo (translate, rotate, scale) in viewport |

### Group

| Node        | Description                                                 |
| ----------- | ----------------------------------------------------------- |
| Group Input | Exposes inputs to the node group, visible on modifier panel |

### Import

| Node        | Description                              |
| ----------- | ---------------------------------------- |
| Import CSV  | Imports data from a CSV file             |
| Import OBJ  | Imports geometry from an OBJ file        |
| Import PLY  | Imports geometry from a PLY file         |
| Import STL  | Imports geometry from an STL file        |
| Import Text | Imports text content from a file         |
| Import VDB  | Imports volume data from an OpenVDB file |

### Scene

| Node                | Description                                                          |
| ------------------- | -------------------------------------------------------------------- |
| 3D Cursor           | Outputs the 3D cursor position and rotation                          |
| Active Camera       | Outputs the active scene camera object                               |
| Camera Info         | Outputs camera properties (focal length, sensor size, etc.)          |
| Bone Info           | Outputs bone transform data from an armature                         |
| Collection Children | Lists child collections of a given collection                        |
| Collection Info     | Outputs geometry from all objects in a collection                    |
| Image Info          | Outputs image dimensions and metadata                                |
| Is Viewport         | True if rendering in viewport, false for final render                |
| Mouse Position      | Current mouse position (tool mode only)                              |
| Object Info         | Outputs transform, geometry, and other data from a referenced object |
| Scene Time          | Current frame number and time in seconds                             |
| Self Object         | References the object the modifier is applied to                     |
| Viewport Transform  | Current viewport camera transform                                    |

---

## 2. OUTPUT NODES

| Node          | Description                                                               |
| ------------- | ------------------------------------------------------------------------- |
| Enable Output | Conditionally enables or disables a group output                          |
| Group Output  | Defines the output of the geometry node group                             |
| Viewer        | Displays geometry or field data in the viewport/spreadsheet for debugging |
| Warning       | Displays a warning message in the modifier panel                          |

---

## 3. ATTRIBUTE NODES

| Node                   | Description                                                                               |
| ---------------------- | ----------------------------------------------------------------------------------------- |
| Attribute Statistic    | Computes statistics (min, max, mean, median, sum, std deviation, variance) of a field     |
| Domain Size            | Outputs the number of elements in each domain (point count, edge count, face count, etc.) |
| Blur Attribute         | Smooths/blurs attribute values across neighboring elements                                |
| Capture Attribute      | Captures and stores a field value on geometry for later use                               |
| Remove Named Attribute | Deletes a named attribute; removing built-in attributes resets them to defaults           |
| Store Named Attribute  | Stores field data as a named attribute on geometry                                        |

---

## 6. GEOMETRY NODES (Operations)

### Read

| Node                | Description                                                      |
| ------------------- | ---------------------------------------------------------------- |
| ID                  | Reads the built-in `id` attribute (stable identifier for points) |
| Index               | Index of each element in its domain                              |
| Named Attribute     | Reads a named attribute by its string name                       |
| Normal              | Normal vector for each element                                   |
| Position            | Position of each point element                                   |
| Radius              | Radius attribute of points or curves                             |
| Tool Selection      | Current selection in tool mode                                   |
| Tool Active Element | Active element in tool mode                                      |
| Get Geometry Bundle | Retrieves geometry from a bundle data type                       |

### Sample

| Node               | Description                                                               |
| ------------------ | ------------------------------------------------------------------------- |
| Geometry Proximity | Closest point/edge/face on target geometry; outputs distance and position |
| Index of Nearest   | Index of the nearest element in another geometry                          |
| Raycast            | Casts rays from points; returns hit position, normal, distance, attribute |
| Sample Index       | Samples field values at specific element indices                          |
| Sample Nearest     | Finds nearest element and samples its attribute values                    |

### Write

| Node                | Description                                  |
| ------------------- | -------------------------------------------- |
| Set Geometry Bundle | Stores geometry into a bundle                |
| Set Geometry Name   | Assigns a name to the geometry data          |
| Set ID              | Sets the `id` attribute on geometry elements |
| Set Position        | Sets position of point-domain elements       |
| Tool Set Selection  | Sets selection state in tool mode            |

### Operations

| Node                 | Description                                                                        |
| -------------------- | ---------------------------------------------------------------------------------- |
| Bake                 | Bakes/caches geometry data for performance or export                               |
| Bounding Box         | Computes the axis-aligned bounding box                                             |
| Convex Hull          | Generates the convex hull mesh                                                     |
| Delete Geometry      | Removes elements based on a selection field                                        |
| Duplicate Elements   | Duplicates selected elements a specified number of times                           |
| Join Geometry        | Merges multiple geometry inputs into one                                           |
| Merge by Distance    | Merges points within a specified distance threshold                                |
| Sort Elements        | Sorts elements by a specified field value                                          |
| Transform Geometry   | Applies translation, rotation, and scale                                           |
| Separate Components  | Splits geometry into component types (mesh, curve, point cloud, volume, instances) |
| Separate Geometry    | Splits geometry into two outputs based on selection                                |
| Split to Instances   | Splits geometry into individual instances based on a group ID                      |
| Geometry to Instance | Converts geometry into an instance                                                 |

### Material

| Node               | Description                                      |
| ------------------ | ------------------------------------------------ |
| Replace Material   | Replaces one material with another               |
| Material Index     | Reads the material index of each face            |
| Material Selection | Selects elements assigned to a specific material |
| Set Material       | Assigns a material to geometry                   |
| Set Material Index | Sets the material index for faces                |
