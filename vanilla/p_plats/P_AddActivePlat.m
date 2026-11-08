function P_AddActivePlat(d, plat)
%P_ADDACTIVEPLAT  Add a plat to the first free slot of activeplats.
for i = 1:d.E.MAXPLATS
    if d.activeplats(i) == 0
        d.activeplats(i) = plat;
        return;
    end
end
error('doom:P_AddActivePlat', 'P_AddActivePlat: no more plats!');
end
