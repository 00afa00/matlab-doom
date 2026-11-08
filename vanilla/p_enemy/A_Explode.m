function A_Explode(d, thingy)
%A_EXPLODE  Blast damage around a mobj, credited to its target.
P_RadiusAttack(d, thingy, d.mo_target(thingy), 128);
end
