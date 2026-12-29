# 1NSANE: Recompiled

An unofficial native PC version of **1NSANE** (Invictus / Codemasters, 2000), the off-road
racer, for **Linux** and **Windows**, made by static recompilation: the game's own Game.exe is
translated into C on your computer and built against a new stand-in for Windows and DirectX 7
on SDL3 and Vulkan. The game plays as it did; everything new is an option, and with every
option off it runs exactly as shipped.

> **Alpha.** This is an early test version. It has only been tested on the author's own two
> computers (listed under [Tested on](#tested-on)); expect problems on others, and please report
> them in Issues.

**Bring your own game.** This repository holds only the translator and the runtime, never any of
the game's code or data. You need your own copy of the **GOG release** of 1NSANE (Game.exe and
its data are checked against the GOG files before anything is built).

## What's new

All optional, from the game's own menus (Options > Video Options > More Video Options, and
Options > Enhanced Options; the ones that can change mid-race are in the pause menu too):

- Any resolution, widescreen at the screen's own shape, window or full screen, VSYNC, FRAME LIMIT
- Draw distance up to 8 times the original (AUTO: as far as the camera can see), distance fade
- Ray-traced shadows, ambient occlusion and reflections; volumetric smoke and dust
- Headlights at night that light the road, with shadows, glowing lamps and a VOLUMETRIC option
- Anti-aliasing: 4X supersampling, AMD FSR 2, NVIDIA DLSS (Windows, RTX cards), or TAA, our own
  light temporal upscaler; RENDER SCALE with AUTO; COLOUR PRECISION HIGH
- Up to 15 opponents (16 cars), with points for every place in championships
- Car classes reorganized, a STOCK CARS list, START CAMERA
- Orbit cameras (`camera_orbit = on`, from LIMONADE3's fork): the chase cameras (F5, F6) swing
  round the car with the right stick, keeping it in the middle; helicopter 1 (F5) and the external
  view (F7) turn all the way round and swing back behind the car a second after you let go
  (`camera_deadzone`, percent, default 15, for a drifting stick)
- REAR VIEW SOUND: left and right as you see them while you look back, for the in-car and chase cameras
  (the original keeps them as if you looked ahead)
- HUD SIZE: LARGE makes the race HUD bigger in widescreen, a third at 16:9, as GOG's widescreen patch does
- On fast screens the race HUD's checkpoint panel flashes at its 60 fps pace (`hud_fps`, 30 steps a
  second), no longer non-stop while the arrow points at the flag carrier (`hud_flag_flash = on` for
  the original), and `menu_fps` (off) can hold the menus to a frame rate such as 60 outside a race; 0 for either gives the
  original's one step a drawn frame (from LIMONADE3's fork)
- Fan cars and maps loaded straight from their downloads (FAN CARS & MAPS), with fixes for the
  common problems in them
- Keyboard and controller together, hot-plugging, rumble, controller button prompts and control
  hints
- Sharp text: FONT draws the game's letters from 1nsaneFont, a font made to match them, at any
  resolution
- Skip the intro videos with any controller button, or turn them off
- The game's cheats as switches (Enhanced Options > Cheats)

## Getting it

- **Players (Linux):** download the AppImage from
  [Releases](https://github.com/AntAir267/1nsane-recompiled/releases), make it executable and open
  it. It holds everything needed but the game (the translator, a compiler and the runtime): it
  asks for your GOG copy (the GOG installer, or the folder it installed), checks it, builds the game
  on your computer once (about a minute), and plays it; after that it opens straight into the game.
  It needs 64-bit Linux from 2020 or later (glibc 2.31), a graphics driver with Vulkan 1.3, and
  about 1.5 GB free; the intro videos play when ffmpeg is installed. `tools/release/linux.sh` makes it.
- **Players (Windows):** download the zip from
  [Releases](https://github.com/AntAir267/1nsane-recompiled/releases), unzip it anywhere and open
  `1nsane-recompiled.exe` in its folder; it does the same as the Linux one. It needs 64-bit
  Windows 10 or 11, a graphics driver with Vulkan 1.3, and about 2 GB free. The program isn't
  signed, so Windows may warn about it first (More info, then Run anyway).
- **Developers:** see [BUILDING.md](BUILDING.md).

Fan cars and maps are kept in a separate repository
([1nsane-recompiled-fan-pack](https://github.com/AntAir267/1nsane-recompiled-fan-pack)); the
download offers to fetch them.

## Tested on

Mostly on these two computers:

- **Linux:** handheld laptop with an AMD processor and its built-in Radeon graphics, 32 GB RAM; Ubuntu 26.04.1 LTS, Linux 7.0, KDE Plasma 6.6 (Wayland), Mesa 26.2.3
  (RADV). Played at 2560x1440. The finished Linux AppImage has also been tested
  on a PC with an NVIDIA GeForce RTX 4070 and on clean Ubuntu 20.04 and 24.04.
- **Windows:** desktop PC: AMD Ryzen 7, NVIDIA GeForce RTX 4070 (driver 617.14), 4K HDR
  display; Windows 11 Pro 25H2 (build 26200). The finished Windows download (0.3.1) has been
  tested on another desktop PC: NVIDIA GeForce RTX 3060, Windows 11. 0.3.2 has been set up
  and played on a third, by one of our players: NVIDIA GeForce RTX 3070.

## Layout

- `tools/` the translator (Python + Capstone): pe.py, x86.py, discover.py, codegen.py, recomp.py;
  fsr2_shaders.py compiles FSR 2's shaders for the build
- `builds/` what is known about each supported Game.exe (addresses only) and the GOG files' hashes
- `runtime/` the Windows/DirectX stand-in the translated code runs on
- `assets/` the controller icons, 1nsaneFont and the car class table
- `third_party/` SDL3, FSR 2 and the DLSS SDK, fetched and built locally (see its README.md;
  never committed)
- `gen/`, `build/` the generated C and the build (from your Game.exe; never committed)

## Credits and licence

With special thanks to [80T](https://github.com/80T), **The World's Most 1NSANE Bughunter**.

See [CREDITS.md](CREDITS.md). This project's own code is released into the public domain
([LICENSE](LICENSE)); the libraries and assets it uses keep their own licences.

1NSANE is a trademark of its owners. This project is not made, endorsed or supported by
Invictus Games, Codemasters or the game's current owners.
