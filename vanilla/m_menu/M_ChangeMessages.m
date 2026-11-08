function M_ChangeMessages(d, choice) %#ok<INUSD>
%M_CHANGEMESSAGES  Toggle messages on/off.
d.showMessages = 1 - d.showMessages;
if ~d.showMessages
    d.pl_message{d.consoleplayer} = 'Messages OFF';
else
    d.pl_message{d.consoleplayer} = 'Messages ON';
end
d.message_dontfuckwithme = true;
end
