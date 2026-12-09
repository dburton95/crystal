local scanMods = {}
local Json = require("mods.crystal.json")

local function getPackInfo(mod, modpack)
    local metaPath = modpack.path .. "/meta.json"
    if mod.assets:info(metaPath) then
        local validated, meta = pcall(Json.decode, mod:read(metaPath))
        if validated and type(meta) == "table" then return meta end
    end
    return {}
end


function scanMods.getPacks(mod, path)
    local modpacks = {}
    for _, item in ipairs(mod.assets:list(path)) do
        local itemPath = path .. "/" .. item
        local itemInfo = mod.assets:info(itemPath)
        if itemInfo and itemInfo.type == "directory" then
            local tableEntry = {name = item, path = itemPath}
            table.insert(modpacks, tableEntry)
            local meta = getPackInfo(mod, tableEntry)
            tableEntry.meta = meta
        end
    end
    return modpacks
end

return scanMods