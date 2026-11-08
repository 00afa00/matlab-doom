function S_StartSector(d, sector, sfx)
%S_STARTSECTOR  A sound from a sector's sound origin, the C code's &sec->soundorg.
S_StartSound(d, -sector, sfx);
end
