function w = M_StringWidth(d, string)
%M_STRINGWIDTH  Find string width from hu_font chars.
w = 0;
ch = double(string);
for i = 1:numel(ch)
    c = ch(i);
    if c >= 97 && c <= 122, c = c - 32; end
    c = c - 33;                             % HU_FONTSTART
    if c < 0 || c >= 63                     % HU_FONTSIZE
        w = w + 4;
    else
        w = w + d.m_fontwidth(c + 1);
    end
end
end
