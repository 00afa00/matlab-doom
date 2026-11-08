function A_Fall(d, actor)
%A_FALL  The actor is on the ground, it can be walked over.
d.mo_flags(actor) = d.mo_flags(actor) - bitand(d.mo_flags(actor), d.E.MF_SOLID);

% So change this if corpse objects are meant to be obstacles.
end
