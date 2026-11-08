function F_Ticker(d)
%F_TICKER  Advance the finale.
E = d.E;
commercial = strcmp(d.gamemode, 'commercial');
% check for skipping
if commercial && d.finalecount > 50
    % go on to the next level
    pressed = false;
    for i = 1:4
        if d.cmd_buttons(i)
            pressed = true;
            break;
        end
    end
    if pressed
        if d.gamemap == 30
            F_StartCast(d);
        else
            d.gameaction = E.ga_worlddone;
        end
    end
end

% advance animation
d.finalecount = d.finalecount + 1;

if d.finalestage == 2
    F_CastTicker(d);
    return;
end

if commercial
    return;
end

if d.finalestage == 0 && d.finalecount > numel(d.finaletext) * 3 + 250
    d.finalecount = 0;
    d.finalestage = 1;
    d.wipegamestate = -1;                   % force a wipe
    if d.gameepisode == 3
        S_StartMusic(d, E.mus_bunny);
    end
end
end
