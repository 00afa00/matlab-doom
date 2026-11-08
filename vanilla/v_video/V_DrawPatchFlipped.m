function V_DrawPatchFlipped(d, x, y, scrn, patch)
%V_DRAWPATCHFLIPPED  Masks a picture to a screen, mirrored horizontally.
P = W_CachePatch(d, patch);
y = y - P.topoffset;
x = x - P.leftoffset;
if x < 0 || x + P.width > 320 || y < 0 || y + P.height > 200 || scrn < 0 || scrn > 4
    error('doom:V_DrawPatchFlipped', 'Bad V_DrawPatch in V_DrawPatchFlipped');
end
ind = (x + P.width - 1 - P.x) * 200 + y + P.y + 1;
switch scrn
    case 0, d.scr0(ind) = P.v;
    case 1, d.scr1(ind) = P.v;
    case 2, d.scr2(ind) = P.v;
    case 3, d.scr3(ind) = P.v;
    case 4, d.scr4(ind) = P.v;
end
end
