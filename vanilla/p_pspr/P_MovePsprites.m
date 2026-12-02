function P_MovePsprites(d, p)
%P_MOVEPSPRITES  Called every tic by player thinking routine.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:2
    % a null state means not active
    if d.psp_state(p, i)
        % drop tic count and possibly change state

        % a -1 tic count never changes
        if d.psp_tics(p, i) ~= -1
            d.psp_tics(p, i) = d.psp_tics(p, i) - 1;
            if ~d.psp_tics(p, i)
                P_SetPsprite(d, p, i, d.st_nextstate(d.psp_state(p, i) + 1));
            end
        end
    end
end

d.psp_sx(p, 2) = d.psp_sx(p, 1);
d.psp_sy(p, 2) = d.psp_sy(p, 1);
end
