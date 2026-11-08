function M_ChangeSensitivity(d, choice)
%M_CHANGESENSITIVITY  Mouse sensitivity.
switch choice
    case 0
        if d.mouseSensitivity
            d.mouseSensitivity = d.mouseSensitivity - 1;
        end
    case 1
        if d.mouseSensitivity < 9
            d.mouseSensitivity = d.mouseSensitivity + 1;
        end
end
end
