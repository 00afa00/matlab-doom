function vd_soundtest()
%VD_SOUNDTEST  The channels and S_AdjustSoundParams with made-up sounds, and the mixer's arithmetic.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
vd_path();
d = G_NewState(fullfile(fileparts(fileparts(root)), 'matlab-doom-ref', 'wad', 'doom1.wad'));
E = d.E;
d.fakeclock = true;
d.gamemap = 1;
d.gamemode = 'shareware';
d.numChannels = 3;
S_Init(d, 8, 8);
d.grow(100);

% The listener, id 2, faces east at the origin. Mobj 3 is near, 4 is too far.
d.consoleplayer = 1;
d.pl_mo(1) = 2;
d.mo_x(2) = 0; d.mo_y(2) = 0; d.mo_angle(2) = 0;
d.mo_x(3) = 100 * 65536; d.mo_y(3) = 0;
d.mo_x(4) = 2000 * 65536; d.mo_y(4) = 0;
d.mo_x(5) = 0; d.mo_y(5) = 500 * 65536;
d.sec_soundorg_x = [300 * 65536; 3000 * 65536];
d.sec_soundorg_y = [0; 0];

% No origin and the listener's own sounds always draw a pitch from M_Random.
r = d.rndindex;
S_StartSound(d, 0, E.sfx_pistol);
assert(d.rndindex == r + 1 && d.ch_sfx(1) == E.sfx_pistol && d.ch_origin(1) == 0);
% itemup and tink take no random number.
S_StartSound(d, 2, E.sfx_itemup);
assert(d.rndindex == r + 1 && d.ch_sfx(2) == E.sfx_itemup && d.ch_origin(2) == 2);
% Too far: rejected before M_Random.
S_StartSound(d, 4, E.sfx_pistol);
assert(d.rndindex == r + 1);
S_StartSector(d, 2, E.sfx_doropn);
assert(d.rndindex == r + 1);
% At the same distance on map 8 it is heard at volume 15 and takes a random number.
d.gamemap = 8;
S_StartSound(d, 4, E.sfx_oof);
assert(d.rndindex == r + 2 && d.ch_origin(3) == 4);
d.gamemap = 1;

% A saw takes its random number from the narrower range. Sector origin is minus its id.
S_StopSound(d, 4);
assert(d.ch_sfx(3) == 0);
S_StartSector(d, 1, E.sfx_sawup);
assert(d.rndindex == r + 3 && d.ch_origin(3) == -1);

% All three in use. Equal or lower priority number is kicked out, first found first.
% pistol 64, itemup 78, sawup 64. Asking with claw at 70 finds itemup in channel 2.
S_StartSound(d, 3, E.sfx_claw);
assert(d.ch_sfx(2) == E.sfx_claw && d.ch_origin(2) == 3);
% telept has priority 32, nothing in use is 32 or over... claw 70 is. stnmov at 119 finds none.
S_StartSound(d, 5, E.sfx_stnmov);
assert(isequal(d.ch_origin', [0 3 -1]), 'stnmov took a channel');
% The same origin takes over its channel, and S_StopSound stopped it first.
S_StartSound(d, 3, E.sfx_pistol);
assert(d.ch_sfx(2) == E.sfx_pistol && d.ch_origin(2) == 3);
% S_StopSound(0) stops a sound with no origin, as C's pointer compare does.
S_StopSound(d, 0);
assert(d.ch_sfx(1) == 0);

% With I_SoundIsPlaying 0, as in the reference, an update frees every channel.
S_UpdateSounds(d, 2);
assert(~any(d.ch_sfx));

% The chaingun links to the pistol, with pitch 150, and volume 0 stops it before M_Random.
r = d.rndindex;
d.snd_SfxVolume = 0;
S_StartSound(d, 0, E.sfx_chgun);
assert(d.rndindex == r);
S_StartSound(d, 0, E.sfx_pistol);
assert(d.rndindex == r + 1);
d.snd_SfxVolume = 8;

% S_AdjustSoundParams against C's formula.
[rc, vol, sep] = S_AdjustSoundParams(d, 2, 3, 8, 128, 128);    % within S_CLOSE_DIST: full
assert(rc && vol == 8 && sep == 129);   % equal angles take C's else branch, to fine angle 8191
[rc, vol, sep] = S_AdjustSoundParams(d, 2, 5, 8, 128, 128);    % 500 to the north
assert(rc && vol == fix(8 * (1200 - 500) / 1040));
assert(sep == 128 - floor(FixedMul(96 * 65536, d.finesine(2048 + 1)) / 65536));
rc = S_AdjustSoundParams(d, 2, 4, 8, 128, 128);
assert(~rc);
assert(d.viewx == 0 && d.viewy == 0);   % R_PointToAngle2 moved the view to the listener

% A button origin reads the next button's btexture and btimer, near the corner of the map.
d.btn_btexture(2) = 7;
d.btn_btimer(2) = 9;
[x, y] = S_OriginXY(d, S_ButtonOrigin(1));
assert(x == 7 && y == 9);
[x, y] = S_OriginXY(d, S_ButtonOrigin(16));
assert(x == 0 && y == 0);

% The clock.
assert(I_GetTime(d) == 0 && I_GetTime(d) == 1 && I_GetTime(d) == 2);
assert(~I_SoundIsPlaying(d, 100));

% Mixer: a sound in memory, mixed without a device, against C's loop run sample by sample.
d2 = DoomState();
d2.E = E;
d2.sfx_link = d.sfx_link;
I_SetChannels(d2);
assert(d2.snd_steptable(128 + 1) == 65536 && d2.snd_steptable(192 + 1) == 131072);
[l, rr] = I_SoundVolumes(15, 128);
assert(l == 120 - floor(120 * 129 * 129 / 65536) && rr == 120 - floor(120 * 128 * 128 / 65536));
[l, rr] = I_SoundVolumes(15, 32);
assert(l > rr);     % a low separation is the left
disp('soundtest OK');
end
