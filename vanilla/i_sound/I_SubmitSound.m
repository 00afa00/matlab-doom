function I_SubmitSound(d)
%I_SUBMITSOUND  D_DoomLoop calls this every frame. With SNDSERV defined in doomdef.h, as here, it
%   does not call I_UpdateSound, so this does. Both mix only what the line lacks.
I_UpdateSound(d);
end
