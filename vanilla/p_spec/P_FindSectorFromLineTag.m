function s = P_FindSectorFromLineTag(d, ln, start)
%P_FINDSECTORFROMLINETAG  Next sector NUMBER that the line's tag refers to, or -1.
%   START and the result are C's 0-based numbers. A negative LN means no real line and
%   a tag of -LN: this is the local line_t that A_BossDeath and A_KeenDie build in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ln < 0
    tag = -ln;
else
    tag = d.ln_tag(ln);
end

for i = start + 1 : d.numsectors - 1
    if d.sec_tag(i + 1) == tag
        s = i;
        return;
    end
end

s = -1;
end
