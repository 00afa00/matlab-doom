function doom(varargin)
%DOOM  Plays Doom, starting at the title screen.
%   doom                      the shareware WAD in the reference folder if it is there, else Freedoom
%   doom('C:\path\DOOM.WAD')  a WAD of your choice
%   doom(wad, '-warp', '1', '3', '-skill', '4')  with Doom's own parameters
%   doom('-warp', '1', '3')   the same with the WAD chosen as in the first case
%
%   A click in the window takes hold of the mouse. Esc or Alt+Tab gives it back.
%   Closing the window ends the game.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(here);
vd_path();

args = varargin;
for k = 1:numel(args)
    args{k} = char(args{k});
end
if ~isempty(args) && ~startsWith(args{1}, '-')
    wad = args{1};
    args(1) = [];
else
    wad = fullfile(here, '..', '..', 'matlab-doom-ref', 'wad', 'doom1.wad');
    if ~isfile(wad), wad = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
end
assert(isfile(wad), 'doom:wad', 'WAD not found: %s', wad);

d = G_NewState();
d.iwadpath = wad;
d.myargv = [{'doom'}, args];
d.myargc = numel(d.myargv);
d.fakeclock = false;

% Also runs after an error, or Ctrl+C: sound stops, and the pointer comes back.
cleanup = onCleanup(@() shutdown(d)); %#ok<NASGU>

D_DoomMain(d);
if ~d.quitting, D_DoomLoop(d); end
end

function shutdown(d)
I_ShutdownSound(d);
I_ShutdownMusic(d);
I_ShutdownGraphics(d);
end
