# Crystal Lens
 A player sprite mod for gen1recomp++
<img width="1023" height="769" alt="image" src="https://github.com/user-attachments/assets/9f04bc87-5af2-4607-a83b-673b197f2460" />


## Features
* A drop-in player sprite framework: battle sprites, overworld (walking, bike, fishing), trainer card, rival, name choices and gendered text.
* Comes with Kris from Crystal version as the default.
* Add your own sprites by **importing a zip** from the launcher, or share them as their own **sprite pack mod**. Either way, they survive Crystal Lens updates.
* A **LENS** screen on the START menu to pick your character, look, colours, gender and rival with a live preview, plus a credits page for every look.
* Anything a look is missing comes from the same character's other looks.

## Elvie's looks
Seven more looks for Kris by Elvie, as their own sprite pack mod:

* **HGSS**
* **ROCKET A** and **ROCKET A ZOOM**
* **ROCKET B** and **ROCKET B ZOOM**
* **SYGNA** and **SYGNA ZOOM**

**Download:** [Download Elvie's Look Pack](https://weebsweb.com/gen1recomp/downloads/elvie-1.0.zip)

To install it, import the zip in the launcher like any other mod, and turn it on alongside Crystal Lens. The looks show up under **KRIS** in the options, next to the built-in ones. It's also a good example to copy if you want to [make your own sprite pack mod](#make-a-sprite-pack-mod).

## Adding your own sprites
There are two ways, depending on who the sprites are for:

| | Import a zip | Make a sprite pack mod |
|---|---|---|
| Best for | adding sprites to your own game | sharing sprites with other players |
| What you make | a `.zip` of sprite folders | a small mod: sprite folders + `manifest.json` + `main.lua` |
| Works on phones | yes | yes (installed like any mod) |
| Survives Crystal Lens updates | yes | yes |
| Remove one look | no, removing the import clears them all | yes, disable that mod |

Both use the same [sprite folders](#sprite-folders).

> Don't add folders to Crystal Lens's own `assets/sprites` by hand: updating the mod replaces that folder and your sprites with it.

### Import a zip
1. Zip up one or more [sprite folders](#sprite-folders).
2. In the launcher's mod menu, open Crystal Lens and pick the zip for **Look pack (.zip)**.
3. Start the game. The looks show up in the options next to the built-in ones.

* Inside the zip, put one folder per look, the same as `assets/sprites`. They can sit a few folders down (a zip of `assets/sprites` works), and a zip of just one look's files is fine too. A folder counts when it has a `meta.json` or sprites with the usual file names.
* To add more, import another zip. Its folders join the ones you already have. Where two zips have a folder with the same name, the newer one wins, and an imported folder also wins over a built-in one with the same name.
* To clear them all, remove the import in the launcher.
* A zip can be up to 64 MiB.

### Make a sprite pack mod
A sprite pack mod is a normal gen1recomp mod that hands its sprite folders to Crystal Lens. One mod can carry as many looks as you like. It needs Crystal Lens 3.0.0 or newer.

```
my_sprite_pack/
├── manifest.json
├── main.lua
└── assets/sprites/
    ├── my_look/
    │   ├── meta.json
    │   ├── back.png
    │   └── front.png
    └── my_other_look/
        ├── meta.json
        └── back.png
```

**manifest.json:** give the mod its own `id`, and list `crystal` under `optional_dependencies` so it loads after Crystal Lens:
```json
{
  "id": "my_sprite_pack",
  "name": "My Sprite Pack",
  "version": "1.0.0",
  "api": 2,
  "entry": "main.lua",
  "profile": "content",
  "category": "GRAPHICS",
  "optional_dependencies": ["crystal"],
  "description": "My looks for Crystal Lens",
  "games": ["gen1", "gen2"]
}
```
Use `optional_dependencies`, not `dependencies`. Both make your mod load after Crystal Lens, but the modkit's `pack` command checks a mod on its own and refuses one whose hard dependency isn't part of that check.

**main.lua:** register the mod's sprite folders with Crystal Lens:
```lua
return function(mod)
  local crystal = mod.find("crystal")
  if crystal and crystal.exports.packs then
    crystal.exports.packs.registerModpacks(mod)
  end
end
```

Crystal Lens reads every folder in the pack's `assets/sprites` and adds it to the options, exactly like its own looks. Keep the `if` check: since Crystal Lens is only an optional dependency, it makes your mod do nothing, instead of crashing, when Crystal Lens is missing or too old.

* Each look is remembered in the player's settings as `<mod id>/<folder name>` (for example `my_sprite_pack/my_look`). Renaming the mod's `id` or a folder resets the choice for anyone using it, so pick them once and keep them.
* If a `meta.json` can't be read (a stray comma is the usual cause), a warning naming the file appears in the game's log under your mod, and that look loads without its settings.

## Sprite folders
Each look is one folder: a `meta.json` describing it, plus its images. Only a front or a back sprite is required; everything else is optional.

### Images
`meta.json` names each image, with a Game Boy (`dmg`) version, a full colour (`fullColor`) version, or both:
```json
"backSprite": { "dmg": "back.png", "fullColor": "backColor.png" }
```
A plain name is the `dmg` file: `"backSprite": "back.png"`. If a look only has one of the two, it's used for both. File names are relative to the look's folder.

If `meta.json` doesn't name an image, Crystal Lens looks for the usual file name instead, so older folders without file names in `meta.json` keep working.

| `meta.json` key | What it is | Usual file names (`dmg`, `fullColor`) |
|---|---|---|
| `backSprite` | your battle sprite | `back.png`, `backColor.png` |
| `frontSprite` | front sprite (battle intro, title screen, trainer card) | `front.png`, `frontColor.png` |
| `player` | overworld walking sheet | `overworldWalk.png` |
| `bike` | overworld bike sheet | `overworldBike.png` |
| `fishFront`, `fishBack`, `fishSide` | fishing sprites (Gen 1) | `overworldFishFront.png`, `overworldFishBack.png`, `overworldFishSide.png` |
| `card` | Gen 2 trainer card portrait | `trainerCard.png`, `trainerCardColor.png` |
| `rivalEarly`, `rivalLate`, `rivalChampion` | the rival's battle pics, in order | `rivalEarly.png`, `rivalEarlyColor.png`, … |

Overworld sheets are Game Boy art (4 shades), coloured with the look's `overworldColors`.

### Other meta.json keys
* `packLabel`: the name shown in the options menu. (`label` from older folders still works.) Without one, the folder name is used.
* `character`: groups looks under one **CHARACTER** entry. Looks sharing a `character` show up together, with their `packLabel`s as the choices underneath. A look without one becomes its own character.
* `genderMode`: `"boy"` (vanilla text), `"girl"` (Crystal's re-gendered text) or `"enby"` (gender-neutral text).
* `nameChoices`: a list of names offered at the start of a new game.
* `overworldColors`: exactly four `[r, g, b]` colours (0-255) for the overworld sheets.
* `credit`: a name or a list of names, shown under the look on the LENS credits page.

### Example meta.json
```json
{
  "packLabel": "MY LOOK",
  "character": "KRIS",
  "genderMode": "girl",
  "nameChoices": ["KRIS", "AMANDA", "JUANA", "JODI"],
  "overworldColors": [[255, 255, 255], [255, 173, 99], [1, 99, 198], [0, 0, 0]],
  "credit": "Your name here",
  "backSprite": { "dmg": "back.png", "fullColor": "backColor.png" },
  "frontSprite": { "dmg": "front.png", "fullColor": "frontColor.png" },
  "player": "walk.png"
}
```

Two looks grouped under one character:
```json
{ "packLabel": "DEFAULT LOOK", "character": "ARALE" }
```
```json
{ "packLabel": "BATTLE LOOK", "character": "ARALE" }
```
Both show up under a single **ARALE** entry in **CHARACTER**, with **DEFAULT LOOK** and **BATTLE LOOK** as the sprite choices underneath.

### How missing pieces are filled in
* Your **FRONT SPRITE** choice is the main look for a character. The overworld sheets, `overworldColors`, `nameChoices` and `genderMode` come from it first.
* Anything that look doesn't have comes from the character's other looks, one image at a time.
* An overworld sheet no look provides falls back to the game's own sprite.
* A look with only a back sprite only appears under **BATTLE SPRITE**, so its `genderMode` and `nameChoices` aren't used.

### When changes take effect
* Battle sprites, overworld sprites and colours, and the trainer card follow your choice straight away.
* The title screen, name choices and `genderMode` are set when the game starts, so they need a restart after a change.

## The LENS screen
**LENS** on the START menu (above MODS, or QUIT), or **CRYSTAL LENS** on the OPTION menu, opens the same choices as the mod options, for the game you're playing, with a preview of the look: its front sprite and walking sprite, in full colour. Up and down pick a row, left and right (or A) change it, and B closes it. **CREDITS** (press A) opens the mod's credits, followed by every look and its `credit`.

With [Facets](https://github.com/ElvieBlooms/facets) installed too, the two share one **PRISM** item on both menus instead: a short list with CRYSTAL LENS first and FACETS under it, each with its gem and current setting. Picking one opens its screen, and B there comes back to the list. Emerald Lens joins the same way when it's installed without this mod.

## Gender and the rival
* **GENDER** matters in Crystal, the one game with a choice. **LOOK** (the default): the boy/girl choice is skipped and your character replaces Chris. **MY SAVE** keeps the choice in a new game, and your character replaces whichever player the save picked, Chris or Kris.
* **RIVAL** picks a character for Blue (Red/Blue/Yellow) or Silver (Gold/Silver/Crystal), with a **RIVAL LOOK** row when it has more than one front sprite. **OFF** keeps the game's own rival.
  * Battle pics: the look's `rivalEarly`, `rivalLate` and `rivalChampion` for the rival's battles in order (Gen 1 has three, Gen 2 two), or else its front sprite. Each falls back through the character's other looks.
  * Walking: the character's `player` sheet, coloured with its `overworldColors`. A rival character without one keeps the game's walking sprite. It changes when you next enter a map.
  * Text: the lines about the rival follow the RIVAL LOOK's `genderMode`: Oak's grandson becomes his granddaughter (girl) or grandchild (enby), and he becomes she or they, in Oak's intro, Lance's speech and Gold/Silver/Crystal's lines about the thief. Those lines also stop describing Silver's long red hair, whatever the look. **OFF** keeps the game's own text. The same file does this in Emerald Lens (`rival_text.lua`).

## Trainer card
* **Gold, Silver and Crystal:** the card shows the look's `card` portrait, made for the card's 40x56 portrait box and drawn at its own size, centred. Without one, it shows the front sprite.
* **Red, Blue and Yellow:** the card always shows the front sprite.

## Gen 3 and 4 looks from Emerald Lens
With [Emerald Lens](https://github.com/ElvieBlooms/emerald_lens) installed too, its Gen 3 and 4 looks join the lists here: each one shows up under its character in **FRONT SPRITE** (a label this mod already has for that character gets a `+`). Crystal Lens stays in charge of the choices. While your front sprite is one of Emerald Lens's looks, Emerald Lens draws your player (walking, biking, surfing, fishing and battle pics, in full colour) and this mod steps back; pick one of this mod's looks and it takes over again. Its Game Boy looks come too, except any this mod already has itself, so nothing is listed twice. They can be the rival too, and the text follows an Emerald Lens look's `genderMode` from the next time the game starts, like this mod's own looks.

## For mod authors
Crystal Lens offers two exports:
* `exports.packs.registerModpacks(mod)`: hand over a mod's sprite folders as data, as in [Make a sprite pack mod](#make-a-sprite-pack-mod). Crystal Lens draws them.
* `exports.lens.addLooks(provider)`: add looks that **your** mod draws, the way Emerald Lens does. See the comment above it in `kris.lua`.

## Game support
### Gold and Silver
* Overworld and bike sprites, coloured with the look's `overworldColors`
* Battle sprite choices, in Game Boy or full colour
* The LENS screen and credits
* Girl and enby re-gendering of the text

### Crystal
Crystal is supported alongside Gold and Silver. Crystal has its own gender-choice screen (choosing between Chris and Kris). Since your sprite already comes from your selected look, that screen is skipped automatically so you're not asked a second, separate question, unless **GENDER** is set to **MY SAVE**. Everything above for Gold applies to Crystal as well.
