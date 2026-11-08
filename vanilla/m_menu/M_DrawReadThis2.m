function M_DrawReadThis2(d)
%M_DRAWREADTHIS2  Read This! page 2.
d.inhelpscreens = true;
switch d.gamemode
    case {'retail', 'commercial'}
        % This hack keeps us from having to change menus.
        V_DrawPatchDirect(d, 0, 0, 0, 'CREDIT');
    case {'shareware', 'registered'}
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP2');
end
end
