# Castaway Mod Loader 0.4 · Cellan's Mod

[Download the Windows x64 package](https://raw.githubusercontent.com/arthurhenriquetb/flashmods/main/CastawayLoader/CastawayLoader-v0.4-Setup.zip) · [Browse the editable ActionScript](Loader/Mods/Cellan%27s%20Mod/castaway2-standard/scripts) · [Mod files only](Cellans-Mod-v0.4.zip)

1. Extract the **CastawayLoader** folder next to **Castaway Collection.exe**. Use a clean install of Castaway Collection 1.30.0.
2. Run **Prepare Tools.cmd** once. The setup package downloads JPEXS 26.6.0 and Temurin 21 from their official GitHub releases and verifies their SHA-256 hashes. The fully extracted portable edition skips this step.
3. Back up your saves, close the game, keep Steam open and run **Loader.exe**. Choose Castaway 2 with keyboard and mouse. The initial compile can take several minutes.

The example is enabled in the standard movie. Controller and Workshop movies keep their original behavior. The loader supports all three games. Move the mod out of Mods to disable it or launch through Steam to play the original. Game saves can be shared.

## Sword update

[Download the latest sword update](Cellans-Sword-Update.zip). Extract the Mods folder into CastawayLoader and allow replacements. Apply this after installing the original 0.4 ZIP or either previous sword update. The editable files below already include this fix.

## Vanilla sword smoothing

[CW2-Vanilla-Smoothing.zip](CW2-Vanilla-Smoothing.zip) restores the original Flash bitmap filtering for all six equipped swords. Apply it after any older sword packages. It preserves the 108×25 Scimitar, the other sword artwork and the grip positions. The old Clarity and Restore Smoothing archives predate this Scimitar and can overwrite its bounds.

## Native Scimitar

Apply [CW2-Scimitar.zip](CW2-Scimitar.zip) last, after any older sword or smoothing packages. Extract into CastawayLoader and allow replacements. The 108×25 Scimitar uses the original grip and reach at 1:1 scale. Its inventory copy has independent smoothing and rotation.

## Editing the mod

[Cellan's Mod](Loader/Mods/Cellan%27s%20Mod) contains 33 editable AS3 files, 26 PNGs, 22 shape definitions and 14 sprite definitions. Edit files directly and relaunch. No CMOD, BPS or game archive is included. The scripts were recovered from the compiled mod and adapted to the Steam build. See the [loader guide](Loader/README.txt) for the file layout.

The six swords use the original uploaded PNGs. The placement tool measures each stock sword's reach from the hand to the blade tip. It uses a grip point on the replacement art to calculate one uniform scale and offset in the weapon clip. The player animation keeps control of rotation and perspective. The updated Scimitar uses the stock shape bounds. Inventory icons have independent placements.

[Placement tool](fit_swords.py) · [Sample animation frames](Sword-Preview.png)

The preview shows Dartanian, Militia, Piercer, Regal, Scholar and Scimitar in order. The loader build and exported frames were checked. Live Windows gameplay is untested.

