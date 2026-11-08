function I_StopSound(d, handle)
%I_STOPSOUND  Stops the sound with this handle, if it is playing.
if ~d.snd_on, return; end
d.mix_active(d.mix_handle == handle) = false;
end
