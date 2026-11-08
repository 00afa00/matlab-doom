function M_SizeDisplay(d, choice)
%M_SIZEDISPLAY  Make the view smaller or larger.
switch choice
    case 0
        if d.screenSize > 0
            d.screenblocks = d.screenblocks - 1;
            d.screenSize = d.screenSize - 1;
        end
    case 1
        if d.screenSize < 8
            d.screenblocks = d.screenblocks + 1;
            d.screenSize = d.screenSize + 1;
        end
end
R_SetViewSize(d, d.screenblocks, d.detailLevel);
end
