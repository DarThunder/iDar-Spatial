local heuristics = {}

function heuristics.manhattan(a, b)
    return math.abs(a.x - b.x) + math.abs(a.y - b.y)
end

function heuristics.euclidean(a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

function heuristics.euclidean_3d(a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = a.z - b.z
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end

function heuristics.manhattan_3d(a, b)
    return math.abs(a.x - b.x) + math.abs(a.y - b.y) + math.abs(a.z - b.z)
end

function heuristics.octile(a, b)
    local dx = math.abs(a.x - b.x)
    local dy = math.abs(a.y - b.y)
    local F = 0.41421356237
    return (dx < dy) and (F * dx + dy) or (F * dy + dx)
end

function heuristics.chebyshev(a, b)
    return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y))
end

return heuristics