function I_WaitVBL(d, count)
%I_WAITVBL  Waits count / 70 of a second, keeping sound going. Nothing with a fake clock.
if d.fakeclock, return; end
t = tic;
while toc(t) < count / 70
    I_UpdateSound(d);
    pause(0.02);
end
end
