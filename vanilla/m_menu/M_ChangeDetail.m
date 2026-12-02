function M_ChangeDetail(d, choice) %#ok<INUSD>
%M_CHANGEDETAIL  FIXME - does not work. Remove anyway? So says C, and it does nothing more.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.detailLevel = 1 - d.detailLevel;
fprintf(2, 'M_ChangeDetail: low detail mode n.a.\n');
end
