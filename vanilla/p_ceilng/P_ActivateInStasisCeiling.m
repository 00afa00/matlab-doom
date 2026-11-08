function P_ActivateInStasisCeiling(d, line)
%P_ACTIVATEINSTASISCEILING  Restart a ceiling that's in stasis.
for i = 1:d.E.MAXCEILINGS
    c = d.activeceilings(i);
    if c ~= 0 && d.th_data{c}.tag == d.ln_tag(line) && d.th_data{c}.direction == 0
        d.th_data{c}.direction = d.th_data{c}.olddirection;
        d.th_func(c) = d.E.TH_CEILING;
    end
end
end
