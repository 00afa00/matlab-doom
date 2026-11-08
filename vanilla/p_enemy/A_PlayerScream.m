function A_PlayerScream(d, mo)
%A_PLAYERSCREAM  A player's death sound.
E = d.E;

% Default death sound.
sound = E.sfx_pldeth;

if strcmp(d.gamemode, 'commercial') && d.mo_health(mo) < -50
    % IF THE PLAYER DIES LESS THAN -50% WITHOUT GIBBING
    sound = E.sfx_pdiehi;
end

S_StartSound(d, mo, sound);
end
