function M_ScreenShot(d)
%M_SCREENSHOT  Save the screen as DOOMnn.pcx in the saves folder.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.scr2 = d.scr0;
name = '';
for i = 0:99
    name = fullfile(d.savedir, sprintf('DOOM%02d.pcx', i));
    if ~isfile(name), break; end
    if i == 99
        error('doom:M_ScreenShot', 'M_ScreenShot: Couldn''t create a PCX');
    end
end
pal = W_CacheLumpName(d, 'PLAYPAL');
le = @(v) uint8([mod(v, 256), floor(v / 256)]);
head = [uint8([10 5 1 8]), le(0), le(0), le(319), le(199), le(320), le(200), zeros(1, 48, 'uint8'), ...
    uint8([0 1]), le(320), le(2), zeros(1, 58, 'uint8')];
data = reshape(d.scr2', 1, []);
flag = bitand(data, 192) == 192;
pack = zeros(1, 2 * numel(data), 'uint8');
at = (1:numel(data)) + cumsum([0 double(flag(1:end - 1))]) + double(flag);
pack(at) = data;
pack(at(flag) - 1) = 193;
M_WriteFile(d, name, [head, pack(1:at(end)), uint8(12), reshape(pal(1:768), 1, [])]);
d.pl_message{d.consoleplayer} = 'screen shot';
end
