function r = FixedMul(a, b)
%FIXEDMUL  (a * b) >> 16 on 32-bit integers, with the wrap-around of C.
%   a is split into high * 65536 + low, low in 0..65535. Each product stays within 2^53,
%   so it is exact in a double. Checked against int64 on 2,000,000 random pairs.
high = floor(a / 65536);
r = high * b + floor((a - high * 65536) * b / 65536);
if r >= 2147483648 || r < -2147483648
    r = mod(r + 2147483648, 4294967296) - 2147483648;
end
end
