function T_LightFlash(d, id)
%T_LIGHTFLASH  Do flashing lights.
flash = d.th_data{id};

flash.count = flash.count - 1;
if flash.count ~= 0
    d.th_data{id} = flash;
    return;
end

if d.sec_lightlevel(flash.sector) == flash.maxlight
    d.sec_lightlevel(flash.sector) = flash.minlight;
    flash.count = bitand(P_Random(d), flash.mintime) + 1;
else
    d.sec_lightlevel(flash.sector) = flash.maxlight;
    flash.count = bitand(P_Random(d), flash.maxtime) + 1;
end
d.th_data{id} = flash;
end
