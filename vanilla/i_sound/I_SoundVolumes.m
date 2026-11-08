function [leftvol, rightvol] = I_SoundVolumes(vol, sep)
%I_SOUNDVOLUMES  addsfx's left and right volumes, 0 to 127, from a volume and a separation.
%   Volume arrives 0 to 15. DOS multiplied it by 8 for its mixer's 0 to 127, and without that
%   the sounds of this mixer are very quiet.
volume = min(vol * 8, 127);
sep = sep + 1;                  % range is 1 to 256
leftvol = volume - floor(volume * sep * sep / 65536);
sep = sep - 257;
rightvol = volume - floor(volume * sep * sep / 65536);
end
