function P_NoiseAlert(d, target, emmiter)
%P_NOISEALERT  If a monster yells at a player, it will alert other monsters to the player.
% A sector can be on one path of the flood twice, once for each count of sound blocks.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if get(0, 'RecursionLimit') < 2 * d.numsectors + 100
    set(0, 'RecursionLimit', 2 * d.numsectors + 100);
end
d.soundtarget = target;
d.validcount = d.validcount + 1;
P_RecursiveSound(d, d.ss_sector(d.mo_subsector(emmiter)), 0);
end

function P_RecursiveSound(d, sec, soundblocks)
% Recursively traverse adjacent sectors, sound blocking lines cut off traversal.
E = d.E;

% wake up all monsters in this sector
if d.sec_validcount(sec) == d.validcount && d.sec_soundtraversed(sec) <= soundblocks + 1
    return;     % already flooded
end

d.sec_validcount(sec) = d.validcount;
d.sec_soundtraversed(sec) = soundblocks + 1;
d.sec_soundtarget(sec) = d.soundtarget;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    if ~bitand(d.ln_flags(check), E.ML_TWOSIDED)
        continue;
    end

    P_LineOpening(d, check);

    if d.openrange <= 0
        continue;   % closed door
    end

    if d.sd_sector(d.ln_sidenum(check, 1)) == sec
        other = d.sd_sector(d.ln_sidenum(check, 2));
    else
        other = d.sd_sector(d.ln_sidenum(check, 1));
    end

    if bitand(d.ln_flags(check), E.ML_SOUNDBLOCK)
        if soundblocks == 0
            P_RecursiveSound(d, other, 1);
        end
    else
        P_RecursiveSound(d, other, soundblocks);
    end
end
end
