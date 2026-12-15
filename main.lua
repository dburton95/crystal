return function(mod)
  -- looks imported as a zip from the launcher, before anything reads
  -- assets/sprites -Elvie
  local okPacks, packsErr = pcall(function() require("mods.crystal.lookpacks").install(mod) end)
  if not okPacks and mod.log then mod.log:warn("look packs: %s", tostring(packsErr)) end

  local kris = require("mods.crystal.kris")
  local girlMode = require("mods.crystal.girlMode")
  local nbMode = require("mods.crystal.nbMode")
  local lens = require("mods.crystal.lens")
  local scanMods = require("mods.crystal.scanMods")

  local cfg = kris.init(mod)

  if cfg.genderMode == "girl" then
    girlMode.init(mod)
  elseif cfg.genderMode == "enby" then
    nbMode.init(mod)
  end
  -- "boy": neither runs, vanilla male text stands untouched

  -- the LENS screen, with the credits page that was T. KRIS -Elvie
  lens.init(mod, cfg.lens)

end
