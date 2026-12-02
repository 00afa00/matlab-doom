function IdentifyVersion(d)
%IDENTIFYVERSION  Find the IWAD and the game mode. With d.iwadpath set that WAD is used, and
%   its lumps tell the mode. Otherwise files are looked for by name, in C's order, in
%   DOOMWADDIR, the current folder, and a folder "wad" next to "vanilla". The default file is
%   .doomrc in the saves folder.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.basedefault = fullfile(d.savedir, '.doomrc');
d.gamemode = '';                            % W_Init fills it in from the lumps when empty

if M_CheckParm(d, '-shdev') || M_CheckParm(d, '-regdev') || M_CheckParm(d, '-comdev')
    d.devparm = true;
end

if ~isempty(d.iwadpath)
    D_AddFile(d, d.iwadpath);
    return;
end

here = fileparts(fileparts(mfilename('fullpath')));
dirs = {getenv('DOOMWADDIR'), '.', fullfile(fileparts(here), 'wad')};
dirs = dirs(~cellfun(@isempty, dirs));
names = {'doom2f.wad', 'commercial'; 'doom2.wad', 'commercial'; 'plutonia.wad', 'commercial'; ...
    'tnt.wad', 'commercial'; 'doomu.wad', 'retail'; 'doom.wad', 'registered'; 'doom1.wad', 'shareware'};
for k = 1:numel(dirs)
    for n = 1:size(names, 1)
        path = fullfile(dirs{k}, names{n, 1});
        if isfile(path)
            d.gamemode = names{n, 2};
            D_AddFile(d, path);
            return;
        end
    end
end

fprintf('Game mode indeterminate.\n');
d.gamemode = 'indetermined';
end
