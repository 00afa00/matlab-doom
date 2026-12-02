function S_ChangeMusic(d, musicnum, looping)
%S_CHANGEMUSIC  Stops the old music and plays this one, unless it is playing already.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if musicnum <= d.E.mus_None || musicnum >= d.E.NUMMUSIC
    I_Error('Bad music number %d', musicnum);
end

if d.mus_playing == musicnum
    return;
end

% Shutdown old music.
S_StopMusic(d);

% Get lumpnum if necessary.
if ~d.mus_lumpnum(musicnum + 1)
    d.mus_lumpnum(musicnum + 1) = W_GetNumForName(d, ['d_' d.mus_name{musicnum + 1}]);
end

% Load and register it.
d.mus_handle(musicnum + 1) = I_RegisterSong(d, d.mus_lumpnum(musicnum + 1));

% Play it.
I_PlaySong(d, d.mus_handle(musicnum + 1), looping);

d.mus_playing = musicnum;
end
