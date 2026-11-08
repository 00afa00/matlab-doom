function h = M_StringHeight(d, string)
%M_STRINGHEIGHT  Find string height from hu_font chars.
h = d.m_fontheight * (1 + sum(string == newline));
end
