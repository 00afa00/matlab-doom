function FB = wd_text(FB, pics, str, x, y)
%WD_TEXT  Write text on a screen image with the game's own font, in capitals.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
