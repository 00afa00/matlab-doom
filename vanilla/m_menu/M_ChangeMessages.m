function M_ChangeMessages(d, choice) %#ok<INUSD>
%M_CHANGEMESSAGES  Toggle messages on/off.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.showMessages = 1 - d.showMessages;
if ~d.showMessages
    d.pl_message{d.consoleplayer} = 'Messages OFF';
else
    d.pl_message{d.consoleplayer} = 'Messages ON';
end
d.message_dontfuckwithme = true;
end
