function P_MovePsprites(d, p)
%P_MOVEPSPRITES  Called every tic by player thinking routine.
for i = 1:2
    % a null state means not active
    if d.psp_state(p, i)
        % drop tic count and possibly change state

        % a -1 tic count never changes
        if d.psp_tics(p, i) ~= -1
            d.psp_tics(p, i) = d.psp_tics(p, i) - 1;
            if ~d.psp_tics(p, i)
                P_SetPsprite(d, p, i, d.st_nextstate(d.psp_state(p, i) + 1));
            end
        end
    end
end

d.psp_sx(p, 2) = d.psp_sx(p, 1);
d.psp_sy(p, 2) = d.psp_sy(p, 1);
end
