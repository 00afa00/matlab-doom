function WI_initAnimatedBack(d)
%WI_INITANIMATEDBACK  Start the background's animations.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if strcmp(d.gamemode, 'commercial')
    return;
end
e = d.wminfo.epsd;
if e > 2
    return;
end
wi = d.wi;
A = wi.anims{e + 1};
for i = 1:numel(A)
    % init variables
    A(i).ctr = -1;
    % specify the next time to draw it
    if A(i).type == wi.ANIM_ALWAYS
        A(i).nexttic = wi.bcnt + 1 + mod(M_Random(d), A(i).period);
    elseif A(i).type == wi.ANIM_RANDOM
        A(i).nexttic = wi.bcnt + 1 + A(i).data2 + mod(M_Random(d), A(i).data1);
    elseif A(i).type == wi.ANIM_LEVEL
        A(i).nexttic = wi.bcnt + 1;
    end
end
d.wi.anims{e + 1} = A;
end
