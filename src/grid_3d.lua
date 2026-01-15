local grid_3d = {}
grid_3d.__index = grid_3d

function grid_3d.new(width, height, depth)
    local self = setmetatable({}, grid_3d)
    self.width = width
    self.height = height
    self.depth = depth

    self.walls = {}
    self.costs = {}

    return self
end

function grid_3d:get_id(x, y, z)
    return x + (y * self.width) + (z * self.width * self.height)
end

function grid_3d:set_wall(x, y, z, is_wall)
    if self:is_valid(x, y, z) then
        self.walls[self:get_id(x, y, z)] = is_wall
    end
end

function grid_3d:is_valid(x, y, z)
    return x >= 1 and x <= self.width and
           y >= 1 and y <= self.height and
           z >= 1 and z <= self.depth
end

function grid_3d:is_walkable(x, y, z)
    return self:is_valid(x, y, z) and not self.walls[self:get_id(x, y, z)]
end

local DIRS_3D = {}
for x = -1, 1 do
    for y = -1, 1 do
        for z = -1, 1 do
            if not (x == 0 and y == 0 and z == 0) then
                table.insert(DIRS_3D, {x, y, z})
            end
        end
    end
end

function grid_3d:get_neighbors(node)
    local neighbors = {}

    for _, dir in ipairs(DIRS_3D) do
        local nx, ny, nz = node.x + dir[1], node.y + dir[2], node.z + dir[3]

        if self:is_walkable(nx, ny, nz) then
            local nid = self:get_id(nx, ny, nz)
            table.insert(neighbors, {x = nx, y = ny, z = nz, id = nid})
        end
    end

    return neighbors
end

function grid_3d:get_cost(current, neighbor)
    local dx = current.x - neighbor.x
    local dy = current.y - neighbor.y
    local dz = current.z - neighbor.z
    local dist = math.sqrt(dx*dx + dy*dy + dz*dz)

    if dz ~= 0 then
        return dist * 2.0
    end

    return dist
end

return grid_3d