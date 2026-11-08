function c = HU_dequeueChatChar(d)
%HU_DEQUEUECHATCHAR  The next chat character to send, or 0.
if d.hu_head ~= d.hu_tail
    c = d.chatchars(d.hu_tail + 1);
    d.hu_tail = mod(d.hu_tail + 1, 128);
else
    c = 0;
end
end
