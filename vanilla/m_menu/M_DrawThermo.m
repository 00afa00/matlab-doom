function M_DrawThermo(d, x, y, thermWidth, thermDot)
%M_DRAWTHERMO  A slider.
xx = x;
V_DrawPatchDirect(d, xx, y, 0, 'M_THERML');
xx = xx + 8;
for i = 1:thermWidth
    V_DrawPatchDirect(d, xx, y, 0, 'M_THERMM');
    xx = xx + 8;
end
V_DrawPatchDirect(d, xx, y, 0, 'M_THERMR');
V_DrawPatchDirect(d, (x + 8) + thermDot * 8, y, 0, 'M_THERMO');
end
