function M_QuickLoadResponse(d, ch)
%M_QUICKLOADRESPONSE  The answer to the quickload question.
if ch == double('y')
    M_LoadSelect(d, d.quickSaveSlot);
    S_StartSound(d, 0, d.E.sfx_swtchx);
end
end
