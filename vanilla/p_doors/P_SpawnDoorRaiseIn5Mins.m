function P_SpawnDoorRaiseIn5Mins(d, sec, secnum) %#ok<INUSD>
%P_SPAWNDOORRAISEIN5MINS  Spawn a door that opens after 5 minutes.
E = d.E;

id = d.newThinker();

P_AddThinker(d, id, E.TH_VERTICALDOOR);

d.sec_specialdata(sec) = id;
d.sec_special(sec) = 0;

topheight = P_FindLowestCeilingSurrounding(d, sec);
topheight = wrap32(topheight - 4 * 65536);
d.th_data{id} = struct('type', E.raiseIn5Mins, 'sector', sec, 'topheight', topheight, ...
    'speed', E.VDOORSPEED, 'direction', 2, 'topwait', E.VDOORWAIT, 'topcountdown', 5 * 60 * 35);
end
