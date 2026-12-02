function [forwardmove, sidemove, angleturn, buttons, chatchar] = G_BuildTiccmd(d)
%G_BUILDTICCMD  Builds a ticcmd from all of the available inputs. The caller stores it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
buttons = 0;
angleturn = 0;
kd = d.gamekeydown;

strafe = kd(d.key_strafe + 1) || d.mousearray(d.mousebstrafe + 2) ~= 0 || d.joyarray(d.joybstrafe + 2) ~= 0;
speed = double(kd(d.key_speed + 1) || d.joyarray(d.joybspeed + 2) ~= 0);

forward = 0;
side = 0;

% Use two stage accelerative turning on the keyboard and joystick.
if d.joyxmove < 0 || d.joyxmove > 0 || kd(d.key_right + 1) || kd(d.key_left + 1)
    d.turnheld = d.turnheld + d.ticdup;
else
    d.turnheld = 0;
end

if d.turnheld < 6                           % SLOWTURNTICS
    tspeed = 2;                             % slow turn
else
    tspeed = speed;
end

% Let movement keys cancel each other out.
if strafe
    if kd(d.key_right + 1), side = side + d.sidemove(speed + 1); end
    if kd(d.key_left + 1), side = side - d.sidemove(speed + 1); end
    if d.joyxmove > 0, side = side + d.sidemove(speed + 1); end
    if d.joyxmove < 0, side = side - d.sidemove(speed + 1); end
else
    if kd(d.key_right + 1), angleturn = angleturn - d.angleturn(tspeed + 1); end
    if kd(d.key_left + 1), angleturn = angleturn + d.angleturn(tspeed + 1); end
    if d.joyxmove > 0, angleturn = angleturn - d.angleturn(tspeed + 1); end
    if d.joyxmove < 0, angleturn = angleturn + d.angleturn(tspeed + 1); end
end

if kd(d.key_up + 1), forward = forward + d.forwardmove(speed + 1); end
if kd(d.key_down + 1), forward = forward - d.forwardmove(speed + 1); end
if d.joyymove < 0, forward = forward + d.forwardmove(speed + 1); end
if d.joyymove > 0, forward = forward - d.forwardmove(speed + 1); end
if kd(d.key_straferight + 1), side = side + d.sidemove(speed + 1); end
if kd(d.key_strafeleft + 1), side = side - d.sidemove(speed + 1); end

% buttons
chatchar = HU_dequeueChatChar(d);

if kd(d.key_fire + 1) || d.mousearray(d.mousebfire + 2) ~= 0 || d.joyarray(d.joybfire + 2) ~= 0
    buttons = bitor(buttons, E.BT_ATTACK);
end

if kd(d.key_use + 1) || d.joyarray(d.joybuse + 2) ~= 0
    buttons = bitor(buttons, E.BT_USE);
    d.dclicks = 0;                          % clear double clicks if hit use button
end

% chainsaw overrides
for i = 0:E.NUMWEAPONS - 2
    if kd(49 + i + 1)                       % '1' + i
        buttons = bitor(buttons, E.BT_CHANGE);
        buttons = bitor(buttons, i * 2^E.BT_WEAPONSHIFT);
        break;
    end
end

% mouse
mf = d.mousearray(d.mousebforward + 2);
if mf ~= 0
    forward = forward + d.forwardmove(speed + 1);
end

% forward double click
if mf ~= d.dclickstate && d.dclicktime > 1
    d.dclickstate = mf;
    if d.dclickstate ~= 0
        d.dclicks = d.dclicks + 1;
    end
    if d.dclicks == 2
        buttons = bitor(buttons, E.BT_USE);
        d.dclicks = 0;
    else
        d.dclicktime = 0;
    end
else
    d.dclicktime = d.dclicktime + d.ticdup;
    if d.dclicktime > 20
        d.dclicks = 0;
        d.dclickstate = 0;
    end
end

% strafe double click
bstrafe = double(d.mousearray(d.mousebstrafe + 2) ~= 0 || d.joyarray(d.joybstrafe + 2) ~= 0);
if bstrafe ~= d.dclickstate2 && d.dclicktime2 > 1
    d.dclickstate2 = bstrafe;
    if d.dclickstate2 ~= 0
        d.dclicks2 = d.dclicks2 + 1;
    end
    if d.dclicks2 == 2
        buttons = bitor(buttons, E.BT_USE);
        d.dclicks2 = 0;
    else
        d.dclicktime2 = 0;
    end
else
    d.dclicktime2 = d.dclicktime2 + d.ticdup;
    if d.dclicktime2 > 20
        d.dclicks2 = 0;
        d.dclickstate2 = 0;
    end
end

forward = forward + d.mousey;
if strafe
    side = side + d.mousex * 2;
else
    angleturn = angleturn - d.mousex * 8;
end

d.mousex = 0;
d.mousey = 0;

maxplmove = d.forwardmove(2);
if forward > maxplmove
    forward = maxplmove;
elseif forward < -maxplmove
    forward = -maxplmove;
end
if side > maxplmove
    side = maxplmove;
elseif side < -maxplmove
    side = -maxplmove;
end

% forwardmove and sidemove are signed chars, angleturn a short.
forwardmove = mod(forward + 128, 256) - 128;
sidemove = mod(side + 128, 256) - 128;
angleturn = mod(angleturn + 32768, 65536) - 32768;

% special buttons
if d.sendpause
    d.sendpause = false;
    buttons = bitor(E.BT_SPECIAL, E.BTS_PAUSE);
end

if d.sendsave
    d.sendsave = false;
    buttons = bitor(bitor(E.BT_SPECIAL, E.BTS_SAVEGAME), d.savegameslot * 2^E.BTS_SAVESHIFT);
end
end
