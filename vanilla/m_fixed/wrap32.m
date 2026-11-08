function v = wrap32(v)
%WRAP32  What a C int holds after overflow.
if v >= 2147483648 || v < -2147483648
    v = mod(v + 2147483648, 4294967296) - 2147483648;
end
end
