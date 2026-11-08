function T_FireFlicker(d, id)
%T_FIREFLICKER  One tic of a firelight flicker.
flick = d.th_data{id};

flick.count = flick.count - 1;
if flick.count ~= 0
    d.th_data{id} = flick;
    return;
end

amount = bitand(P_Random(d), 3) * 16;

if d.sec_lightlevel(flick.sector) - amount < flick.minlight
    d.sec_lightlevel(flick.sector) = flick.minlight;
else
    d.sec_lightlevel(flick.sector) = flick.maxlight - amount;
end

flick.count = 4;
d.th_data{id} = flick;
end
