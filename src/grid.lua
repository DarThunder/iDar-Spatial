local grid = {}
grid.__index = grid

local DIRS_4 = { {0, 1}, {1, 0}, {0, -1}, {-1, 0} }
local DIRS_8 = {
    {0, 1}, {1, 0}, {0, -1}, {-1, 0},
    {1, 1}, {1, -1}, {-1, 1}, {-1, -1}
}

function grid.new(width, height, allow_diagonal)
    local self = setmetatable({}, grid)
    self.width = width
    self.height = height
    self.allow_diagonal = allow_diagonal or false
    self.walls = {}
    self.costs = {}

    return self
end

function grid:get_id(x, y)
    return x + (y * self.width)
end

function grid:set_wall(x, y, is_wall)
    local id = self:get_id(x, y)
    self.walls[id] = is_wall and true or nil
end

function grid:set_cost(x, y, cost)
    local id = self:get_id(x, y)
    self.costs[id] = cost
end

function grid:is_walkable(x, y)
    if x < 1 or x > self.width or y < 1 or y > self.height then
        return false
    end
    return not self.walls[self:get_id(x, y)]
end

function grid:get_neighbors(node)
    local neighbors = {}
    local x, y = node.x, node.y
    local dirs = self.allow_diagonal and DIRS_8 or DIRS_4

    for _, dir in ipairs(dirs) do
        local nx, ny = x + dir[1], y + dir[2]

        if self:is_walkable(nx, ny) then
            local nid = self:get_id(nx, ny)
            table.insert(neighbors, {x = nx, y = ny, id = nid})
        end
    end

    return neighbors
end

function grid:get_cost(current, neighbor)
    local base_cost = 1

    if current.x ~= neighbor.x and current.y ~= neighbor.y then
        base_cost = 1.41421
    end

    local terrain_cost = self.costs[neighbor.id] or 0

    return base_cost + terrain_cost
end

return grid