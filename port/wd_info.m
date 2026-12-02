function I = wd_info()
%WD_INFO  Game rules as data: monsters, projectiles, items, weapons, floors that
%   hurt, boss deaths and what every map line does.
%   Frame fields are strings of sprite frame letters. Times are in tics (1/35 s).

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

%% Monsters
%   type spr   hp  spd  r   h  pain fly idle  walk     wt melee hit missile hit  pain death       attack    proj melee    bullets
rows = {
 3004 'POSS'   20   8  20  56  200 0 'AB' 'ABCD'     4 ''    0  'EFE'    2     'G' 'HIJKL'       'bullet'  0 [0 0]    1
    9 'SPOS'   30   8  20  56  170 0 'AB' 'ABCD'     3 ''    0  'EFE'    2     'G' 'HIJKL'       'bullet'  0 [0 0]    3
 3001 'TROO'   60   8  20  56  200 0 'AB' 'ABCD'     3 'EFG' 3  'EFG'    3     'H' 'IJKLM'       'missile' 1 [3 8]    0
 3002 'SARG'  150  10  30  56  180 0 'AB' 'ABCD'     2 'EFG' 3  ''       0     'H' 'IJKLMN'      ''        0 [4 10]   0
   58 'SARG'  150  10  30  56  180 0 'AB' 'ABCD'     2 'EFG' 3  ''       0     'H' 'IJKLMN'      ''        0 [4 10]   0
 3006 'SKUL'  100   8  16  56  256 1 'AB' 'AB'       6 ''    0  'CD'     2     'E' 'FGHIJK'      'charge'  0 [3 8]    0
 3005 'HEAD'  400   8  31  56  128 1 'A'  'A'        3 'BCD' 3  'BCD'    3     'E' 'GHIJKL'      'missile' 2 [10 6]   0
 3003 'BOSS' 1000   8  24  64   50 0 'AB' 'ABCD'     3 'EFG' 3  'EFG'    3     'H' 'IJKLMNO'     'missile' 3 [10 8]   0
   16 'CYBR' 4000  16  40 110   20 0 'AB' 'ABCD'     3 ''    0  'EFEFEF' [2 4 6] 'G' 'HIJKLMNOP' 'missile' 4 [0 0]    0
    7 'SPID' 3000  12 128 100   40 0 'AB' 'ABCDEF'   3 ''    0  'ABAB'   [2 4] 'I' 'JKLMNOPQRS'  'bullet'  0 [0 0]    3
 2035 'BAR1'   20   0  10  42    0 0 'A'  'A'        5 ''    0  ''       0     ''  'ABCDE'       ''        0 [0 0]    0
};
names = {'type','spr','hp','speed','r','h','pain','fly','idle','walk','walkTics', ...
    'melee','meleeAt','missile','missileAt','painF','death','attack','proj','meleeDmg','bullets'};
I.mon = cell2struct(rows, names, 2);
I.monTypes = [I.mon.type]';

%% Monster sounds, one row for each monster above, in the same order
%   sight                                attack      melee       pain        death
sounds = {
 {'DSPOSIT1','DSPOSIT2','DSPOSIT3'}      'DSPISTOL'  ''          'DSPOPAIN'  {'DSPODTH1','DSPODTH2','DSPODTH3'}
 {'DSPOSIT1','DSPOSIT2','DSPOSIT3'}      'DSSHOTGN'  ''          'DSPOPAIN'  {'DSPODTH1','DSPODTH2','DSPODTH3'}
 {'DSBGSIT1','DSBGSIT2'}                 'DSFIRSHT'  'DSCLAW'    'DSPOPAIN'  {'DSBGDTH1','DSBGDTH2'}
 'DSSGTSIT'                              ''          'DSSGTATK'  'DSDMPAIN'  'DSSGTDTH'
 'DSSGTSIT'                              ''          'DSSGTATK'  'DSDMPAIN'  'DSSGTDTH'
 ''                                      'DSSKLATK'  ''          'DSDMPAIN'  'DSFIRXPL'
 'DSCACSIT'                              'DSFIRSHT'  'DSCLAW'    'DSDMPAIN'  'DSCACDTH'
 'DSBRSSIT'                              'DSFIRSHT'  'DSCLAW'    'DSDMPAIN'  'DSBRSDTH'
 'DSCYBSIT'                              'DSRLAUNC'  ''          'DSDMPAIN'  'DSCYBDTH'
 'DSSPISIT'                              'DSSHOTGN'  ''          'DSDMPAIN'  'DSSPIDTH'
 ''                                      ''          ''          ''          'DSBAREXP'
};
for k = 1:numel(I.mon)
    I.mon(k).sndSee = sounds{k, 1};
    I.mon(k).sndAttack = sounds{k, 2};
    I.mon(k).sndMelee = sounds{k, 3};
    I.mon(k).sndPain = sounds{k, 4};
    I.mon(k).sndDeath = sounds{k, 5};
end
I.barrelType = 2035;
I.spectreType = 58;
I.lostSoulType = 3006;                      % does not count as a kill and never comes back
I.immuneToSplash = [16 7];                  % cyberdemon and spider mastermind

%% Projectiles and short effects
%   spr    fly  boomSpr boom      speed dmg splash r  h  boomTics
rows = {
 'BAL1' 'AB' 'BAL1' 'CDE'      10   3   0     6  8  6     % 1 imp fireball
 'BAL2' 'AB' 'BAL2' 'CDE'      10   5   0     6  8  6     % 2 cacodemon ball
 'BAL7' 'AB' 'BAL7' 'CDE'      15   8   0     6  8  6     % 3 baron ball
 'MISL' 'A'  'MISL' 'BCD'      20  20 128    11  8  8     % 4 rocket
 'PLSS' 'AB' 'PLSE' 'ABCDE'    25   5   0    13  8  4     % 5 plasma
 'BFS1' 'AB' 'BFE1' 'ABCDEF'   25 100   0    13  8  8     % 6 BFG ball
 ''     ''   'PUFF' 'ABCD'      0   0   0     0  0  4     % 7 bullet puff
 ''     ''   'BLUD' 'CBA'       0   0   0     0  0  8     % 8 blood
};
names = {'spr','fly','boomSpr','boom','speed','dmg','splash','r','h','boomTics'};
I.proj = cell2struct(rows, names, 2);
I.PUFF = 7; I.BLOOD = 8; I.ROCKET = 4; I.PLASMA = 5; I.BFG = 6;
I.boomSfx = {'DSFIRXPL', 'DSFIRXPL', 'DSFIRXPL', 'DSBAREXP', 'DSFIRXPL', 'DSRXPLOD', '', ''};

%% Items.  kind: 1 ammo(type,amount) 2 weapon(index,ammo) 3 health(amount,cap)
%   4 armor(class,points) 5 armor bonus 6 soul sphere 7 megasphere 8 backpack
%   9 invulnerability 10 berserk 11 other power-up with no effect yet
%   12 key(1 blue, 2 yellow, 3 red) 13 radiation suit 14 computer map
rows = {
 2007 1 1  10 'PICKED UP A CLIP'
 2048 1 1  50 'PICKED UP A BOX OF BULLETS'
 2008 1 2   4 'PICKED UP 4 SHELLS'
 2049 1 2  20 'PICKED UP A BOX OF SHELLS'
 2010 1 3   1 'PICKED UP A ROCKET'
 2046 1 3   5 'PICKED UP A BOX OF ROCKETS'
 2047 1 4  20 'PICKED UP A CELL'
   17 1 4 100 'PICKED UP A CELL PACK'
 2005 2 2   0 'YOU GOT THE CHAINSAW'
 2001 2 4   8 'YOU GOT THE SHOTGUN'
 2002 2 5  20 'YOU GOT THE CHAINGUN'
 2003 2 6   2 'YOU GOT THE ROCKET LAUNCHER'
 2004 2 7  40 'YOU GOT THE PLASMA GUN'
 2006 2 8  40 'YOU GOT THE BFG'
 2011 3 10 100 'PICKED UP A STIMPACK'
 2012 3 25 100 'PICKED UP A MEDIKIT'
 2014 3  1 200 'PICKED UP A HEALTH BONUS'
 2015 5  1   0 'PICKED UP AN ARMOR BONUS'
 2018 4  1 100 'PICKED UP THE ARMOR'
 2019 4  2 200 'PICKED UP THE HEAVY ARMOR'
 2013 6  0   0 'SOUL SPHERE'
   83 7  0   0 'MEGASPHERE'
    8 8  0   0 'PICKED UP A BACKPACK'
 2022 9  0   0 'INVULNERABILITY'
 2023 10 0   0 'BERSERK'
 2024 11 0   0 'PARTIAL INVISIBILITY'
 2025 13 0   0 'RADIATION SUIT'
 2026 14 0   0 'COMPUTER AREA MAP'
 2045 11 0   0 'LIGHT AMPLIFICATION'
    5 12 1   0 'PICKED UP A BLUE KEY'
   40 12 1   0 'PICKED UP A BLUE SKULL KEY'
    6 12 2   0 'PICKED UP A YELLOW KEY'
   39 12 2   0 'PICKED UP A YELLOW SKULL KEY'
   13 12 3   0 'PICKED UP A RED KEY'
   38 12 3   0 'PICKED UP A RED SKULL KEY'
};
I.itemTypes = cell2mat(rows(:, 1));
I.itemData = cell2mat(rows(:, 2:4));
I.itemMsg = rows(:, 5);

I.countItemTypes = [2014 2015 2013 83 2022 2023 2024 2026 2045];   % count on the level-end screen

%% Solid decorations: type, radius
I.solid = [2028 16; 30 16; 31 16; 32 16; 33 16; 36 16; 37 16; 41 16; 42 16; ...
    43 16; 44 16; 45 16; 46 16; 47 16; 48 16; 54 32; 55 16; 56 16; 57 16; 70 16; ...
    85 16; 86 16; 35 16; 25 16; 26 16; 27 16; 28 16; 29 16];

%% Weapons
%   gun  ready frames  fire letters  fire tics        shots at  flash  flash letters flash tics ammo per
rows = {
 'PUNG' 'A'  'BCDCB'  [4 4 5 4 5]          2    ''     ''   []        0  0   % 1 fist
 'SAWG' 'CD' 'AB'     [4 4]                1    ''     ''   []        0  0   % 2 chainsaw
 'PISG' 'A'  'ABCB'   [4 6 4 5]            2    'PISF' 'A'  7         1  1   % 3 pistol
 'SHTG' 'A'  'AABCDCBA' [3 7 5 5 4 5 5 3]  2    'SHTF' 'AB' [4 3]     2  1   % 4 shotgun
 'CHGG' 'A'  'AB'     [4 4]                [1 2] 'CHGF' 'AB' [5 5]    1  1   % 5 chaingun
 'MISG' 'A'  'BB'     [8 12]               2    'MISF' 'ABCD' [3 4 4 4] 3 1  % 6 rocket launcher
 'PLSG' 'A'  'AB'     [3 20]               1    'PLSF' 'A'  4         4  1   % 7 plasma gun
 'BFGG' 'A'  'ABB'    [20 10 20]           2    'BFGF' 'AB' [11 6]    4  40  % 8 BFG
};
names = {'gun','ready','fire','tics','shotAt','flash','flashF','flashT','ammo','per'};
I.weap = cell2struct(rows, names, 2);
I.slotOrder = {[2 1], 3, 4, 5, 6, 7, 8};    % key 1 cycles chainsaw and fist
I.weapSfx = {'DSPUNCH', 'DSSAWFUL', 'DSPISTOL', 'DSSHOTGN', 'DSPISTOL', 'DSRLAUNC', 'DSPLASMA', 'DSBFG'};

%% Floors that hurt: sector special, damage every 32 tics
I.hurtFloors = [7 5; 5 10; 4 20; 11 20; 16 20];
I.exitWhenLow = 11;                         % this floor ends the level at low health
I.secretSpecial = 9;                        % standing on this floor finds a secret
I.scrollSpecial = 48;                       % a wall line whose texture keeps moving

%% Sector lights: sector special, kind (1 blink, 2 strobe, 3 glow, 4 flicker),
%   dark tics of a strobe, strobes in step with each other
I.sectorLights = [
  1 1  0 0
  2 2 15 0
  3 2 35 0
  4 2 15 0
  8 3  0 0
 12 2 35 1
 13 2 15 1
 17 4  0 0
];

%% Pictures that animate: first and last name, every picture between them in the WAD
I.animTics = 8;
I.animFlats = {
 'NUKAGE1' 'NUKAGE3'; 'FWATER1' 'FWATER4'; 'SWATER1' 'SWATER4'; 'LAVA1' 'LAVA4'
 'BLOOD1' 'BLOOD3'; 'RROCK05' 'RROCK08'; 'SLIME01' 'SLIME04'; 'SLIME05' 'SLIME08'
 'SLIME09' 'SLIME12'
};
I.animTextures = {
 'BLODGR1' 'BLODGR4'; 'SLADRIP1' 'SLADRIP3'; 'BLODRIP1' 'BLODRIP4'; 'FIREWALA' 'FIREWALL'
 'GSTFONT1' 'GSTFONT3'; 'FIRELAV3' 'FIRELAVA'; 'FIREMAG1' 'FIREMAG3'; 'FIREBLU1' 'FIREBLU2'
 'ROCKRED1' 'ROCKRED3'; 'BFALL1' 'BFALL4'; 'SFALL1' 'SFALL4'; 'WFALL1' 'WFALL4'
 'DBRAIN1' 'DBRAIN4'
};

%% Par times in seconds. The fourth episode has none, as in Doom.
I.parEpisodes = [
 30 75 120 90 165 180 180 30 165
 90 90 90 120 90 360 240 30 170
 90 45 90 150 90 90 165 30 135
];
I.parMaps = [30 90 120 120 90 150 120 120 270 90 210 150 150 150 210 150 420 150 210 150 ...
    240 150 180 150 150 300 330 420 300 180 120 30];

%% What happens when the last boss of a type dies on these maps
%   map     boss type  action in wd_specials
I.bossRules = {
 'E1M8'  3003  'lower_666'
 'E2M8'    16  'exit'
 'E3M8'     7  'exit'
 'E4M6'    16  'open_666'
 'E4M8'     7  'lower_666'
};

%% What each map line does. Speed is in units per second.
%   change: 0 none, 1 take the front sector's floor picture, 2 also stop hurting,
%           3 also copy its hurting, 4 copy from the destination neighbour on arrival
%   special  trigger   once action             speed key change stepHeight
rows = {
 % --- Doors pressed directly (the door is the sector behind the line)
   1 'door'   0 'door_raise'         70 0 0 0
  26 'door'   0 'door_raise'         70 1 0 0
  27 'door'   0 'door_raise'         70 2 0 0
  28 'door'   0 'door_raise'         70 3 0 0
  31 'door'   1 'door_open'          70 0 0 0
  32 'door'   1 'door_open'          70 1 0 0
  33 'door'   1 'door_open'          70 3 0 0
  34 'door'   1 'door_open'          70 2 0 0
 117 'door'   0 'door_raise'        280 0 0 0
 118 'door'   1 'door_open'         280 0 0 0
 % --- Doors worked from elsewhere
  29 'switch' 1 'door_raise'         70 0 0 0
  63 'switch' 0 'door_raise'         70 0 0 0
 103 'switch' 1 'door_open'          70 0 0 0
  61 'switch' 0 'door_open'          70 0 0 0
  50 'switch' 1 'door_close'         70 0 0 0
  42 'switch' 0 'door_close'         70 0 0 0
 111 'switch' 1 'door_raise'        280 0 0 0
 114 'switch' 0 'door_raise'        280 0 0 0
 112 'switch' 1 'door_open'         280 0 0 0
 115 'switch' 0 'door_open'         280 0 0 0
 113 'switch' 1 'door_close'        280 0 0 0
 116 'switch' 0 'door_close'        280 0 0 0
 133 'switch' 1 'door_open'         280 1 0 0
  99 'switch' 0 'door_open'         280 1 0 0
 135 'switch' 1 'door_open'         280 3 0 0
 134 'switch' 0 'door_open'         280 3 0 0
 137 'switch' 1 'door_open'         280 2 0 0
 136 'switch' 0 'door_open'         280 2 0 0
   4 'walk'   1 'door_raise'         70 0 0 0
  90 'walk'   0 'door_raise'         70 0 0 0
   2 'walk'   1 'door_open'          70 0 0 0
  86 'walk'   0 'door_open'          70 0 0 0
   3 'walk'   1 'door_close'         70 0 0 0
  75 'walk'   0 'door_close'         70 0 0 0
  16 'walk'   1 'door_close30'       70 0 0 0
  76 'walk'   0 'door_close30'       70 0 0 0
 108 'walk'   1 'door_raise'        280 0 0 0
 105 'walk'   0 'door_raise'        280 0 0 0
 109 'walk'   1 'door_open'         280 0 0 0
 106 'walk'   0 'door_open'         280 0 0 0
 110 'walk'   1 'door_close'        280 0 0 0
 107 'walk'   0 'door_close'        280 0 0 0
  46 'shoot'  0 'door_open'          70 0 0 0
 % --- Lifts and looping platforms
  21 'switch' 1 'lift'              140 0 0 0
  62 'switch' 0 'lift'              140 0 0 0
  10 'walk'   1 'lift'              140 0 0 0
  88 'walk'   0 'lift'              140 0 0 0
 122 'switch' 1 'lift'              280 0 0 0
 123 'switch' 0 'lift'              280 0 0 0
 121 'walk'   1 'lift'              280 0 0 0
 120 'walk'   0 'lift'              280 0 0 0
  53 'walk'   1 'platform_loop'      35 0 0 0
  87 'walk'   0 'platform_loop'      35 0 0 0
  54 'walk'   1 'stop'                0 0 0 0
  89 'walk'   0 'stop'                0 0 0 0
 % --- Floors going down
  23 'switch' 1 'floor_lowest'       35 0 0 0
  60 'switch' 0 'floor_lowest'       35 0 0 0
  38 'walk'   1 'floor_lowest'       35 0 0 0
  82 'walk'   0 'floor_lowest'       35 0 0 0
  37 'walk'   1 'floor_lowest'       35 0 4 0
  84 'walk'   0 'floor_lowest'       35 0 4 0
 102 'switch' 1 'floor_highest'      35 0 0 0
  45 'switch' 0 'floor_highest'      35 0 0 0
  19 'walk'   1 'floor_highest'      35 0 0 0
  83 'walk'   0 'floor_highest'      35 0 0 0
  71 'switch' 1 'floor_highest8'    140 0 0 0
  70 'switch' 0 'floor_highest8'    140 0 0 0
  36 'walk'   1 'floor_highest8'    140 0 0 0
  98 'walk'   0 'floor_highest8'    140 0 0 0
 % --- Floors going up
  18 'switch' 1 'floor_next'         35 0 0 0
  69 'switch' 0 'floor_next'         35 0 0 0
 119 'walk'   1 'floor_next'         35 0 0 0
 128 'walk'   0 'floor_next'         35 0 0 0
 131 'switch' 1 'floor_next'        140 0 0 0
 132 'switch' 0 'floor_next'        140 0 0 0
 130 'walk'   1 'floor_next'        140 0 0 0
 129 'walk'   0 'floor_next'        140 0 0 0
  20 'switch' 1 'floor_next'         17.5 0 2 0
  68 'switch' 0 'floor_next'         17.5 0 2 0
  22 'walk'   1 'floor_next'         17.5 0 2 0
  95 'walk'   0 'floor_next'         17.5 0 2 0
  47 'shoot'  1 'floor_next'         17.5 0 2 0
 101 'switch' 1 'floor_lowest_ceil'  35 0 0 0
  64 'switch' 0 'floor_lowest_ceil'  35 0 0 0
   5 'walk'   1 'floor_lowest_ceil'  35 0 0 0
  91 'walk'   0 'floor_lowest_ceil'  35 0 0 0
  24 'shoot'  1 'floor_lowest_ceil'  35 0 0 0
  55 'switch' 1 'floor_crush'        35 0 0 0
  65 'switch' 0 'floor_crush'        35 0 0 0
  56 'walk'   1 'floor_crush'        35 0 0 0
  94 'walk'   0 'floor_crush'        35 0 0 0
  58 'walk'   1 'floor_up24'         35 0 0 0
  92 'walk'   0 'floor_up24'         35 0 0 0
  15 'switch' 1 'floor_up24'         17.5 0 1 0
  66 'switch' 0 'floor_up24'         17.5 0 1 0
  59 'walk'   1 'floor_up24'         35 0 3 0
  93 'walk'   0 'floor_up24'         35 0 3 0
  14 'switch' 1 'floor_up32'         17.5 0 1 0
  67 'switch' 0 'floor_up32'         17.5 0 1 0
 % --- Stairs
   7 'switch' 1 'stairs'              8.75 0 0 8
   8 'walk'   1 'stairs'              8.75 0 0 8
 127 'switch' 1 'stairs'            140 0 0 16
 100 'walk'   1 'stairs'            140 0 0 16
 % --- Ceilings and crushers
  41 'switch' 1 'ceil_floor'         35 0 0 0
  43 'switch' 0 'ceil_floor'         35 0 0 0
  44 'walk'   1 'ceil_floor8'        35 0 0 0
  72 'walk'   0 'ceil_floor8'        35 0 0 0
  40 'walk'   1 'ceil_highest'       35 0 0 0
  49 'switch' 1 'crusher'            35 0 0 0
  25 'walk'   1 'crusher'            35 0 0 0
  73 'walk'   0 'crusher'            35 0 0 0
   6 'walk'   1 'crusher'            70 0 0 0
  77 'walk'   0 'crusher'            70 0 0 0
  57 'walk'   1 'stop'                0 0 0 0
  74 'walk'   0 'stop'                0 0 0 0
 % --- Leaving the level, and teleporting
  11 'switch' 1 'exit'                0 0 0 0
  52 'walk'   1 'exit'                0 0 0 0
  51 'switch' 1 'exit_secret'         0 0 0 0
 124 'walk'   1 'exit_secret'         0 0 0 0
  39 'walk'   1 'teleport'            0 0 0 0
  97 'walk'   0 'teleport'            0 0 0 0
 125 'walk'   1 'teleport_monster'    0 0 0 0
 126 'walk'   0 'teleport_monster'    0 0 0 0
 % --- Lights
  12 'walk'   1 'light_brightest'     0 0 0 0
  80 'walk'   0 'light_brightest'     0 0 0 0
  13 'walk'   1 'light_255'           0 0 0 0
  81 'walk'   0 'light_255'           0 0 0 0
  35 'walk'   1 'light_35'            0 0 0 0
  79 'walk'   0 'light_35'            0 0 0 0
  17 'walk'   1 'light_strobe'        0 0 0 0
 104 'walk'   1 'light_lowest'        0 0 0 0
 138 'switch' 0 'light_255'           0 0 0 0
 139 'switch' 0 'light_35'            0 0 0 0
};
none = struct('trigger', '', 'once', false, 'action', '', 'speed', 0, 'key', 0, ...
    'change', 0, 'stepHeight', 0);
I.lines = repmat(none, 300, 1);             % row number is special + 1
for k = 1:size(rows, 1)
    I.lines(rows{k, 1} + 1) = struct('trigger', rows{k, 2}, 'once', rows{k, 3} == 1, ...
        'action', rows{k, 4}, 'speed', rows{k, 5}, 'key', rows{k, 6}, ...
        'change', rows{k, 7}, 'stepHeight', rows{k, 8});
end
I.isWalk = strcmp({I.lines.trigger}, 'walk')';
I.isTeleport = strcmp({I.lines.action}, 'teleport')' | strcmp({I.lines.action}, 'teleport_monster')';
end
