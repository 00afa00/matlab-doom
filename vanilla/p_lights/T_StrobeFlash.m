function T_StrobeFlash(d, id)
%T_STROBEFLASH  One tic of a strobe light.
flash = d.th_data{id};

flash.count = flash.count - 1;
if flash.count ~= 0
    d.th_data{id} = flash;
    return;
end

if d.sec_lightlevel(flash.sector) == flash.minlight
    d.sec_lightlevel(flash.sector) = flash.maxlight;
    flash.count = flash.brighttime;
else
    d.sec_lightlevel(flash.sector) = flash.minlight;
    flash.count = flash.darktime;
end
d.th_data{id} = flash;
end
