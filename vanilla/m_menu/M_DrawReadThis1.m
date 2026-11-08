function M_DrawReadThis1(d)
%M_DRAWREADTHIS1  Read This! page 1.
d.inhelpscreens = true;
switch d.gamemode
    case 'commercial'
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP');
    case {'shareware', 'registered', 'retail'}
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP1');
end
end
