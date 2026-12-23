# Credits

## The game

**1NSANE** (2000) was made by **Invictus Games** and published by **Codemasters**. 1NSANE:
Recompiled is an unofficial fan project, not made, endorsed or supported by them or by the
game's current owners. It contains none of the game's code or data: it works only with your
own copy of the game (the GOG release), translated on your own computer.

## This project

- **Anthony Airdo** ([AntAir267](https://github.com/AntAir267)): the project, its direction and
  testing; the made-up AI drivers' names.
- **80T** ([80T](https://github.com/80T)), **The World's Most 1NSANE Bughunter**: tests every release,
  and finds what everyone else misses.
- Written with **Claude** (Anthropic).

Its own code and files are released into the public domain (LICENSE, the Unlicense); the libraries
and assets below keep their own licences.

## Libraries

Built into the program, each under its own licence:

- **SDL 3** — zlib licence. Copyright © Sam Lantinga and contributors. <https://libsdl.org>
- **AMD FidelityFX Super Resolution 2.2** — MIT licence:

      FidelityFX Super Resolution 2.2
      Copyright (c) 2022-2023 Advanced Micro Devices, Inc. All rights reserved.

      Permission is hereby granted, free of charge, to any person obtaining a copy
      of this software and associated documentation files (the "Software"), to deal
      in the Software without restriction, including without limitation the rights
      to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
      copies of the Software, and to permit persons to whom the Software is
      furnished to do so, subject to the following conditions:

      The above copyright notice and this permission notice shall be included in
      all copies or substantial portions of the Software.

      THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
      IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
      FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
      AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
      LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
      OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
      THE SOFTWARE.

- **FreeType** — FreeType Licence. Portions of this software are copyright © The FreeType
  Project (<https://freetype.org>). All rights reserved.
- **zlib** — zlib licence. Copyright © Jean-loup Gailly and Mark Adler.
- **NVIDIA DLSS** (optional, Windows) — NVIDIA RTX SDKs licence. NVIDIA, DLSS and RTX are
  trademarks of NVIDIA Corporation.
- **Vulkan** — the system's Vulkan loader and drivers.

Used alongside it:

- **Capstone** (the translator's x86 disassembler) — BSD licence. <https://www.capstone-engine.org>
- **libarchive** (reading fan downloads) — BSD licence, the system's copy.
- **FFmpeg** (playing the intro videos) — LGPL/GPL, the system's copy or a separate program
  beside the game. <https://ffmpeg.org> The Windows download's is FFmpeg 9.0.2 under the LGPL 2.1,
  built unchanged from its source release with only what the videos use (licenses/ffmpeg-SOURCE.txt
  in the download says how).
- **GNU libiconv** (Windows, used by SDL 3 there) — LGPL 2.1. Linked on your computer with the rest
  of the game, from the libraries in the download.
- The libraries 7-Zip and libarchive use on Windows, as MSYS2 builds them: bzip2, xz, Zstandard,
  LZ4, BLAKE2, zlib, libiconv, and GCC's runtime libraries (GPL with the GCC runtime exception).
- **7-Zip** (reading old self-extracting fan downloads on Windows, never run as an installer) —
  GNU LGPL with the unRAR restriction. Copyright © Igor Pavlov.
- **innoextract** (unpacking the GOG installer without running it) — zlib licence. Copyright ©
  Daniel Scharrer.

In the download, besides the program's own parts:

- **Zig** (the C compiler that builds the game on your computer) — MIT licence. <https://ziglang.org>
- **Python** (the translator runs on it) — the PSF licence. On Windows it is packed as one
  program with **PyInstaller** (its bootloader: GPL with its exception for packed programs),
  together with the libraries Python uses there: libffi (MIT), mpdecimal (BSD), bzip2, xz,
  Zstandard and zlib. On Linux it is a standalone build of CPython from
  [python-build-standalone](https://github.com/astral-sh/python-build-standalone), with these
  compiled in: OpenSSL (Apache 2.0), libffi and Expat (MIT), mpdecimal, libedit, Zstandard,
  libuuid and bzip2 (BSD), XZ Utils (0BSD), zlib, ncurses (X11 licence), SQLite (public domain)
  and HACL* (MIT).
- Built into the game by Zig: LLVM's **libc++**, **libc++abi** and **libunwind** (Apache 2.0 with
  the LLVM exception), and on Windows the **MinGW-w64** runtime (its own permissive licences).

Each download's licenses/ folder holds each of these licences in full.

## Assets

- **Input Prompts** by **Kenney** (<https://kenney.nl>) — CC0: the controller button icons.
- **Mirabel Gothish** by the **Mirabel Project** — the font the FONT option's MIRABEL draws, and
  the base of **1nsaneFont** (assets/1nsanefont), which adjusts it to the game's own letters.

## Fan content

The fan cars and maps the game can load were made by the **1NSANE modding community** over
many years. They are not part of this repository; the fan pack has its own repository and
credits.
