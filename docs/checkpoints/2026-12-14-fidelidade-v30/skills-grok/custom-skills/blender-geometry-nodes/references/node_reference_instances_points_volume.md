# Geometry Nodes — Instances, Points, Volume, Simulation

Detail file for `node_reference.md`. Sections 8–11.

## 8. INSTANCE NODES

| Node                   | Description                                                                        |
| ---------------------- | ---------------------------------------------------------------------------------- |
| Instance on Points     | Places an instance at each point; supports per-instance rotation, scale, selection |
| Instances to Points    | Converts instance origins to a point cloud                                         |
| Realize Instances      | Converts instances into real geometry data                                         |
| Rotate Instances       | Rotates instances around their individual pivots                                   |
| Scale Instances        | Scales instances from their individual pivots                                      |
| Set Instance Transform | Sets the full 4x4 transform matrix of each instance                                |
| Translate Instances    | Moves instances by a specified offset                                              |
| Instance Bounds        | Bounding box dimensions of each instance                                           |
| Instance Transform     | Reads the full transform matrix of each instance                                   |
| Instance Rotation      | Reads the rotation component of each instance's transform                          |
| Instance Scale         | Reads the scale component of each instance's transform                             |

---

## 9. POINT NODES

| Node                        | Description                                                  |
| --------------------------- | ------------------------------------------------------------ |
| Distribute Points in Grid   | Distributes points in a regular 3D grid pattern              |
| Distribute Points in Volume | Distributes points inside a volume (random or grid)          |
| Distribute Points on Faces  | Distributes points on mesh surfaces (random or Poisson disk) |
| Points                      | Creates a point cloud with a specified number of points      |
| Points to Curves            | Connects points into curve geometry based on grouping        |
| Points to SDF Grid          | Converts points to a signed distance field volume grid       |
| Points to Vertices          | Converts point cloud points to mesh vertices                 |
| Points to Volume            | Converts a point cloud to a volume                           |
| Set Point Radius            | Sets the display/render radius of point cloud points         |

---

## 10. VOLUME NODES

### Read

| Node           | Description                                                    |
| -------------- | -------------------------------------------------------------- |
| Get Named Grid | Retrieves a volume grid by its name                            |
| Grid Info      | Outputs info about a volume grid (resolution, transform, etc.) |
| Voxel Index    | Outputs the integer voxel index for volume elements            |

### Sample

| Node              | Description                                        |
| ----------------- | -------------------------------------------------- |
| Sample Grid       | Samples a volume grid at a position                |
| Sample Grid Index | Samples a volume grid at a specific voxel index    |
| Grid Advect       | Advects (transports) a grid using a velocity field |
| Grid Curl         | Computes the curl of a vector grid                 |
| Grid Divergence   | Computes the divergence of a vector grid           |
| Grid Gradient     | Computes the gradient of a scalar grid             |
| Grid Laplacian    | Computes the Laplacian of a grid                   |

### Write

| Node                | Description                                          |
| ------------------- | ---------------------------------------------------- |
| Set Grid Background | Sets the background (default) value of a volume grid |
| Set Grid Transform  | Sets the transform of a volume grid                  |
| Store Named Grid    | Stores a grid with a specified name into the volume  |

### Operations

| Node                    | Description                                                       |
| ----------------------- | ----------------------------------------------------------------- |
| Grid to Mesh            | Converts a volume grid to mesh (marching cubes)                   |
| Grid to Points          | Converts active voxels in a grid to point cloud                   |
| Volume to Mesh          | Converts volume data to mesh (legacy)                             |
| SDF Grid Boolean        | Boolean operations on SDF grids (union, intersection, difference) |
| SDF Grid Fillet         | Rounds edges/intersections of SDF grids                           |
| SDF Grid Laplacian      | Applies Laplacian smoothing to an SDF grid                        |
| SDF Grid Mean           | Applies mean filter smoothing to an SDF grid                      |
| SDF Grid Mean Curvature | Computes mean curvature flow on an SDF grid                       |
| SDF Grid Median         | Applies median filter to an SDF grid                              |
| SDF Grid Offset         | Offsets (dilates/erodes) an SDF grid surface                      |
| Field to Grid           | Converts a field to a volume grid                                 |
| Grid Clip               | Clips grid values to a range                                      |
| Grid Dilate and Erode   | Dilates or erodes active voxels in a grid                         |
| Grid Mean               | Applies mean filtering to a generic grid                          |
| Grid Median             | Applies median filtering to a generic grid                        |
| Grid Prune              | Removes inactive or uniform tiles to save memory                  |
| Grid Voxelize           | Converts geometry/data into voxelized grid representation         |

### Primitives

| Node               | Description                                    |
| ------------------ | ---------------------------------------------- |
| Cube Grid Topology | Creates a grid topology in the shape of a cube |
| Volume Cube        | Creates a cube-shaped volume                   |

---

## 11. SIMULATION

| Node            | Description                                                                                              |
| --------------- | -------------------------------------------------------------------------------------------------------- |
| Simulation Zone | State persists between frames; output of frame N becomes input of frame N+1. Includes Delta Time output. |
