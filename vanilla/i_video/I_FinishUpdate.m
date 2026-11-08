function I_FinishUpdate(d)
%I_FINISHUPDATE  Shows screens[0]. With a fake clock, only keeps the hash and count of frames.
if d.fakeclock
    d.pixelSum = I_ScreenHash(d);
    d.frameCounter = d.frameCounter + 1;
    return;
end
% Wipes do not go back to D_DoomLoop for a long time, and the sound must not run dry.
I_UpdateSound(d);
if isempty(d.i_im), return; end
set(d.i_im, 'CData', d.scr0);
drawnow;
end
