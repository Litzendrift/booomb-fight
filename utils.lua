local Utils = {}

function Utils.dump(value, indent, seen)
    indent = indent or 0
    seen = seen or {}

    if type(value) ~= "table" then
        return tostring(value)
    end

    if seen[value] then
        return "{...}" -- avoids looping on self-referencing tables
    end
    seen[value] = true

    local parts = { "{" }
    for key, item in pairs(value) do
        parts[#parts + 1] = "\n"
            .. string.rep(" ", indent + 2)
            .. "[" .. Utils.dump(key, 0, seen) .. "] = "
            .. Utils.dump(item, indent + 2, seen)
            .. ","
    end
    parts[#parts + 1] = "\n" .. string.rep(" ", indent) .. "}"

    seen[value] = nil
    return table.concat(parts)
end

function Utils.round(value)
    return math.floor(value + 0.5)
end

return Utils