return function(mod)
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


  --debugging code for scanMods
  local modpacks = scanMods.getPacks(mod, "assets/sprites")
  for _, pack in ipairs(modpacks) do
    print(pack.name)
    for slotName, slot in pairs(pack.assets) do
      for mode, variant in pairs(slot) do
        print("  ", slotName, mode, variant.path, variant.trueColor)
      end
    end
  end


end
