function S_Init(d, sfxVolume, musicVolume)
%S_INIT  Sets channels, sfx and music volume, allocates the channels, clears the sfx lookups.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

fprintf('S_Init: default sfx volume %d\n', sfxVolume);

% Whatever these did with DMX, these are rather dummies now.
I_SetChannels(d);

S_SetSfxVolume(d, sfxVolume);
S_SetMusicVolume(d, musicVolume);

% Free all channels for use.
d.ch_sfx = zeros(d.numChannels, 1);
d.ch_origin = zeros(d.numChannels, 1);
d.ch_handle = zeros(d.numChannels, 1);

% No sounds are playing, and they are not paused.
d.mus_paused = false;

% Note that sounds have not been cached yet.
d.sfx_lumpnum(2:end) = -1;
d.sfx_usefulness(2:end) = -1;
end
