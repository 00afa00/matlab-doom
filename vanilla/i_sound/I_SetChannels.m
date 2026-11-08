function I_SetChannels(d)
%I_SETCHANNELS  The table of step widths for pitch. C's int cast truncates.
if ~isempty(d.snd_steptable), return; end
d.snd_steptable = fix(2 .^ ((-128:127)' / 64) * 65536);
end
