function saveg_put(d, v)
%SAVEG_PUT  Append numbers to the save buffer.
n = numel(v);
if d.save_p + n > numel(d.save_buf)
    d.save_buf = [d.save_buf zeros(1, max(n, numel(d.save_buf)))];
end
d.save_buf(d.save_p + 1 : d.save_p + n) = v;
d.save_p = d.save_p + n;
end
