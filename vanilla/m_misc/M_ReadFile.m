function bytes = M_ReadFile(d, name) %#ok<INUSD>
%M_READFILE  The bytes of a file, as a uint8 column.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

fid = fopen(name, 'rb');
if fid < 0
    error('doom:M_ReadFile', 'Couldn''t read file %s', name);
end
bytes = fread(fid, inf, '*uint8');
fclose(fid);
end
