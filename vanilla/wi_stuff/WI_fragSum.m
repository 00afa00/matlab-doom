function frags = WI_fragSum(d, playernum)
%WI_FRAGSUM  A player's frags. Own frags count against. playernum is 1 to 4.
frags = 0;
f = d.wminfo.plyr(playernum).frags;
for i = 1:4
    if d.playeringame(i) && i ~= playernum
        frags = frags + f(i);
    end
end
% JDC hack - negative frags.
frags = frags - f(playernum);
end
