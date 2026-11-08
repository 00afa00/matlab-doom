function M_SaveSelect(d, choice)
%M_SAVESELECT  User wants to save. Start string input for M_Responder.
% we are going to be intercepting all chars
d.saveStringEnter = 1;
d.saveSlot = choice;
d.saveOldString = d.savegamestrings{choice + 1};
if strcmp(d.savegamestrings{choice + 1}, 'empty slot')
    d.savegamestrings{choice + 1} = '';
end
d.saveCharIndex = numel(d.savegamestrings{choice + 1});
end
