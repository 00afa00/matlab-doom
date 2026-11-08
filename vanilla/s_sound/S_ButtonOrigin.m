function origin = S_ButtonOrigin(i)
%S_BUTTONORIGIN  The origin for C's (mobj_t *)&buttonlist[i].soundorg, with i from 1 to 16.
%   This is not a sector's origin, it is the address of the pointer inside the button.
%   S_OriginXY reads the x and y that C finds at that address.
origin = -1000000 - i;
end
