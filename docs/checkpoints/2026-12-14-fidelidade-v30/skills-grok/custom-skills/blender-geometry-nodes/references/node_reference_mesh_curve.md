# Geometry Nodes — Mesh and Curve

Detail file for `node_reference.md`. Sections 4 (Curve), 5 (Grease Pencil), and 7 (Mesh).

## 4. CURVE NODES

### Read

| Node                  | Description                                                                  |
| --------------------- | ---------------------------------------------------------------------------- |
| Handle Positions      | Outputs positions of Bezier curve handles (left and right)                   |
| Curve Length          | Total length of each spline or all splines combined                          |
| Curve Tangent         | Tangent direction vector at each curve point                                 |
| Curve Tilt            | Tilt angle at each curve control point                                       |
| Endpoint Selection    | Selects the first and/or last N points of each spline                        |
| Handle Type Selection | Selects curve points based on Bezier handle type (free, auto, vector, align) |
| Spline Cyclic         | Whether each spline is cyclic (closed)                                       |
| Spline Length         | Number of points and length of each spline                                   |
| Spline Parameter      | Factor (0-1) and length along each spline for every point                    |
| Spline Resolution     | Resolution of NURBS and Bezier splines                                       |

### Sample

| Node         | Description                                                           |
| ------------ | --------------------------------------------------------------------- |
| Sample Curve | Samples data from curves at specified positions (by factor or length) |

### Write

| Node                  | Description                                                 |
| --------------------- | ----------------------------------------------------------- |
| Set Curve Normal      | Sets the normal evaluation mode (minimum twist, Z-up, free) |
| Set Curve Radius      | Sets radius at each curve control point                     |
| Set Curve Tilt        | Sets tilt rotation at each curve control point              |
| Set Handle Positions  | Sets positions of Bezier curve handles                      |
| Set Handle Type       | Sets Bezier handle type (free, auto, vector, align)         |
| Set Spline Cyclic     | Sets whether splines are cyclic (closed loops)              |
| Set Spline Resolution | Sets resolution for NURBS/Bezier evaluation                 |
| Set Spline Type       | Converts spline types (Bezier, NURBS, Poly, Catmull-Rom)    |

### Operations

| Node                     | Description                                                             |
| ------------------------ | ----------------------------------------------------------------------- |
| Curve to Mesh            | Converts curves to mesh by sweeping a profile curve along them          |
| Curve to Points          | Converts curves to point cloud, sampling at evaluated or control points |
| Curves to Grease Pencil  | Converts curve geometry to Grease Pencil strokes                        |
| Deform Curves on Surface | Deforms curves attached to a surface when the surface deforms           |
| Curve Fill               | Fills planar closed curves with a mesh face                             |
| Curve Fillet             | Rounds or chamfers curve corners                                        |
| Interpolate Curves       | Creates new curves by interpolating between guide curves                |
| Resample Curve           | Resamples curves to a specified number of points or length              |
| Reverse Curve            | Reverses the direction of splines                                       |
| Subdivide Curve          | Adds points between existing control points                             |
| Trim Curve               | Trims/cuts curves at specified start and end positions                  |

### Primitives

| Node             | Description                                                                  |
| ---------------- | ---------------------------------------------------------------------------- |
| Arc              | Creates an arc curve from radius/angle or three points                       |
| Bezier Segment   | Creates a single Bezier curve segment from control points                    |
| Circle           | Creates a circular curve                                                     |
| Line             | Creates a straight line curve                                                |
| Quadratic Bezier | Creates a quadratic Bezier curve from three points                           |
| Quadrilateral    | Creates a four-sided polygon curve (rectangle, diamond, parallelogram, etc.) |
| Spiral           | Creates a spiral curve                                                       |
| Star             | Creates a star-shaped curve with inner and outer radii                       |

### Topology

| Node                  | Description                                                  |
| --------------------- | ------------------------------------------------------------ |
| Curve of Point        | Index of the spline that a given point belongs to            |
| Offset Point in Curve | Offsets a point index within its curve by a specified amount |
| Points of Curve       | Point indices that belong to a given spline                  |

---

## 5. GREASE PENCIL NODES

### Read

| Node                  | Description                                 |
| --------------------- | ------------------------------------------- |
| Named Layer Selection | Selects Grease Pencil strokes by layer name |

### Write

| Node                         | Description                                |
| ---------------------------- | ------------------------------------------ |
| Set Grease Pencil Color      | Sets vertex color on Grease Pencil strokes |
| Set Grease Pencil Depth Mode | Sets depth ordering mode for layers        |
| Set Grease Pencil Softness   | Sets softness/feathering of strokes        |

### Operations

| Node                    | Description                                      |
| ----------------------- | ------------------------------------------------ |
| Grease Pencil to Curves | Converts Grease Pencil strokes to curve geometry |
| Merge Layers            | Merges multiple Grease Pencil layers into one    |

---

## 7. MESH NODES

### Read

| Node                  | Description                                               |
| --------------------- | --------------------------------------------------------- |
| Edge Angle            | Angle between faces adjacent to each edge                 |
| Edge Neighbors        | Number of faces connected to each edge                    |
| Edge Vertices         | Vertex positions and indices of each edge                 |
| Edges to Face Groups  | Groups faces based on boundary edges                      |
| Face Area             | Area of each face                                         |
| Face Group Boundaries | Identifies edges that are boundaries between face groups  |
| Face Neighbors        | Number of edges/vertices and adjacent faces for each face |
| Face is Planar        | Tests whether each face is planar within a threshold      |
| Shade Smooth          | Reads the smooth shading attribute                        |
| Edge Smooth           | Reads the edge smooth/sharp attribute                     |
| Mesh Island           | Island index and count for disconnected mesh parts        |
| Shortest Edge Paths   | Computes shortest paths between vertices along edges      |
| Vertex Neighbors      | Number of edges and faces connected to each vertex        |

### Sample

| Node                   | Description                                                      |
| ---------------------- | ---------------------------------------------------------------- |
| Sample Nearest Surface | Samples the closest point on a mesh surface and reads attributes |
| Sample UV Surface      | Samples a mesh surface at specified UV coordinates               |

### Write

| Node             | Description                                         |
| ---------------- | --------------------------------------------------- |
| Set Face Set     | Assigns face set IDs (tool mode)                    |
| Set Mesh Normal  | Sets custom normals on mesh faces or corners        |
| Set Shade Smooth | Enables or disables smooth shading per face or edge |

### Operations

| Node                    | Description                                                               |
| ----------------------- | ------------------------------------------------------------------------- |
| Dual Mesh               | Creates the dual of a mesh (vertices become faces, faces become vertices) |
| Edge Paths to Curves    | Converts a selection of edge paths into curve geometry                    |
| Edge Paths to Selection | Converts edge paths into a selection field                                |
| Extrude Mesh            | Extrudes vertices, edges, or faces along normals or custom direction      |
| Flip Faces              | Reverses winding order (normal direction) of selected faces               |
| Mesh Boolean            | Boolean operations (union, intersection, difference) between meshes       |
| Mesh to Curve           | Converts mesh edges to curve geometry                                     |
| Mesh to Density Grid    | Converts mesh to a density volume grid                                    |
| Mesh to Points          | Converts mesh elements to a point cloud                                   |
| Mesh to SDF Grid        | Converts mesh surface to a signed distance field volume grid              |
| Mesh to Volume          | Converts mesh to a volume (legacy, prefer Grid nodes)                     |
| Scale Elements          | Scales individual mesh elements from their centers                        |
| Split Edges             | Splits edges, duplicating vertices at the split                           |
| Subdivide Mesh          | Subdivides mesh faces by adding vertices and edges                        |
| Subdivision Surface     | Applies Catmull-Clark or simple subdivision surface smoothing             |
| Triangulate             | Converts all faces to triangles                                           |

### Primitives

| Node       | Description                                         |
| ---------- | --------------------------------------------------- |
| Cone       | Configurable vertices, radius, depth, and fill type |
| Cube       | Configurable size and subdivisions                  |
| Cylinder   | Configurable vertices, radius, depth, and fill type |
| Grid       | Planar grid mesh with configurable subdivisions     |
| Ico Sphere | Configurable radius and subdivisions                |
| Circle     | Edge ring or filled disc                            |
| Line       | Straight or from points                             |
| UV Sphere  | Configurable segments and rings                     |

### Topology

| Node                  | Description                                  |
| --------------------- | -------------------------------------------- |
| Corners of Edge       | Lists the face corners connected to an edge  |
| Corners of Face       | Lists the face corners of a face             |
| Corners of Vertex     | Lists the face corners connected to a vertex |
| Edges of Corner       | Edges adjacent to a face corner              |
| Edges of Vertex       | Edges connected to a vertex                  |
| Face of Corner        | The face that a corner belongs to            |
| Offset Corner in Face | Offsets a corner index within its face       |
| Vertex of Corner      | The vertex that a corner is connected to     |

### UV

| Node         | Description                                     |
| ------------ | ----------------------------------------------- |
| Pack Islands | Packs UV islands into 0-1 UV space              |
| UV Tangent   | Computes tangent vectors from UV maps           |
| Unwrap       | Generates UV coordinates by unwrapping the mesh |
