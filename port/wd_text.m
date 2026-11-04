function FB = wd_text(FB, pics, str, x, y)
%WD_TEXT  Write text on a screen image with the game's own font, in capitals.
for ch = upper(str)
    name = sprintf('STCFN%03d', double(ch));
    if ~isKey(pics, name)
        x = x + 4;
        continue;
    end
    FB = wd_blit(FB, pics, name, x, y);
    c = pics(name);
    x = x + size(c.img, 2);
end
end
