function given = P_GiveArmor(d, p, armortype)
%P_GIVEARMOR  Returns false if the armor is worse than the current armor.
hits = armortype * 100;
if d.pl_armorpoints(p) >= hits
    given = false;    % don't pick up
    return;
end

d.pl_armortype(p) = armortype;
d.pl_armorpoints(p) = hits;

given = true;
end
