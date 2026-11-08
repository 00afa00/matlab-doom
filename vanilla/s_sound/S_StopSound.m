function S_StopSound(d, origin)
%S_STOPSOUND  Stops the first channel with this origin. An origin of 0 matches sounds with none.
for cnum = 1:d.numChannels
    if d.ch_sfx(cnum) && d.ch_origin(cnum) == origin
        S_StopChannel(d, cnum);
        break;
    end
end
end
