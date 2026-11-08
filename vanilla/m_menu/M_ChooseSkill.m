function M_ChooseSkill(d, choice)
%M_CHOOSESKILL  A skill was chosen.
if choice == 4                              % nightmare
    M_StartMessage(d, sprintf('are you sure? this skill level\nisn''t even remotely fair.\n\npress y or n.'), ...
        @M_VerifyNightmare, true);
    return;
end
G_DeferedInitNew(d, choice, d.epi + 1, 1);
M_ClearMenus(d);
end
