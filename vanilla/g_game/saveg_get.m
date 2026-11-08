function v = saveg_get(d, n)
%SAVEG_GET  The next numbers of the save buffer.
v = d.save_buf(d.save_p + 1 : d.save_p + n);
d.save_p = d.save_p + n;
end
