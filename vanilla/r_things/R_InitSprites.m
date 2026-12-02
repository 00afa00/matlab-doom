function R_InitSprites(d, namelist)
%R_INITSPRITES  Builds the sprite rotation tables from the lump names (R_InitSpriteDefs).
%   Sprite lump names are 4 characters for the actor, a letter for the frame, and a number
%   for the rotation. A flippable sprite has another letter and number. Errors are C's.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

numsprites = numel(namelist);
d.numsprites = numsprites;
d.spr_numframes = zeros(numsprites, 1);
d.spr_rotate = zeros(numsprites, 29);
d.spr_lump = zeros(numsprites, 29, 8);
d.spr_flip = zeros(numsprites, 29, 8);
if numsprites == 0
    return;
end
first = d.firstspritelump;
last = d.lastspritelump;
names = char(d.lump_names(first:last));         % one row per lump, padded with spaces
names(end, 8) = ' ';
for i = 1:numsprites
    spritename = namelist{i};
    % scan the lumps, filling in the frames for whatever is found
    rotate = -ones(29, 1);
    lump = -ones(29, 8);
    flip = -ones(29, 8);
    maxframe = -1;
    hits = find(names(:, 1) == spritename(1) & names(:, 2) == spritename(2) ...
        & names(:, 3) == spritename(3) & names(:, 4) == spritename(4));
    for h = hits'
        l = first + h - 1;
        name = names(h, :);
        frame = double(name(5)) - 65;
        rotation = double(name(6)) - 48;
        if d.modifiedgame
            patched = W_GetNumForName(d, strtrim(name));
        else
            patched = l;
        end
        [rotate, lump, flip, maxframe] = R_InstallSpriteLump(patched - first, l, frame, rotation, ...
            false, spritename, rotate, lump, flip, maxframe);
        if name(7) ~= ' '
            frame = double(name(7)) - 65;
            rotation = double(name(8)) - 48;
            [rotate, lump, flip, maxframe] = R_InstallSpriteLump(l - first, l, frame, rotation, ...
                true, spritename, rotate, lump, flip, maxframe);
        end
    end

    % check the frames that were found for completeness
    if maxframe == -1
        d.spr_numframes(i) = 0;
        continue;
    end
    maxframe = maxframe + 1;
    for frame = 0 : maxframe - 1
        switch rotate(frame + 1)
            case -1
                % no rotations were found for that frame at all
                error('doom:R_InitSprites', 'R_InitSprites: No patches found for %s frame %c', ...
                    spritename, frame + 65);
            case 0
                % only the first rotation is needed
            case 1
                % must have all 8 frames
                if any(lump(frame + 1, :) == -1)
                    error('doom:R_InitSprites', 'R_InitSprites: Sprite %s frame %c is missing rotations', ...
                        spritename, frame + 65);
                end
        end
    end
    d.spr_numframes(i) = maxframe;
    d.spr_rotate(i, :) = rotate';
    d.spr_lump(i, :, :) = lump;
    d.spr_flip(i, :, :) = flip;
end
end

function [rotate, lump, flip, maxframe] = R_InstallSpriteLump(entry, l, frame, rotation, flipped, ...
    spritename, rotate, lump, flip, maxframe)
if frame < 0 || frame >= 29 || rotation < 0 || rotation > 8
    error('doom:R_InstallSpriteLump', 'R_InstallSpriteLump: Bad frame characters in lump %d', l - 1);
end
if frame > maxframe
    maxframe = frame;
end
if rotation == 0
    % the lump should be used for all rotations
    if rotate(frame + 1) == 0
        error('doom:R_InitSprites', 'R_InitSprites: Sprite %s frame %c has multip rot=0 lump', ...
            spritename, frame + 65);
    end
    if rotate(frame + 1) == 1
        error('doom:R_InitSprites', 'R_InitSprites: Sprite %s frame %c has rotations and a rot=0 lump', ...
            spritename, frame + 65);
    end
    rotate(frame + 1) = 0;
    lump(frame + 1, :) = entry;
    flip(frame + 1, :) = double(flipped);
    return;
end
% the lump is only used for one rotation
if rotate(frame + 1) == 0
    error('doom:R_InitSprites', 'R_InitSprites: Sprite %s frame %c has rotations and a rot=0 lump', ...
        spritename, frame + 65);
end
rotate(frame + 1) = 1;
% make 0 based
rotation = rotation - 1;
if lump(frame + 1, rotation + 1) ~= -1
    error('doom:R_InitSprites', 'R_InitSprites: Sprite %s : %c : %c has two lumps mapped to it', ...
        spritename, frame + 65, rotation + 49);
end
lump(frame + 1, rotation + 1) = entry;
flip(frame + 1, rotation + 1) = double(flipped);
end
