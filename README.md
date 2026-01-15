# iDar-Spatial

![State: Stable v1.0.0](https://img.shields.io/badge/State-Stable_v1.0.0-green)
![License: MIT](https://img.shields.io/badge/License-MIT-blue)

**The cartographer of the iDar Ecosystem.**

**iDar-Spatial** provides the data structures necessary to map the world around you. Whether your Turtle is navigating a flat warehouse floor or a complex 3D quarry, this library turns raw coordinates into structured, traversable grids.

It acts as the primary data provider for [**iDar-GenPath**](https://github.com/DarThunder/iDar-GenPath). You define the world; we define the rules of movement.

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Modules](#modules)
  - [2D Grids](#2d-grids)
  - [3D Grids](#3d-grids)
  - [Heuristics](#heuristics)
- [FAQ](#faq)
- [License](#license)

## Features

- **Multi-Dimensional Support**: Full support for standard 2D planes and 3D volumetric spaces (because Turtles can fly, eventually).
- **Weighted Terrain**: Define movement costs (e.g., mud is slower than stone) to influence pathfinding decisions.
- **Diagonal Movement**: Optional support for 8-directional movement in 2D grids with proper cost calculation (`1.41` multiplier).
- **Mathematical Precision**: A suite of heuristic functions (Manhattan, Euclidean, Octile, Chebyshev) ready to plug into any A\* implementation.
- **Lightweight**: Pure logic. No external dependencies on game APIs.

## Installation

The only civilized way to install this is via **iDar-Pacman**:

```lua
pacman -S idar-spatial
```

If you insist on doing it manually (and breaking the standard):

```lua
-- Create directory /iDar/Spatial/src/
-- Download init.lua, grid.lua, grid_3d.lua, heuristics.lua
-- Pray you got the folder structure right.
```

## Modules

Initialize the library:

```lua
local Spatial = require("iDar.Spatial.src.init")

```

### 2D Grids

The standard way to map a floor or a maze.

**Usage:**

```lua
-- Create a 10x10 grid.
-- Third argument 'true' enables diagonal movement (8-way).
local my_map = Spatial.grid(10, 10, true)

-- Add an obstacle at (5, 5)
my_map:set_wall(5, 5, true)

-- Add high movement cost (mud/soul sand) at (2, 2)
my_map:set_cost(2, 2, 5.0)

-- Check if a node is safe
if my_map:is_walkable(5, 5) then
    print("This will not print.")
else
    print("Wall detected.")
end

```

### 3D Grids

For when "up" and "down" are valid directions. Essential for drone navigation or multi-layered structures.

**Usage:**

```lua
-- Create a 10x10x10 cube
local cube_map = Spatial.grid_3d(10, 10, 10)

-- Block a specific voxel
cube_map:set_wall(5, 5, 2, true)

-- Get ID for a coordinate (useful for hashing)
local id = cube_map:get_id(1, 2, 3)

```

### Heuristics

Math functions to estimate the distance between two points. These are critical for the A\* algorithm in **iDar-GenPath**.

| Function       | Best Use Case                               |
| -------------- | ------------------------------------------- |
| `manhattan`    | 4-way movement (Grid based, no diagonals).  |
| `euclidean`    | Any direction (Real world distance).        |
| `octile`       | 8-way movement (Grid allowing diagonals).   |
| `chebyshev`    | Chessboard distance (King movement).        |
| `euclidean_3d` | 3D flight navigation.                       |
| `manhattan_3d` | 3D grid navigation (Elevators + Corridors). |

**Usage:**

```lua
local h = Spatial.heuristics
local dist = h.manhattan({x=1, y=1}, {x=10, y=10})

```

## FAQ

**Q: Why separate Spatial from GenPath?**
A: Because modularity is king. You might want to use these Grids for cellular automata or mapping without needing the heavy pathfinding logic. [`iDar-Pacman`](https://github.com/DarThunder/iDar-Pacman) handles the dependencies anyway, so stop complaining.

**Q: Can I resize a grid after creating it?**
A: No. Measure twice, instantiate once. If you need a bigger map, create a new one and migrate the data.

**Q: Does `is_walkable` check for bounds?**
A: Yes. If you try to check a coordinate outside the grid dimensions, it returns `false`. We don't allow void walking here.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
