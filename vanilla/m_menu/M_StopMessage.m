function M_StopMessage(d)
%M_STOPMESSAGE  Put a message away.
d.menuactive = d.messageLastMenuActive;
d.messageToPrint = 0;
end
