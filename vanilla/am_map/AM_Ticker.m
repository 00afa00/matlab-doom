function AM_Ticker(d)
%AM_TICKER  Updates on game tick.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.automapactive
    return;
end

d.amclock = d.amclock + 1;

if d.followplayer
    AM_doFollowPlayer(d);
end

% Change the zoom if necessary
if d.ftom_zoommul ~= 65536
    AM_changeWindowScale(d);
end

% Change x,y location
if d.m_paninc_x ~= 0 || d.m_paninc_y ~= 0
    AM_changeWindowLoc(d);
end

% Update light level
% AM_updateLightLev();
end

function AM_changeWindowScale(d)
% Change the scaling multipliers
d.scale_mtof = FixedMul(d.scale_mtof, d.mtof_zoommul);
d.scale_ftom = FixedDiv(65536, d.scale_mtof);

if d.scale_mtof < d.min_scale_mtof
    AM_minOutWindowScale(d);
elseif d.scale_mtof > d.max_scale_mtof
    AM_maxOutWindowScale(d);
else
    AM_activateNewScale(d);
end
end

function AM_maxOutWindowScale(d)
% set the window scale to the minimum size
d.scale_mtof = d.max_scale_mtof;
d.scale_ftom = FixedDiv(65536, d.scale_mtof);
AM_activateNewScale(d);
end

function AM_doFollowPlayer(d)
mo = d.pl_mo(d.am_plr);
x = d.mo_x(mo);
y = d.mo_y(mo);
if d.f_oldloc_x ~= x || d.f_oldloc_y ~= y
    % FTOM(MTOF(x)) - m_w/2
    fx = floor(FixedMul(x, d.scale_mtof) / 65536);
    fy = floor(FixedMul(y, d.scale_mtof) / 65536);
    d.m_x = wrap32(FixedMul(wrap32(fx * 65536), d.scale_ftom) - fix(d.m_w / 2));
    d.m_y = wrap32(FixedMul(wrap32(fy * 65536), d.scale_ftom) - fix(d.m_h / 2));
    d.m_x2 = wrap32(d.m_x + d.m_w);
    d.m_y2 = wrap32(d.m_y + d.m_h);
    d.f_oldloc_x = x;
    d.f_oldloc_y = y;
end
end

function AM_updateLightLev(d) %#ok<DEFNU>
% Not called, as in C: its only call is commented out.
litelevels = [0 4 7 10 12 14 15 15];

% Change light level
if d.amclock > d.am_nexttic
    d.am_lightlev = litelevels(d.am_litelevelscnt + 1);
    d.am_litelevelscnt = d.am_litelevelscnt + 1;
    if d.am_litelevelscnt == numel(litelevels)
        d.am_litelevelscnt = 0;
    end
    d.am_nexttic = d.amclock + 6 - rem(d.amclock, 6);
end
end
