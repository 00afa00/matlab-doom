function I_SetChannels(d)
%I_SETCHANNELS  The table of step widths for pitch. C's int cast truncates.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~isempty(d.snd_steptable), return; end
d.snd_steptable = fix(2 .^ ((-128:127)' / 64) * 65536);
end
