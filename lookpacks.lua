-- Look packs
-- Looks imported as a .zip from the launcher's mod menu, so they don't
-- need putting in the mod's folder by hand and an update doesn't wipe
-- them. The zip is the manifest's "looks" import; the launcher keeps it
-- across updates. Each new zip is copied into mod.cache and every one of
-- them is mounted at boot, and the look folders inside show up under
-- assets/sprites/ as if they came with the mod. A later zip wins over an
-- earlier one, and an imported look wins over a built-in one with the
-- same folder name. Removing the import in the launcher clears them all.
--
-- Mods only see their own folder, so this works by wrapping mod.assets
-- (path, info, list, image) and mod:read for paths under assets/sprites/.
-- Nothing else is touched. Crystal Lens and Emerald Lens each carry a
-- copy of this file; keep them in step. -Elvie
-- --------------------------------------------------

local lookpacks = {}

local IMPORT = "looks"          -- the optional_imports id in manifest.json -Elvie
local DIR = "lookpacks/"        -- in mod.cache -Elvie
local LIST = DIR .. "list.txt"  -- one stamp per line, oldest first -Elvie
local MAX_BYTES = 64 * 1024 * 1024 -- mod.cache:write's limit -Elvie
local CHUNK = 8 * 1024 * 1024      -- mod.imports:read's limit -Elvie
local DEPTH = 4                    -- how deep in a zip to look for looks -Elvie

-- Files that make a folder a look, besides meta.json and gen3/ -Elvie
local LOOK_FILES = {}
for _, name in ipairs({ "front.png", "frontColor.png", "back.png", "backColor.png",
    "overworldWalk.png", "overworldWalkColor.png", "overworldBike.png", "overworldBikeColor.png",
    "overworldSurf.png", "overworldFieldMove.png", "trainerCard.png", "trainerCardColor.png",
    "backThrow.png", "rivalEarly.png", "rivalEarlyColor.png" }) do
  LOOK_FILES[name] = true
end

local function lines(text)
  local out = {}
  for line in tostring(text or ""):gmatch("[^\r\n]+") do out[#out + 1] = line end
  return out
end

-- A stamp for the attached zip without reading all of it: its size and
-- the hash of its last 64 KiB, where a zip keeps its directory, so any
-- change to its files changes the stamp -Elvie
local function stampOf(mod, size)
  local tailLength = math.min(size, 65536)
  local tail = mod.imports:read(IMPORT, size - tailLength, tailLength)
  if not tail then return nil end
  local okHash, digest = pcall(love.data.hash, "md5", tail)
  if not okHash then return nil end
  return ("%d_%s"):format(size, love.data.encode("string", "hex", digest))
end

local function readAll(mod, size)
  local parts, offset = {}, 0
  while offset < size do
    local length = math.min(CHUNK, size - offset)
    local part = mod.imports:read(IMPORT, offset, length)
    if not part then return nil end
    parts[#parts + 1] = part
    offset = offset + length
  end
  return table.concat(parts)
end

-- Copies a newly attached zip into the cache, or clears the cache when
-- the import was removed. Gives back the stamps to mount, oldest first. -Elvie
local function refresh(mod, say)
  local list = lines(mod.cache:read(LIST))
  local info, err = mod.imports:info(IMPORT)
  if not info then
    if err == "file is missing" and #list > 0 then
      for _, stamp in ipairs(list) do mod.cache:delete(DIR .. stamp .. ".zip") end
      mod.cache:delete(LIST)
      say("info", "look pack import removed, so the imported looks are cleared")
      return {}
    end
    return list
  end
  local size = tonumber(info.size) or 0
  if size > MAX_BYTES then
    say("warn", "look pack is %d MiB; the most it can be is 64 MiB", math.floor(size / 1048576))
    return list
  end
  local stamp = size > 0 and stampOf(mod, size)
  if not stamp then return list end
  -- the zip attached now wins, even one imported before -Elvie
  for i, have in ipairs(list) do
    if have == stamp then
      if i < #list then
        table.remove(list, i)
        list[#list + 1] = stamp
        mod.cache:write(LIST, table.concat(list, "\n") .. "\n")
      end
      return list
    end
  end
  local data = readAll(mod, size)
  if not data or data:sub(1, 2) ~= "PK" then
    say("warn", "the look pack isn't a .zip file")
    return list
  end
  local ok, writeErr = mod.cache:write(DIR .. stamp .. ".zip", data)
  if not ok then
    say("warn", "couldn't keep the look pack: %s", tostring(writeErr))
    return list
  end
  list[#list + 1] = stamp
  mod.cache:write(LIST, table.concat(list, "\n") .. "\n")
  say("info", "look pack imported")
  return list
end

local function isLook(fs, dir, items)
  for _, name in ipairs(items) do
    if name == "meta.json" or LOOK_FILES[name] then return true end
    if name == "gen3" then
      local info = fs.getInfo(dir .. "/gen3")
      if info and info.type == "directory" then return true end
    end
  end
  return false
end

-- Every look folder in a mounted zip: [folder name] = mounted path. Files
-- right at the top of the zip are one look, named after the import. -Elvie
local function findLooks(fs, point, fallbackKey, found)
  local function walk(dir, name, depth)
    local items = fs.getDirectoryItems(dir) or {}
    if isLook(fs, dir, items) then
      found[name] = dir
      return
    end
    if depth >= DEPTH then return end
    table.sort(items)
    for _, item in ipairs(items) do
      if item:sub(1, 1) ~= "." and item ~= "__MACOSX" then
        local info = fs.getInfo(dir .. "/" .. item)
        if info and info.type == "directory" then walk(dir .. "/" .. item, item, depth + 1) end
      end
    end
  end
  walk(point, fallbackKey, 0)
end

-- Sets it all up. opts.root is the sprites folder (default
-- "assets/sprites"). Gives back the imported looks, [folder] = mounted
-- path, or nil when this build can't import (no mod.imports, or LÖVE
-- can't mount a zip from memory). -Elvie
function lookpacks.install(mod, opts)
  opts = opts or {}
  local root = (opts.root or "assets/sprites"):gsub("/+$", "")
  local function say(level, fmt, ...)
    if mod.log and mod.log[level] then pcall(mod.log[level], mod.log, fmt, ...) end
  end
  local fs = love and love.filesystem
  if not (mod.imports and mod.cache and fs and fs.mount and fs.newFileData
      and love.data and love.data.hash) then
    return nil
  end

  local okList, list = pcall(refresh, mod, say)
  if not okList then
    say("warn", "look packs: %s", tostring(list))
    list = lines(mod.cache:read(LIST))
  end

  local found = {}
  for i, stamp in ipairs(list) do
    local data = mod.cache:read(DIR .. stamp .. ".zip")
    local okData, fileData = pcall(fs.newFileData, data or "", stamp .. ".zip")
    local point = ("_lookpacks_%s_%d"):format(tostring(mod.id), i)
    local okMount, mounted = false, false
    if data and okData and fileData then okMount, mounted = pcall(fs.mount, fileData, point) end
    if okMount and mounted then
      findLooks(fs, point, "IMPORTED" .. (i > 1 and i or ""), found)
    else
      say("warn", "couldn't open look pack %d", i)
    end
  end
  if next(found) == nil then return found end

  -- assets/sprites/<folder>/rest, for an imported folder, as its mounted
  -- path. Nothing with ".." in it. -Elvie
  local prefix = root .. "/"
  local function mapped(rel)
    if type(rel) ~= "string" or rel:find("..", 1, true) then return nil end
    rel = rel:gsub("\\", "/")
    if rel:sub(1, #prefix) ~= prefix then return nil end
    local key, rest = rel:sub(#prefix + 1):match("^([^/]+)(.*)$")
    local dir = key and found[key]
    return dir and (dir .. rest:gsub("/+$", ""))
  end
  local function isRoot(rel)
    return type(rel) == "string" and rel:gsub("\\", "/"):gsub("/+$", "") == root
  end

  local function infoOf(path)
    local info = fs.getInfo(path)
    return info and { type = info.type, size = info.size } or nil
  end
  local function listOf(path)
    local out = {}
    for _, name in ipairs(fs.getDirectoryItems(path) or {}) do out[#out + 1] = name end
    table.sort(out)
    return out
  end

  local assets = mod.assets
  local own = { path = assets.path, info = assets.info, list = assets.list, image = assets.image,
    read = mod.read, modInfo = mod.info, modList = mod.list }
  local images = {}

  assets.path = function(self, rel)
    return mapped(rel) or own.path(self, rel)
  end
  assets.info = function(self, rel)
    local path = mapped(rel)
    if path then return infoOf(path) end
    return own.info(self, rel)
  end
  local function list(self, rel, ownList)
    local path = mapped(rel)
    if path then return listOf(path) end
    local out = ownList(self, rel) or {}
    if isRoot(rel) then
      local seen = {}
      for _, name in ipairs(out) do seen[name] = true end
      for name in pairs(found) do
        if not seen[name] then out[#out + 1] = name end
      end
      table.sort(out)
    end
    return out
  end
  assets.list = function(self, rel) return list(self, rel, own.list) end
  if own.image then
    assets.image = function(self, rel)
      local path = mapped(rel)
      if not path then return own.image(self, rel) end
      images[path] = images[path] or love.graphics.newImage(path)
      return images[path]
    end
  end
  if own.read then
    mod.read = function(self, rel)
      local path = mapped(rel)
      if path then return fs.read(path) end
      return own.read(self, rel)
    end
  end
  if own.modInfo then
    mod.info = function(self, rel)
      local path = mapped(rel)
      if path then return infoOf(path) end
      return own.modInfo(self, rel)
    end
  end
  if own.modList then
    mod.list = function(self, rel) return list(self, rel, own.modList) end
  end

  local names = {}
  for name in pairs(found) do names[#names + 1] = name end
  table.sort(names)
  say("info", "imported looks: %s", table.concat(names, ", "))
  return found
end

return lookpacks
