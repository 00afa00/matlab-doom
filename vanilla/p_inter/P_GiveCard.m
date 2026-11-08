function P_GiveCard(d, p, card)
%P_GIVECARD  Give a key card. card is the C number.
if d.pl_cards(p, card + 1)
    return;
end

d.pl_bonuscount(p) = 6;    % BONUSADD
d.pl_cards(p, card + 1) = 1;
end
