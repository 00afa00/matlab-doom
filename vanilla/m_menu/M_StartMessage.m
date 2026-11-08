function M_StartMessage(d, string, routine, input)
%M_STARTMESSAGE  Show a message, perhaps waiting for an answer.
d.messageLastMenuActive = d.menuactive;
d.messageToPrint = 1;
d.messageString = string;
d.messageRoutine = routine;
d.messageNeedsInput = input;
d.menuactive = true;
end
