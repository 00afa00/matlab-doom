# MATLAB DOOM

> Unofficial fan project. It is not affiliated with, endorsed by or sponsored by id Software, ZeniMax
> Media, Bethesda or MathWorks. See [License and trademarks](#license-and-trademarks).

Doom in pure MATLAB. No toolboxes and no MEX files are needed. Sound and music play through
MATLAB's built-in Java.

The repository holds two separate engines:

| Folder | What it is | Start it with |
|---|---|---|
| `vanilla/` | A line-by-line translation of id Software's Doom C source (`linuxdoom-1.10`), checked tic by tic and frame by frame against the C program | `play_vanilla.bat` |
| `port/` | The first engine, which plays Doom-format WAD files. It has its own structure and uses Doom's rules and values | `play_port.bat` |

The `.bat` files use the MATLAB on your PATH, or else one in `Program Files\MATLAB`. The project has been
tested with MATLAB R2026b.

The default game data is Freedoom 0.13.0. Its license is in `wad/FREEDOOM-COPYING.txt`. To play the
original game, use your own `DOOM.WAD`.

Progress notes and open issues are in `PROGRESS.md`.

This project was developed with the help of Claude (Anthropic), using Claude Code.

## vanilla/: the source port

```matlab
cd matlab-doom\vanilla
doom                                   % title screen
doom('C:\path\DOOM.WAD')               % your own WAD file
doom('-warp', '1', '3', '-skill', '4') % Doom's own command-line parameters
```

On Windows, `play_vanilla.bat` does the same and passes its parameters to Doom, for example
`play_vanilla -warp 1 3`.

`doom` first looks for the shareware `doom1.wad` in `matlab-doom-ref\wad\`, next to the `matlab-doom` folder, and
otherwise opens `wad\freedoom1.wad`. The game opens in a 960 by 720 window (smaller if the screen is),
showing Doom's 320 by 200 picture at 4:3. Closing the window ends the game.

Saved games are `saves\doomsav0.dsg` to `doomsav5.dsg`, and the settings are in `saves\.doomrc`. The
content behaves as in C, but the file format is different, so saves from the C version do not open.

### Controls

The controls are Doom's original ones, not those of `port/`. WASD does nothing.

| Key | Action |
|---|---|
| Up/Down arrows | forward, back |
| Left/Right arrows | turn |
| `,` and `.` | strafe left, right |
| Alt + Left/Right | strafe |
| Shift | run |
| Ctrl | fire |
| Space | open doors, press switches |
| 1-7 | choose weapon |
| Tab | automap |
| Esc | menu |
| Pause | pause |
| `-` and `=` | smaller and larger view |
| F1 | help |
| F2, F3 | save, load |
| F4 | sound volume |
| F5 | detail level |
| F6, F9 | quick save, quick load |
| F7 | end game |
| F8 | messages on and off |
| F10 | quit |
| F11 | gamma correction |

In the menu, the arrows move, Enter chooses, Backspace goes back and Esc closes it.

**Mouse.** Click the window once to capture the mouse. That click does not fire. Moving the mouse
sideways turns, moving it up and down walks forward and back. The left button fires, the middle button
strafes while held, and the right button walks forward. Esc and the Windows key release the mouse.
Alt held alone for more than a second is taken as Alt+Tab and releases it as well. If another window
takes the focus some other way, the pointer may stay in the window: press Esc.

**Automap**, open with Tab:

| Key | Action |
|---|---|
| `-` and `=` | zoom out, in |
| `0` | show the whole map, press again to go back |
| F | follow the player on and off |
| Arrows | move the map, when follow is off |
| G | grid |
| M | mark a spot |
| C | clear the marks |

**Cheats** are Doom's own and are typed during play, for example `iddqd`, `idkfa`, `idclev13` and
`idspispopd`.

### Parameters

Doom's own command-line parameters work, for example:

| Parameter | Effect |
|---|---|
| `-warp 1 3` | start at episode 1, map 3 |
| `-skill 4` | skill 1 to 5 |
| `-nomonsters`, `-fast`, `-respawn` | game options |
| `-playdemo demo1`, `-timedemo demo1` | play a demo, or play it as fast as possible |
| `-record name` | record a demo |
| `-loadgame 0` | start from save slot 0 |

### Recording a video

Record a demo while you play, then let the game turn it into an MP4:

```matlab
cd matlab-doom\vanilla
doom('-warp', '1', '1', '-record', 'run')   % play; press q to stop recording
demovideo('..\saves\run.lmp')               % writes ..\saves\run.mp4
```

`demovideo` replays the demo with the game's own code, with no window and no clock, and writes every
game tic as a frame, 35 frames a second. The video doesn't stutter even when the game did. Pixels are
enlarged as sharp squares, the view is full size with the status bar, and "MATLAB R20xxx" is written in
Doom's font at the top right. The sound effects come from the game's own mixer, and the music is played
from the game's music calls by Java's software synthesizer. Use the same WAD for recording and for the
video. Don't name the demo after a map such as `e1m1`, because the game would then load the demo instead
of the map. `demovideo('DEMO1')` makes a video of a demo inside the WAD.

| Option | Default | |
|---|---|---|
| `Height` | 960 | Video height. The width is 4:3 |
| `Crf` | 18 | x264 quality. Higher numbers make smaller files |
| `ScreenBlocks` | 10 | View size. 0 keeps the size saved in the game's settings |
| `Label` | true | The MATLAB label |
| `Wad` | as `doom` | The WAD the demo was recorded with |

For DEMO1 (145 s), the default makes 138 MB and `demovideo(f, Height=480, Crf=30)` makes 11 MB.
`demovideo` needs `ffmpeg` on the PATH (on Windows: `winget install --id Gyan.FFmpeg -e`). Without it the
video comes from MATLAB's own encoder, softer and silent, with the sound in a WAV file beside it.

### Tests

The tests compare the game with a build of the C source, which is kept outside the repository in
a `matlab-doom-ref` folder next to `matlab-doom`. See `vanilla/README.md` for the tests, the known differences and
what has not been checked yet. The translation rules are in `vanilla/CONVENTIONS.md`.

On 2026-11-08 all of them passed: the three shareware demos match C at every tic, the 3D view matches
pixel for pixel, and 23 whole-game scenarios (menus, saves, level ends, the finale, Freedoom maps) match
frame by frame.

### Known differences and limits

- A few pixels differ where C reads memory it never set. The tests accept exactly those pixels.
- The reference is version 1.10, not the DOS version 1.9.
- Where C overflows a fixed-size array and corrupts memory, the arrays here are large enough and the
  corruption is not copied. Demos that depend on it may play differently.
- Multiplayer network code is not translated.
- Not checked yet: Doom 2, the later episodes of the full game, play with a real keyboard and mouse,
  and listening to the sound.

## port/: the first engine

```matlab
cd matlab-doom\port
doomwad                              % title screen and menu
doomwad('E2M2')                      % one map, medium skill, no menu
doomwad('', 'C:\path\DOOM.WAD')      % your own WAD file, with the menu
```

On Windows, double-click `play_port.bat`. `play_port E2M2` starts that map directly.

| Key | Action |
|---|---|
| W/S or Up/Down | forward, back |
| A/D | strafe |
| Left/Right or Q/E | turn |
| Mouse | turn: click the window once, Esc or Alt releases the mouse |
| Shift | run |
| Ctrl, F or left mouse button | fire |
| 1-7 | choose weapon |
| Space | doors, switches, level exit, continue after death |
| Tab or H | automap |
| + / - | zoom the automap in and out |
| M | music on and off |
| Esc | menu and pause |

The menu has new game, skill choice, save, load and quit. Saves go to `saves/` and only open with
the WAD file they were made with.

### Where the code is

| File | Job |
|---|---|
| `doomwad.m` | Window, keyboard, mouse, main loop, menu actions, level changes |
| `wd_info.m` | All game rules as tables: monsters, weapons, items, line specials |
| `wd_loadwad.m` | WAD reader: maps, textures, sprites, palette |
| `wd_loadpics.m`, `wd_decodepatch.m` | Menu and intermission pictures, picture decoding |
| `wd_anim.m` | Things that change by themselves: animated textures, sector lights, scrolling walls |
| `wd_menu.m` | Menu pages, keys and drawing |
| `wd_intermission.m` | Level results and the next-level screen |
| `wd_automap.m` | Automap |
| `wd_savegame.m` | Save and load |
| `wd_blit.m`, `wd_text.m` | Drawing pictures and text on screen |
| `wd_render.m` | 3D view |
| `wd_hud.m` | Weapon sprite and status bar |
| `wd_move.m` | Player movement and collision |
| `wd_specials.m` | What the map does: doors, lifts, floors, teleports, exits |
| `wd_combat.m` | Weapons, pickups, projectiles, monsters, damage |
| `wd_sound.m`, `wd_soundlumps.m` | Sound effects and music |
| `wd_nextmap.m` | Next map |
| `wd_newworld.m`, `wd_newmover.m` | Level state and moving-sector definition |
| `wd_sector.m`, `wd_linegeom.m`, `wd_crossed.m`, `wd_teledest.m` | Small helpers |

To add a rule, start with `wd_info.m`. Most changes are one line there. For example, what a line
special does is defined in a single line.

### Tests

```matlab
cd matlab-doom\port\tests
wd_selftest      % map loading, rendering, no walking through walls
wd_doortest      % doors, lifts, keys, switches
wd_combattest    % weapons, items, monsters, damage
wd_maptest       % exits, floors, teleports, damaging floors, whether each level can be finished
wd_soundtest     % sound data, the sounds the game asks for, starting playback
wd_gametest      % animation, lights, infighting, skill, menu, automap, saves, a full run with keys
wd_playtest      % a bot plays each map from start to finish: slow, minutes per map
```

### Not in port/ yet

- Left-right panning of sound effects (sound gets quieter with distance, but has no direction)
- Gibbing deaths
- The effects of the invisibility and light amplification power-ups
- The status bar face looking around, wincing and grinning
- Screen melt, episode story texts, end-of-game screen
- Cheat codes, demo recording, multiplayer
- Doom 2 weapons and monsters
- Some rare line specials (see `PROGRESS.md`)

## Folders

```
matlab-doom/
  vanilla/      line-by-line port of the C source
    tests/      tests against the C program
    tools/      build the data tables and the reference program
  port/         first engine
    tests/      tests
  wad/          game data
  saves/        saved games, created on the first save
  raycaster/    our first experiment, a small standalone game (doom.m)
```

## License and trademarks

All code in this repository (`vanilla/`, `port/`, `raycaster/` and the launch scripts) is licensed under
the GNU General Public License version 2. See `COPYING`. It comes with no warranty.

- `vanilla/` is based on the Doom source code (`linuxdoom-1.10`), Copyright (C) 1993-1996 by id Software,
  Inc. It was translated to MATLAB and adapted on 2026-11-05. The table file `vanilla/data/doomdata.mat`
  is generated from that source by `vanilla/tools/build_data.m` and has the same license.
- `wad/freedoom1.wad` is Freedoom 0.13.0, Copyright (C) 2001-2024 Contributors to the Freedoom project.
  It is not covered by the GPL. Its own license is in `wad/FREEDOOM-COPYING.txt`.
- The original game's data (`DOOM.WAD`, `doom1.wad`) is not included.

DOOM is a trademark of its owner, id Software / ZeniMax Media. MATLAB is a registered trademark of The
MathWorks, Inc. The names are used here only to describe what the project is and what it runs on.
