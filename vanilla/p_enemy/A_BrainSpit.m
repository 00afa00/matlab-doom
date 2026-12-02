function A_BrainSpit(d, mo)
%A_BRAINSPIT  The boss shooter sends a cube at the next target spot.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% A static int in C, so it is kept between levels.
d.brainspit_easy = bitxor(d.brainspit_easy, 1);
if d.gameskill <= E.sk_easy && d.brainspit_easy == 0
    return;
end

% shoot a cube at current target
targ = d.braintargets(d.braintargeton + 1);
d.braintargeton = rem(d.braintargeton + 1, d.numbraintargets);

% spawn brain missile
newmobj = P_SpawnMissile(d, mo, targ, E.MT_SPAWNSHOT);
d.mo_target(newmobj) = targ;
d.mo_reactiontime(newmobj) = fix(fix(wrap32(d.mo_y(targ) - d.mo_y(mo)) / d.mo_momy(newmobj)) ...
    / d.st_tics(d.mo_state(newmobj) + 1));

S_StartSound(d, 0, E.sfx_bospit);
end
