function P_StartButton(d, line, w, texture, time)
%P_STARTBUTTON  Start a button counting down till it turns off.
E = d.E;

% See if button is already pressed
for i = 1:E.MAXBUTTONS
    if d.btn_btimer(i) ~= 0 && d.btn_line(i) == line
        return;
    end
end

for i = 1:E.MAXBUTTONS
    if d.btn_btimer(i) == 0
        d.btn_line(i) = line;
        d.btn_where(i) = w;
        d.btn_btexture(i) = texture;
        d.btn_btimer(i) = time;
        d.btn_soundorg(i) = d.ln_frontsector(line);
        return;
    end
end

error('doom:P_StartButton', 'P_StartButton: no button slots left!');
end
