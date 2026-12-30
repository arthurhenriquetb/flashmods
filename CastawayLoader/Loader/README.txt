CASTAWAY MOD LOADER 0.4  |  Windows x64
Unofficial tool for Castaway Collection. Tested against files from 1.30.0.

PLAY
1. Close the game. Keep Steam open. Use an unmodified installation.
2. Extract CastawayLoader next to Castaway Collection.exe.
3. Run Loader.exe and choose Castaway 2 with keyboard and mouse.
   Cellan's Mod is already active for the standard game. First launch
   compiles the loose scripts. Allow several minutes for this step.
4. Restart the loader after editing files. Move a mod out of Mods to disable
   it. Launch normally from Steam for the original game.

The loader builds a local copy in Cache. It needs write access and enough
free space for another installation. Delete Cache with the game closed to
reset it. The original app.asar stays untouched. Saves and Steam Cloud can
still be shared with the original game. Back up saves before testing.
Only install mods you trust. The executable is unsigned.

MAKE A LOOSE ACTIONSCRIPT MOD
1. Run Export scripts.cmd once. This can take several minutes. Keep the
   Tools folder in place. The compiler and Java runtime are included.
2. Find the script in ExportedScripts. For example, copy
   ExportedScripts/castaway2/scripts/Weapons/Swords/Falcata.as
   to Mods/MyMod/castaway2/scripts/Weapons/Swords/Falcata.as
   Create missing folders. Copy only the files you plan to edit.
3. Edit the copy in a text editor. For a quick test change the itemName
   string from "Falcata" to "Test Sword". Keep the class name, package,
   filename and extension unchanged. Save as UTF-8.
4. Start Loader.exe. It compiles loose sources into a local game copy.
   Restart after changes. Unchanged builds use ScriptCache. No packaging
   or manual compilation required. Share just the MyMod folder.

Examples for the other games
   Mods/MyMod/castaway1/scripts/frame_1/DoAction_2.as
   Mods/MyMod/islandtd/scripts/Items/Ruby.as

COMPATIBILITY AND TROUBLESHOOTING
• This version targets scripts exported by JPEXS 26.6.0 from Collection
  1.30.0. It replaces existing scripts only. Keep the exact capitalization.
  The file index in scripts.json contains paths and source checksums.
• Castaway 1 uses legacy ActionScript. Castaway 2 and Island TD use AS3.
  Decompiled code can need manual corrections. Some classes do not
  round-trip. If compilation fails, check Compiler.log and remove the
  offending script or fix the reported line before relaunching.
• A standard game folder targets every variant. When a controller or
  Workshop script differs, compare its exported version and provide
  a variant-specific copy to keep those features. For example:
  Mods/MyMod/castaway2-deck/scripts/Weapons/Swords/Falcata.as
  Such copies take priority for that movie. A script matching the
  original source checksum is skipped. Two mods changing the same
  source path in the same game folder must be merged manually.
• Scripts compile after patches and image replacements. Replacing a
  class replaces the entire class, including any earlier changes.
  Delete ScriptCache with the game closed to force recompilation.
  To export again, move or rename ExportedScripts first.

MAKE A LOOSE IMAGE MOD
1. Run Export images.cmd once. It writes supported bitmap assets from the
   standard movies to Exported. Rename this folder before exporting again.
2. Find a PNG you want to change. Copy just that file to the matching
   folder in Mods. Create the folders as needed. Example:
   Exported/castaway2/images/4351.png
   Mods/MyMod/castaway2/images/4351.png
3. Edit the copy. Keep its numeric filename, dimensions and PNG format.
4. Run Loader.exe. Share the MyMod folder. No repacking required.

Game folders are castaway1, castaway2 and islandtd. Each targets all
installed variants of its game, including controller versions. You can
also use Mods/castaway2/images/4351.png directly. Numeric names with an
underscore suffix work too. IDs may change in later builds. Shared IDs
affect all uses of that bitmap. A wrong size or missing ID stops loading.

ADVANCED
• Mods/MyMod/castaway2/sprites/123.bin accepts the complete DefineSprite
  body including its original character ID, without the SWF tag header.
  Only top-level definitions are replaced. Frame PNGs and vector exports
  are not supported.
• Mods/MyMod/patches/castaway2.swf.bps applies a BPS patch to the
  uncompressed FWS movie. Use for shape, code and layout changes.
• Mods/castaway2.swf replaces just that exact variant. Use CWS or FWS.
  Supported catalog JSON files can also go directly in Mods. See the
  names produced by Extract originals.cmd.
• Existing .cmod and .swf.bps files still work directly inside Mods.
  Top-level patches run first in filename order. Folder patches and
  whole files are processed next, then loose assets. Later folders win
  for duplicate image or sprite IDs. Patches must match their input.
• The included mod targets castaway2-standard to preserve Workshop
  and controller code. The ordinary castaway2 directory still targets
  all four variants. Use a -standard suffix for base-only scripts.
• shapes/ID.bin replaces an existing DefineShape body. A matching
  shape permits resizing its preceding bitmap. Cellan's Mod also
  uses separate icon images in reserved slots 60000 through 60006.
• Hero_2.as is imported explicitly as Hero to distinguish it from
  the lowercase hero timeline class.

OPTIONAL PACKED MODS
Run Extract originals.cmd to get editable SWFs and catalogs in Originals.
Put changed SWFs or catalogs in Create using the original filenames.
Run Create patch.cmd. Alternatively drop a modified ASAR on Compare.cmd.
Rename MyMod.cmod and move it to Mods. These commands compare supported
SWFs and catalogs only. They do not package loose image folders.

Source included. Build with Go 1.24 on Windows x64:
go build -trimpath -o Loader.exe loader.go loose.go scripts.go

THIRD-PARTY TOOLS
The Tools folder contains the extracted Windows x64 Temurin JRE and
JPEXS distributions. Their legal and license files are included.
JPEXS Free Flash Decompiler 26.6.0 (GPLv3), source and releases
https://github.com/jindrapetrik/jpexs-decompiler/tree/version26.6.0
https://github.com/jindrapetrik/jpexs-decompiler/releases/tag/version26.6.0
Eclipse Temurin JRE 21.0.13.1+2 (GPLv2 with Classpath Exception)
https://github.com/adoptium/temurin21-binaries/releases/tag/jdk-21.0.13.1%2B2
https://github.com/adoptium/jdk21u/tree/8799347eca78
