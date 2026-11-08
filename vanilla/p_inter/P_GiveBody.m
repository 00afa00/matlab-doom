function given = P_GiveBody(d, p, num)
%P_GIVEBODY  Returns false if the body isn't needed at all.
if d.pl_health(p) >= d.E.MAXHEALTH
    given = false;
    return;
end

d.pl_health(p) = d.pl_health(p) + num;
if d.pl_health(p) > d.E.MAXHEALTH
    d.pl_health(p) = d.E.MAXHEALTH;
end
d.mo_health(d.pl_mo(p)) = d.pl_health(p);

given = true;
end
