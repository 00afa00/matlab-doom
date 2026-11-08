function G_PlayerFinishLevel(d, p)
%G_PLAYERFINISHLEVEL  Called when a player completes a level.
d.pl_powers(p, :) = 0;
d.pl_cards(p, :) = 0;
mo = d.pl_mo(p);
d.mo_flags(mo) = d.mo_flags(mo) - bitand(d.mo_flags(mo), d.E.MF_SHADOW);
d.pl_extralight(p) = 0;
d.pl_fixedcolormap(p) = 0;
d.pl_damagecount(p) = 0;
d.pl_bonuscount(p) = 0;
end
