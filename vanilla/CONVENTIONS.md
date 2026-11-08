# Translating Doom's C source to MATLAB

The goal is an exact port. The test is that Doom's demos play the same, tic by tic, as the C
source (`tests/vd_tracecompare.m`). Translate line by line, keep the order of every operation,
every random number and every quirk. Do not simplify, vectorise, reorder or fix anything in the
game logic, even when it looks like a bug. Keep C's function and variable names.

## Files
- One folder per C file (`p_map/`), one file per function called from another file (`P_TryMove.m`).
  Functions used only inside their own C file may be local functions in the file that uses them.
- The first argument of every function is `d`, the `DoomState` handle object. File-scope and global
  C variables are its properties. All of them are already declared in `DoomState.m`.
- Comments: brief, plain English, keep the useful ones from C. A file starts with a one-line help.

## Numbers
- Everything is a double holding the exact value of the C integer.
- `fixed_t`: signed 32-bit values. `FixedMul(a, b)`, `FixedDiv(a, b)`. `FRACUNIT` is 65536.
- `angle_t`: unsigned, kept in 0 to 2^32 - 1. After adding or subtracting angles use
  `mod(a, 4294967296)`. `d.E.ANG45`, `ANG90`, `ANG180`, `ANG270`.
- Fine angle: `floor(angle / 524288)` is `angle >> ANGLETOFINESHIFT`. Tables are 1-based:
  `d.finesine(fine + 1)`, `d.finecosine(fine + 1)`, `d.finetangent(fine + 1)`, `d.tantoangle(i + 1)`.
- `x >> n` on a signed value is `floor(x / 2^n)`. `x << n` is `x * 2^n`, then `wrap32` if it can
  overflow. C's integer `/` truncates: `fix(a / b)`. C's `%` on a negative value keeps the sign of the
  dividend: use `rem(a, b)`, and `mod` only when the value cannot be negative.
- Signed overflow wraps in Doom's code. Use `wrap32(x)` wherever a sum, difference or product of
  coordinates can realistically overflow, including differences of two coordinates.
- `P_Random(d)` is the game's random number. Call it exactly as often and in the same order as C.
  `P_Random() - P_Random()` runs left operand first: `r1 = P_Random(d); r2 = P_Random(d); r1 - r2`.
  Chocolate Doom's `P_SubRandom` confirms this order. Arguments of a C call containing P_Random
  run right to left, last argument first, so take them into locals in that order.
- Bits: `bitand(a, b)`, `bitor(a, b)`. To clear: `a - bitand(a, b)`. `bitxor`.
- Booleans: logical or 0/1. `if (ptr)` is `if ptr > 0`.

## Enums and tables
- Enum and #define values keep their C numbers, in `d.E`: `d.E.S_PLAY`, `d.E.MT_PUFF`, `d.E.sfx_pistol`,
  `d.E.MF_SOLID`, `d.E.wp_pistol`, `d.E.GS_LEVEL`. Copy `E = d.E;` to a local in functions using several.
- Values used as an index are 0-based numbers, so add 1: `d.st_tics(state + 1)`, `d.mi_speed(type + 1)`,
  `d.pl_ammo(p, E.am_clip + 1)`, `d.pl_weaponowned(p, w + 1)`, `d.wi_ammo(w + 1)`. State 0 is `S_NULL`.
- Actions: `s = d.st_action(state + 1); if s > 0, d.actions{s}(d, mo); end`. An action taking a mobj
  is `A_Chase(d, mo)`. A weapon action is `A_Punch(d, p, psp)`, with `p` the player number and `psp` 1 or 2.

## Pointers are ids
- A pointer is a 1-based id and NULL is 0. This covers sectors, lines, sides, segs, subsectors, nodes,
  vertexes, mobjs, players and thinkers. `sector_t*` becomes a sector id, and so on.
- `line->frontsector->floorheight` is `d.sec_floorheight(d.ln_frontsector(ln))`.
- `sides[line->sidenum[1]]` is `d.ln_sidenum(ln, 2)`, and a missing side is 0 where C has -1.
- `sector->lines[i]`, 0-based i: `d.sec_linelist(d.sec_linestart(s) + i)`, count `d.sec_linecount(s)`.
- Bounding boxes hold `[top bottom left right]`: `d.ln_bbox(ln, E.BOXTOP + 1)`, `d.tmbbox(E.BOXLEFT + 1)`,
  `d.sec_blockbox(s, k)`.
- `mobj_t`: `mo` is an id, fields are `d.mo_<name>(mo)`. `mo->info->speed` is `d.mi_speed(d.mo_type(mo) + 1)`.
  `mo->state` is the state NUMBER in `d.mo_state(mo)`, so `mo->state->nextstate` is
  `d.st_nextstate(d.mo_state(mo) + 1)` and `mo->state == &states[S_X]` is `d.mo_state(mo) == E.S_X`.
  `mo->player` is a player number or 0. `mo->info` has no field of its own.
- `mo->spawnpoint.x` is `d.mo_spawn_x(mo)`, and likewise `y`, `angle`, `type`, `options`.
- `player_t* player` becomes a player number `p` from 1 to 4, fields `d.pl_<name>(p)`.
  `player->cmd.forwardmove` is `d.cmd_forwardmove(p)`. `player->psprites[i].state` is the state
  number `d.psp_state(p, i + 1)`, with 0 meaning NULL. Also `psp_tics`, `psp_sx`, `psp_sy`.
  Arrays by index: `d.pl_powers(p, E.pw_strength + 1)`, `d.pl_cards(p, E.it_redcard + 1)`.
  `playeringame[i]` is `d.playeringame(i + 1)`, and `consoleplayer` holds a player number 1 to 4.
- `mapthing_t` is passed as separate numbers or a row `[x y angle type options]`, see `d.playerstarts`.
- Texture and flat numbers, and picture numbers, are C's numbers, not ids. 0 is a real flat. Index
  `d.texturetranslation(t + 1)`, `d.flattranslation(f + 1)`, `d.textureheight(t + 1)`.
- `sec->soundorg` has no mobj id. `S_StartSector(d, sec, sfx)` plays from it. `S_StartSound(d, mo, sfx)`
  plays from a mobj, and 0 is no origin.

## Thinkers
- Ids come from `id = d.newThinker()`. A mobj and its thinker share an id. Ids are not reused in a level.
- `P_AddThinker(d, id, d.E.TH_VERTICALDOOR)` etc. `P_RemoveThinker(d, id)`. `th_func(id) = 0` is C's
  `function.acp1 = NULL`, as a plat in stasis uses. Restoring it is `d.th_func(id) = d.E.TH_PLAT`.
- Non-mobj thinkers keep their fields in a struct: `d.th_data{id} = struct('sector', s, 'speed', v, ...)`.
  In a `T_` function take `door = d.th_data{id};`, change it, and store it back before each return, and
  before calling anything that may read it. `T_VerticalDoor(d, id)` and friends take the id.
- `P_RunThinkers` is written already and calls: `P_MobjThinker`, `T_VerticalDoor`, `T_MoveFloor`,
  `T_MoveCeiling`, `T_PlatRaise`, `T_LightFlash`, `T_StrobeFlash`, `T_Glow`, `T_FireFlicker`.
- `sec->specialdata` holds a thinker id, or 0.

## Callbacks
- Iterators take a function handle and call it with `d` first:
  `P_BlockLinesIterator(d, x, y, @PIT_CheckLine)` calls `PIT_CheckLine(d, ln)`.
  `P_BlockThingsIterator(d, x, y, @PIT_CheckThing)` calls `PIT_CheckThing(d, thing)`.
  `P_PathTraverse(d, x1, y1, x2, y2, flags, @PTR_AimTraverse)` calls `PTR_AimTraverse(d, k)`, with `k`
  the index of the intercept: `d.ic_frac(k)`, `d.ic_isaline(k)`, `d.ic_d(k)` (line id or mobj id).
- `P_AproxDistance(dx, dy)`, `P_PointOnLineSide(d, x, y, ln)`, `P_BoxOnLineSide(d, box, ln)`,
  `P_PointOnDivlineSide(x, y, dl)`, `P_LineOpening(d, ln)`, `P_UnsetThingPosition(d, mo)`,
  `P_SetThingPosition(d, mo)`. A `divline_t` is `struct('x', , 'y', , 'dx', , 'dy', )` when passed.
  `d.trace_x`, `trace_y`, `trace_dx`, `trace_dy` hold the global `trace`.
- Other functions keep their C arguments after `d`. `P_SpawnMobj(d, x, y, z, type)` returns an id.
  `P_SpawnMapThing(d, x, y, angle, type, options)`. `P_SpawnPlayer(d, spot)` takes the row
  `[x y angle type options]`. `P_SetMobjState(d, mo, state)` returns a logical.
  `P_DamageMobj(d, target, inflictor, source, damage)`, with 0 for NULL.
  `P_TryMove(d, mo, x, y)`, `P_CheckPosition(d, mo, x, y)`, `P_CheckSight(d, t1, t2)`,
  `P_AimLineAttack(d, t1, angle, distance)` returns the slope,
  `P_LineAttack(d, t1, angle, distance, slope, damage)`, `P_RadiusAttack(d, spot, source, damage)`,
  `P_UseLines(d, p)`, `P_SlideMove(d, mo)`, `P_TeleportMove(d, thing, x, y)`, `P_ChangeSector(d, sector, crunch)`
  returns a logical, `P_CrossSpecialLine(d, ln, side, thing)`, `P_ShootSpecialLine(d, thing, ln)`,
  `P_UseSpecialLine(d, thing, ln, side)`, `P_PlayerInSpecialSector(d, p)`.

## Not translated yet
Sound has empty stand-ins. `S_ChangeMusic(d, music, looping)` too. `P_CheckMissileRange` and the rest
are translated by whoever owns their C file. Errors: `I_Error` becomes `error('doom:name', message)`.
Vanilla Doom has fixed limits, such as `MAXSPECIALCROSS` of 8 and `MAXINTERCEPTS` of 128. Writing past
them corrupts memory in C. Do not emulate that: the arrays here are larger, and just keep counting.

## Screen, pictures and the rest of the game
- `d.scr0` to `d.scr4` are C's `screens[0]` to `screens[4]`: 200-by-320 uint8 matrices, indexed `(y + 1, x + 1)`.
- Drawing must give the same bytes as C, but pixel loops may be vectorised when the result is provably
  identical. Example: a column's texture rows are `mod(floor((frac0 + k * step) / 65536), 128)`. Speed
  matters here: all drawing of a frame should take well under 20 ms. Do not vectorise game logic.
- Pictures: `V_DrawPatch(d, x, y, scrn, patch)`, `V_DrawPatchDirect` the same, with `scrn` 0 to 4 and
  `patch` a lump name or lump number. `V_CopyRect(d, srcx, srcy, srcscrn, width, height, destx, desty, destscrn)`,
  `V_DrawBlock(d, x, y, scrn, width, height, src)`, `V_GetBlock(d, x, y, scrn, width, height)` returns the
  bytes. `P = W_CachePatch(d, patch)` gives a struct with width, height, leftoffset, topoffset (in
  `tools` of v_video). `W_CacheLumpName(d, name)` gives bytes.
- Keys use C's key codes (`KEY_ENTER` is 13, in `d.E`). Events: `D_PostEvent(d, type, data1, data2, data3)`, with type
  `d.E.ev_keydown`, `ev_keyup`, `ev_mouse`, `ev_joystick`.
- `I_GetTime(d)` is the clock in tics. With `d.fakeclock` true it returns one more on every call, as the
  reference program does, so wipes run identically. `I_SetPalette(d, bytes)` receives the 768 palette bytes.
- `d.singletics` true runs one tic per frame, never depending on the clock. Tests use this.
- Single player only: netcode in d_net.c is not translated. Keep two-player demos working as far as the
  rest of the code allows, since `d.playeringame` and `d.netdemo` remain.

## Reference program
`C:\Users\afaru\matlab-doom-ref\build2\reftrace.exe` is the C source with no window. Run it from that folder with
environment variables `DOOMWADDIR=C:/Users/afaru/matlab-doom-ref/wad` and `HOME=C:/Users/afaru/matlab-doom-ref`:
- `REFTRACE=file` writes a line of game state per tic. `REFFRAMES=file` writes a line per finished frame:
  `frame gametic gamestate rndindex paletteSum pixelSum`.
- `REFDUMP=folder` with `REFDUMPEVERY=N` writes every Nth frame as `fNNNNNN.raw`, 64000 bytes, row after row.
- `REFKEYS=file`, lines `gametic d|u keycode`, presses keys. `REFQUIT=tic` ends the run at that gametic.
- Arguments: `-timedemo demo1` plays a demo and exits. No arguments starts at the title. Also Doom's own such as
  `-warp 1 3 -skill 4`, `-nomonsters`. Traces of demo 1 are ready in `..\trace\` and frames in `..\dump\demo1\`.
Both hashes: `sum = mod(sum * 31 + value, 2^32)`, in order. The pixel hash runs row after row over `scr0`.
Do not change this program or anything in the reference folder except to write new output files there.

## Game flow
- `d = G_NewState(wad)` is the logic only, for demo tests. `d = G_NewState()`, then `D_DoomMain(d, args)`, starts everything
  and sets `d.ui_ready`; `G_Ticker` runs the UI's tickers only then. Then `D_RunFrame(d)`, or `D_DoomLoop(d)` until `d.quitting`.
- The reference's clock counts calls, so `I_GetTime` must be called exactly as often as in C. So must `NetUpdate`: with
  `d.singletics` it takes input in the middle of `D_Display` and `R_RenderPlayerView`, and makes keys act 5 tics late, as in C.
- `tests/vd_framecompare.m` compares every frame with the reference, `tests/vd_gametests.m` runs its scenarios. Bytes that C
  reads from memory it never set cannot be matched: past the end of a sprite lump (`R_FlushColumns`), and in low detail the
  clip arrays of a sprite's second post (`R_DrawMaskedColumn`). `d.track_ub` lists those pixels, and only they may differ.
