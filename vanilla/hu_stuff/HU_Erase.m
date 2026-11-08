function HU_Erase(d)
%HU_ERASE  Erase the text from the border around the view.
d.w_message = HUlib_eraseSText(d, d.w_message);
d.w_chat = HUlib_eraseIText(d, d.w_chat);
d.w_title = HUlib_eraseTextLine(d, d.w_title);
end
