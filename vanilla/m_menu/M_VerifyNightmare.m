function M_VerifyNightmare(d, ch)
%M_VERIFYNIGHTMARE  The answer to the nightmare question.
if ch ~= double('y')
    return;
end
G_DeferedInitNew(d, 4, d.epi + 1, 1);       % nightmare
M_ClearMenus(d);
end
