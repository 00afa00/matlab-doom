function eaten = F_Responder(d, event)
%F_RESPONDER  Only the cast takes keys.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.finalestage == 2
    eaten = F_CastResponder(d, event);
    return;
end
eaten = false;
end
