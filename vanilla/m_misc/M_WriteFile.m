function ok = M_WriteFile(d, name, bytes) %#ok<INUSD>
%M_WRITEFILE  Write bytes to a file, making its folder if needed. False if that fails.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

folder = fileparts(name);
if ~isempty(folder) && ~isfolder(folder)
    mkdir(folder);
end
fid = fopen(name, 'wb');
if fid < 0
    ok = false;
    return;
end
count = fwrite(fid, bytes, 'uint8');
fclose(fid);
ok = count >= numel(bytes);
end
