# iDar-Spatial Functions Wiki

## Introduction

This wiki details the functionality of **iDar-Spatial**, the mapping core of the ecosystem. While [`iDar-GenPath`](https://github.com/DarThunder/iDar-GenPath) handles the "how to get there", `iDar-Spatial` handles the "where are we". It provides structured grid systems (2D and 3D) and a suite of heuristic functions for geometric calculations.

## Grid Systems

The library provides two distinct grid types via `init.lua`. They share similar interfaces but behave differently regarding movement rules.

## 2D Grid

### Spatial.grid(width, height, allow_diagonal)

Creates a new 2D grid instance.

- **Parameters:**
  - `width`: Map width (x-axis) (`number`)
  - `height`: Map height (y-axis) (`number`)
  - `allow_diagonal`: Boolean flag. If `true`, enables 8-way movement. If `false`, restricts to 4-way (Manhattan) movement.
- **Returns:**
  - `grid_instance`: A table representing the map.

#### Implementation Details:

- **Coordinate System:** 1-based indexing (Lua standard). $(1,1)$ is the top-left (or bottom-left, depending on how you visualize it).
- **Storage:** Uses a flat 1D array for walls and costs to save memory, mapped via `x + (y * width)`.
- **Cost Calculation:**
  - Orthogonal move: Cost `1.0`
  - Diagonal move: Cost `1.414` (approx $\sqrt{2}$)
  - Terrain cost: Added on top of movement cost.

#### methods

**`grid:set_wall(x, y, is_wall)`**
Marks a specific coordinate as an obstacle (or clears it).

- `is_wall`: `true` to block, `nil` or `false` to clear.

**`grid:set_cost(x, y, cost)`**
Sets a terrain penalty for a specific node (e.g., water, mud).

- `cost`: Numeric value added to the base movement cost.

**`grid:is_walkable(x, y)`**
Checks if a node is within bounds and not a wall.

- Returns: `boolean`.

#### Example:

```lua
local Spatial = require("iDar.Spatial.src.init")

-- Create a 10x10 grid allowing diagonals
local map = Spatial.grid(10, 10, true)

-- Build a wall at 5,5
map:set_wall(5, 5, true)

-- Make 2,2 'sticky' (high cost)
map:set_cost(2, 2, 10)

-- Used by GenPath
local neighbors = map:get_neighbors({x=1, y=1})
print("Neighbors found:", #neighbors) -- Should be 3 (Right, Down, Diagonal)

```

## 3D Grid

### Spatial.grid_3d(width, height, depth)

Creates a new volumetric 3D grid instance.

- **Parameters:**
- `width`: X-axis size (`number`)
- `height`: Y-axis size (`number`)
- `depth`: Z-axis size (`number`)

- **Returns:**
- `grid_3d_instance`: A table representing the volume.

#### Implementation Details:

- **Neighbors:** Iterates through all 26 surrounding voxels (3x3x3 cube minus the center).
- **Cost Calculation:** Uses a **physics-aware Euclidean distance**.
  - **Base:** Standard `math.sqrt` for geometric distance.
  - **Gravity Penalty:** The system detects changes in the vertical axis (Y-level) and applies a dynamic cost multiplier. This mimics the energy expenditure of fighting gravity, forcing pathfinders to prefer maintaining altitude over unnecessary climbing or diving.
- **Indexing:** Flattens 3D coordinates to 1D index: $x + (y \times w) + (z \times w \times h)$.

#### methods

**`grid:set_wall(x, y, z, is_wall)`**
Marks a voxel as solid.

**`grid:is_walkable(x, y, z)`**
Validates bounds and checks for walls.

#### Example:

```lua
local cube = Spatial.grid_3d(5, 5, 5)

-- Block the center
cube:set_wall(3, 3, 3, true)

if cube:is_walkable(3, 3, 3) then
    print("Ghost mode enabled?")
else
    print("Blocked.")
end

```

## Heuristics

The `heuristics` module provides pure math functions to estimate distances. These are essential for the A\* algorithm.

**Access:** `require("iDar.Spatial.src.heuristics")`

| Function                 | Formula / Logic | Description                                                    |
| ------------------------ | --------------- | -------------------------------------------------------------- |
| **`manhattan(a, b)`**    |                 | **Standard.** Use for 4-way 2D movement.                       |
| **`euclidean(a, b)`**    |                 | **Precise.** Use when movement angle is unrestricted.          |
| **`octile(a, b)`**       |                 | **Optimized.** Use for 8-way 2D movement (allows diagonals). . |
| **`chebyshev(a, b)`**    | $\max(          | \Delta x                                                       |
| **`manhattan_3d(a, b)`** | $\sum           | \Delta axis                                                    |
| **`euclidean_3d(a, b)`** |                 | **Flight.** Standard distance in 3D space.                     |

## Additional Notes

- **ID Generation:** Both grids provide a `get_id` function. This is critical for [`iDar-GenPath`](https://github.com/DarThunder/iDar-GenPath) to track visited nodes.
- 2D: `x + (y * width)`
- 3D: `x + (y * width) + (z * width * height)`

- **Boundaries:** Functions `is_walkable` and `is_valid` strictly enforce grid boundaries. `0` or negative coordinates will always return false.
- **Performance:**
- The 3D grid can generate up to 26 neighbors per node. Pathfinding in large 3D spaces is exponentially more expensive than 2D. Plan accordingly.
