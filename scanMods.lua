local scanMods = {}
local Json = require("mods.crystal.json")

local function getPackInfo(mod, modpack)
    local metaPath = modpack.path .. "/meta.json"
    if mod.assets:info(metaPath) then
        local validated, meta = pcall(Json.decode, mod:read(metaPath))
        if validated and type(meta) == "table" then return meta end
        if mod.log then
            if validated == false then
                mod.log:warn("%s isn't valid JSON, so its settings are ignored: %s", metaPath, tostring(meta))
            elseif validated and type(meta) ~= "table" then
                mod.log:warn("%s should be a JSON object ({ ... }), so its settings are ignored", metaPath)
            end
        end
    end
    return {}
end

-- The fixed names packs used before meta.json named its files, per key:
-- { dmg, fullColor }. A key the meta doesn't give, or names but the folder
-- doesn't have, is looked for here, so older packs (and folders shared
-- with Emerald Lens) keep working. -Elvie
local FIXED_NAMES = {
    backSprite = {"back.png", "backColor.png"},
    frontSprite = {"front.png", "frontColor.png"},
    player = {"overworldWalk.png"},
    bike = {"overworldBike.png"},
    fishFront = {"overworldFishFront.png"},
    fishBack = {"overworldFishBack.png"},
    fishSide = {"overworldFishSide.png"},
    card = {"trainerCard.png", "trainerCardColor.png"},
    rivalEarly = {"rivalEarly.png", "rivalEarlyColor.png"},
    rivalLate = {"rivalLate.png", "rivalLateColor.png"},
    rivalChampion = {"rivalChampion.png", "rivalChampionColor.png"},
}

-- A file name from meta.json, kept inside the pack's folder -Elvie
local function fileName(value)
    if type(value) ~= "string" or value == "" then return nil end
    if value:find("..", 1, true) or value:find("^[/\\]") then return nil end
    return value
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
        -- a plain name is the dmg file -Elvie
        local declared = modpack.meta[asset]
        if type(declared) == "string" then declared = {dmg = declared} end
        if type(declared) ~= "table" then declared = {} end
        local slot = {}
        for i, mode in ipairs(colorModes) do
            -- the name meta.json gives first, then the fixed one -Elvie
            local names = {fileName(declared[mode]), (FIXED_NAMES[asset] or {})[i]}
            for k = 1, 2 do
                local assetPath = names[k] and modpack.path .. "/" .. names[k]
                if assetPath and not slot[mode] and mod.assets:info(assetPath) then
                    slot[mode] = {path = mod.assets:path(assetPath), trueColor = mode == "fullColor"}
                end
            end
        end
        if next(slot) ~= nil then
            if not slot.dmg then
                slot.dmg = slot.fullColor
            end
            if not slot.fullColor then
                slot.fullColor = slot.dmg
            end
            assetPaths[asset] = slot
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