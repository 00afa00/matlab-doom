function A_SpawnSound(d, mo)
%A_SPAWNSOUND  Travelling cube sound.
S_StartSound(d, mo, d.E.sfx_boscub);
A_SpawnFly(d, mo);
end
