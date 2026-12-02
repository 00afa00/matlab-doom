# Doom, translated from its source code to MATLAB

This folder is a line-by-line, pure MATLAB translation of the Doom C source that id Software released
in 1997 (`linuxdoom-1.10`). No toolboxes and no MEX files are needed. Sound and music play through
MATLAB's built-in Java. `port/`, in the parent folder, is a separate, older engine that imitates the
game.

## Running

```matlab
cd C:\Users\afaru\matlab-doom\vanilla
doom                                   % starts at the title screen
doom('C:\path\DOOM.WAD')               % with your own WAD file
doom('-warp', '1', '3', '-skill', '4') % Doom's own parameters
```

On Windows, `oyna_orijinal.bat` in the parent folder does the same.

`doom` first looks for `..\..\matlab-doom-ref\wad\doom1.wad` and otherwise opens Freedoom. The full game
needs your own `DOOM.WAD`. Saves and settings are written to `saves/` in the parent folder.

The keys are Doom's own: arrows to move and turn, Ctrl to fire, Space for doors and switches, Shift to
run, Alt to strafe, 1-7 for weapons, Tab for the automap, Esc for the menu. The full list of keys, mouse
buttons, automap keys and parameters is in the parent folder's `README.md`. Clicking the window
captures the mouse. Esc, the Windows key or Alt+Tab releases it. If another window takes the focus some
other way, the pointer may stay in the window: press Esc.

## Verification

The measure of correctness is the C code itself. `tools/reftrace/build.sh` builds the C source without
a window. That program writes the state of every game tic and a pixel hash of every frame, and it can
also read keys from a file. The tests give MATLAB the same input and compare every tic and every frame.
This tool is only for development and is not needed to play.

| Test | What it compares |
|---|---|
| `tests/vd_demotest` | The state at every game tic of the demos |
| `tests/vd_rendertest` | The pixels of the 3D view in demo frames |
| `tests/vd_hudtest` | Status bar, messages, automap, cheats |
| `tests/vd_gametests` | The whole game: menu, saves, level end, game end, frame by frame |
| `tests/vd_soundtrace` | The order of the sounds played. Takes the folder of sound logs: `vd_soundtrace('C:\Users\afaru\matlab-doom-ref\trace\sound')` |
| `tests/vd_soundtest` | Sound channels and the mixer's arithmetic |
| `tests/vd_musictest` | Converting MUS music to MIDI |
| `tests/vd_windowtest` | The window and the key mapping |

The tests look for the reference program in `C:\Users\afaru\matlab-doom-ref`. That folder is not in the
repository, because it holds downloaded sources and WAD files.

## Known differences and what is not checked

- **Undefined C behaviour:** in a few pixels C reads memory it never allocated. A sprite column runs past
  the end of its lump, and in low detail an uninitialised clipping array is read. Those values depend on
  the state of memory. MATLAB reads zero. The tests accept exactly these pixels, and any other difference
  fails them.
- **The reference is 1.10:** it has not been compared separately with the original DOS version 1.9.
- **Memory overflows:** C's overflowing arrays and counters (`MAXSPECIALCROSS`, `MAXINTERCEPTS`) have
  effects by corrupting memory. Here the arrays are large and the corruption is not imitated. Demos that
  rely on this overflow may play differently.
- **Network:** the multiplayer network code is not translated.
- **Save files:** their content behaves the same as in C, but the file format is different. Saves from
  the C version do not open.
- **Not checked:** the Doom 2 code paths, the later episodes of the full game, a real keyboard and mouse,
  and listening to the sound.

## Folders

Every C file has a folder of the same name: `p_map/`, `r_segs/` and so on. Every function keeps its C
name. The translation rules are in `CONVENTIONS.md`. All of C's global variables are in `DoomState.m`.
`tools/` builds the tables from the C source, and `data/` holds the generated tables.

## License

GNU GPL version 2, see `COPYING` in the parent folder. Based on Doom's C source, Copyright (C) 1993-1996
by id Software, Inc. Translated to MATLAB and adapted on 2026-11-05. `data/doomdata.mat` is generated from
that source and has the same license.
