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

local function buildAssetPaths(mod, modpack)
    local assetNames = {
        "backSprite",
        "frontSprite",
        "player",
        "bike",
        "fishFront",
        "fishBack",
        "fishSide",
        "card",
        "rivalEarly",
        "rivalLate",
        "rivalChampion"
    }
    local assetPaths = {}
    for _, asset in ipairs(assetNames) do
        local colorModes = {"dmg", "fullColor"}
        if modpack.meta[asset] then
            local slot = {}
            assetPaths[asset] = slot
            for _, mode in ipairs(colorModes) do
                if modpack.meta[asset][mode] then
                    local assetPath = modpack.path .. "/" .. modpack.meta[asset][mode]
                    if mod.assets:info(assetPath) then
                        slot[mode] = {path = assetPath, trueColor = mode == "fullColor"}
                    end
                end
            end
            if next(slot) == nil then
                assetPaths[asset] = nil
            else
                if not slot.dmg then
                    slot.dmg = slot.fullColor
                end
                if not slot.fullColor then
                    slot.fullColor = slot.dmg
                end
            end
        end
    end
    return assetPaths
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
            local assetPaths = buildAssetPaths(mod, tableEntry)
            tableEntry.assets= assetPaths
        end
    end
    return modpacks
end

return scanMods