function ST_Stop(d)
%ST_STOP  Put back the normal palette.
if d.st_stopped
    return;
end
pal = W_CacheLumpNum(d, d.lu_palette);
I_SetPalette(d, pal(1:768));
d.st_stopped = true;
end
