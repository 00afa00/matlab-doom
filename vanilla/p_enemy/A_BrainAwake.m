function A_BrainAwake(d, mo) %#ok<INUSD>
%A_BRAINAWAKE  The boss brain wakes up and finds all the target spots.
E = d.E;

% find all the target spots
d.numbraintargets = 0;
d.braintargeton = 0;

thinker = d.th_next(1);
while thinker ~= 1
    if d.th_func(thinker) == E.TH_MOBJ
        m = thinker;

        if d.mo_type(m) == E.MT_BOSSTARGET
            d.braintargets(d.numbraintargets + 1) = m;
            d.numbraintargets = d.numbraintargets + 1;
        end
    end
    thinker = d.th_next(thinker);
end

S_StartSound(d, 0, E.sfx_bossit);
end
