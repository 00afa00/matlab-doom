function M_QuickSaveResponse(d, ch)
%M_QUICKSAVERESPONSE  The answer to the quicksave question.
if ch == double('y')
    M_DoSave(d, d.quickSaveSlot);
    S_StartSound(d, 0, d.E.sfx_swtchx);
end
end
