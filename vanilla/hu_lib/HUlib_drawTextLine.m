function HUlib_drawTextLine(d, l, drawcursor)
%HULIB_DRAWTEXTLINE  Draw a line of text straight to the screen, and perhaps a cursor.
UNDERSCORE = 95;    % '_'
SPACE = 32;

% draw the new stuff
x = l.x;
for i = 1:l.len
    c = mod(l.l(i), 256);       % unsigned char
    if c >= 97 && c <= 122      % toupper
        c = c - 32;
    end
    if c ~= SPACE && c >= l.sc && c <= UNDERSCORE
        w = d.hu_fontwidth(c - l.sc + 1);
        if x + w > 320
            break;
        end
        V_DrawPatchDirect(d, x, l.y, 0, l.f(c - l.sc + 1));
        x = x + w;
    else
        x = x + 4;
        if x >= 320
            break;
        end
    end
end

% draw the cursor if requested
if drawcursor && x + d.hu_fontwidth(UNDERSCORE - l.sc + 1) <= 320
    V_DrawPatchDirect(d, x, l.y, 0, l.f(UNDERSCORE - l.sc + 1));
end
end
