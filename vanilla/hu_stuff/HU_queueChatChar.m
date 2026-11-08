function HU_queueChatChar(d, c)
%HU_QUEUECHATCHAR  Add a character to the queue of chat to send. QUEUESIZE is 128.
if mod(d.hu_head + 1, 128) == d.hu_tail
    d.pl_message{d.hu_plr} = dstrings().HUSTR_MSGU;
else
    d.chatchars(d.hu_head + 1) = c;
    d.hu_head = mod(d.hu_head + 1, 128);
end
end
