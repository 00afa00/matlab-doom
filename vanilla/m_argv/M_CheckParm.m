function p = M_CheckParm(d, check)
%M_CHECKPARM  The position of a command line parameter, or 0. myargv{p + 1} is C's myargv[p].

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.myargc - 1
    if strcmpi(check, d.myargv{i + 1})
        p = i;
        return;
    end
end
p = 0;
end
