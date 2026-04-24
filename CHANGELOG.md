# Changelog

## Alpha

### v0.1.0

#### Core

- **Initial Release:** First implementation of the `grid` module.
- **2D Mapping:** Added support for standard coordinate-based grids.
- **Memory Optimization:** Implemented 1D array flattening for grid storage (`x + y * width`). This significantly reduces the memory overhead compared to Lua's native nested tables (array of arrays) when handling large maps.
- **Bounds Checking:** Added strict validation in `is_valid` to prevent out-of-bounds access errors.

### v0.5.0

#### Modules

- **3D Support:** Introduced `grid_3d.lua` for volumetric mapping.
  - _Features:_ Full X/Y/Z validation and neighbor detection for 26-connectivity (3x3x3 block area).
- **Heuristics Library:** Added a dedicated math module (`heuristics.lua`) to offload distance calculations from the main grid logic.
  - _Algorithms:_ Implemented Manhattan (4-way) and Euclidean (flight) distances.

## Stable

### v1.0.0

**"The Cartographer Update"**

This major release finalizes the API for integration with **iDar-GenPath** and **iDar-Pacman**.

#### Core Features

- **Physics-Aware 3D Navigation:** The `grid_3d` module now implements a gravity penalty logic.
  - _Detail:_ Vertical movement (changing Y levels) is calculated as significantly more "expensive" than horizontal cruising. This prevents drones from erratic altitude changes and mimics real-world energy consumption (because we care about your fuel efficiency).
- **Weighted Terrain:** The `grid` module now supports variable movement costs via `set_cost`.
  - _Usage:_ Allows defining "sticky" or "slow" tiles (like mud or soul sand) that pathfinders will try to avoid unless necessary.
- **Diagonal Movement:** Added the `allow_diagonal` flag to the 2D grid constructor.
  - _Logic:_ Automatically calculates $\sqrt{2}$ ($\approx 1.414$) costs for diagonal transitions to ensure physical accuracy in pathfinding.
- **Advanced Heuristics:** Expanded the heuristics suite with `octile` (for 8-way movement optimization) and `chebyshev` (chessboard distance).

#### API & Performance

- **Interface Standardization:** Renamed internal methods to strictly follow the `get_neighbors` and `get_cost` contract required by **iDar-GenPath**.
- **Neighbor Caching (Internal):** Optimized the neighbor generation loop in 3D grids. It now pre-calculates direction vectors (`DIRS_3D`) on load rather than building them on every `get_neighbors` call, reducing garbage collection pressure during heavy scanning.
- **Pacman Ready:** Added `init.lua` to export a clean, unified namespace (`Spatial.grid`, `Spatial.grid_3d`, `Spatial.heuristics`).

#### Bug Fixes

- **Self-Reference Fix:** Fixed a bug in 3D neighbor generation where the center node $(0,0,0)$ was sometimes included as its own neighbor.
- **Cost Precision:** Fixed floating-point precision issues when calculating cumulative costs for long diagonal paths.

### v1.0.1

#### Changed

- Manifest updated for compatibility with SATD V2.6
