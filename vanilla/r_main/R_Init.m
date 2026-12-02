function R_Init(d)
%R_INIT  The renderer's tables, once at startup. The view size takes effect at the next
%   R_ExecuteSetViewSize, as D_Display does when d.setsizeneeded is true.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if isempty(d.gammatable), V_Init(d); end
R_InitData(d);
% What finetangent[] reads past its end in the C program: gammatable comes next in memory.
g = d.gammatable';
ext = double(typecast(g(:), 'int32'));
d.finetangent_ext = [d.finetangent(:); ext; zeros(4096 - numel(ext), 1)];
% viewwidth, viewheight and detailLevel are set by the defaults.
R_SetViewSize(d, d.screenblocks, d.detailLevel);
R_InitLightTables(d);
R_InitSkyMap(d);
R_InitTranslationTables(d);
R_InitSprites(d, d.sprnames);
d.framecount = 0;
% The queues of pixels waiting to be drawn, and the fixed-size arrays of C.
d.col_n = 0;
d.span_n = 0;
blank = zeros(8192, 1);
d.col_x = blank; d.col_x2 = blank; d.col_yl = blank; d.col_yh = blank; d.col_frac = blank;
d.col_iscale = blank; d.col_src = blank; d.col_cmap = blank;
d.span_y = blank; d.span_x = blank; d.span_count = blank; d.span_xfrac = blank; d.span_yfrac = blank;
d.span_xstep = blank; d.span_ystep = blank; d.span_cmap = blank; d.span_src = blank;
d.openings = zeros(640 + 320 * 256, 1);
d.openings(1:320) = -1;                     % negonearray, pointer 0
d.floorclip = zeros(320, 1);
d.ceilingclip = zeros(320, 1);
d.pl_top = 255 * ones(322, 256);
d.pl_bottom = zeros(322, 256);
d.fuzzpos = 0;
d.fuzzoffset = 320 * [1 -1 1 -1 1 1 -1 ...
    1 1 -1 1 1 1 -1 ...
    1 1 1 -1 -1 -1 -1 ...
    1 -1 -1 1 1 1 1 -1 ...
    1 -1 1 1 -1 -1 1 ...
    1 -1 -1 -1 -1 1 1 ...
    1 1 -1 1 1 -1 1];
end

function R_InitLightTables(d)
% Only inits the zlight table, because the scalelight table changes with view size.
zl = zeros(16, 128);
for i = 0:15
    startmap = fix(((16 - 1 - i) * 2) * 32 / 16);
    for j = 0:127
        scale = FixedDiv(160 * 65536, (j + 1) * 1048576);
        scale = floor(scale / 4096);
        level = startmap - fix(scale / 2);
        if level < 0
            level = 0;
        end
        if level >= 32
            level = 32 - 1;
        end
        zl(i + 1, j + 1) = level * 256;
    end
end
d.zlight = zl;
end
