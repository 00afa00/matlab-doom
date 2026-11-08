function G_SaveGame(d, slot, description)
%G_SAVEGAME  Called by the menu task. Description is a 24 byte text string.
d.savegameslot = slot;
d.savedescription = description;
d.sendsave = true;
end
