local init = {}

init.grid = require("iDar.Spatial.src.grid").new
init.grid_3d = require("iDar.Spatial.src.grid_3d").new
init.heuristics = require("iDar.Spatial.src.heuristics")

return init