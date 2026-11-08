function M_Episode(d, choice)
%M_EPISODE  An episode was chosen.
if strcmp(d.gamemode, 'shareware') && choice
    M_StartMessage(d, sprintf('this is the shareware version of doom.\n\nyou need to order the entire trilogy.\n\npress a key.'), [], false);
    M_SetupNextMenu(d, 'ReadDef1');
    return;
end
% Yet another hack...
if strcmp(d.gamemode, 'registered') && choice > 2
    fprintf(2, 'M_Episode: 4th episode requires UltimateDOOM\n');
    choice = 0;
end
d.epi = choice;
M_SetupNextMenu(d, 'NewDef');
end
