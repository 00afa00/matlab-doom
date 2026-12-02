function W_Init(d, files)
%W_INIT  Read WAD files and lumps, C's W_InitMultipleFiles. FILES is a path or a cell of paths.
%   Lump numbers here start at 1. A file that is not a .wad is one lump, named after the file.
%   A file that cannot be opened is skipped when there are several, as in C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

single = ischar(files);
if single, files = {files}; end
bytes = cell(numel(files), 1);
offset = 0;
d.lump_pos = [];
d.lump_size = [];
d.lump_names = {};
d.lump_index = containers.Map('KeyType', 'char', 'ValueType', 'double');
for f = 1:numel(files)
    path = files{f};
    if ~isempty(path) && path(1) == '~', path = path(2:end); end
    fid = fopen(path, 'rb');
    if fid < 0
        assert(~single, 'W_Init:open', 'Cannot open WAD: %s', path);
        fprintf(' couldn''t open %s\n', path);
        continue;
    end
    b = fread(fid, inf, '*uint8');
    fclose(fid);
    if ~single, fprintf(' adding %s\n', path); end
    [~, base, ext] = fileparts(path);
    if ~strcmpi(ext, '.wad')
        % a single lump file
        name = upper(base(1:min(8, numel(base))));
        pos = 0;
        sizes = numel(b);
        names = {name};
    else
        assert(numel(b) >= 12 && any(strcmp(char(b(1:4)'), {'IWAD', 'PWAD'})), 'W_Init:magic', 'Not a WAD: %s', path);
        n = double(typecast(b(5:8), 'int32'));
        off = double(typecast(b(9:12), 'int32'));
        D = reshape(b(off + 1 : off + 16 * n), 16, n);
        pos = double(typecast(reshape(D(1:4, :), [], 1), 'int32'));
        sizes = double(typecast(reshape(D(5:8, :), [], 1), 'int32'));
        names = cell(n, 1);
        for i = 1:n
            raw = D(9:16, i)';
            z = find(raw == 0, 1);
            if ~isempty(z), raw = raw(1:z - 1); end
            names{i} = upper(char(raw));
        end
    end
    first = numel(d.lump_names);
    d.lump_pos = [d.lump_pos; pos(:) + offset];
    d.lump_size = [d.lump_size; sizes(:)];
    d.lump_names = [d.lump_names; names(:)];
    for i = 1:numel(names)
        d.lump_index(names{i}) = first + i; % a later lump overrides an earlier one
    end
    bytes{f} = b;
    offset = offset + numel(b);
end
assert(~isempty(d.lump_names), 'W_Init:files', 'W_InitFiles: no files found');
if single
    d.wad_bytes = bytes{1};
else
    d.wad_bytes = vertcat(bytes{:});
end
d.gamemode = 'registered';
if ~isKey(d.lump_index, 'E2M1') && isKey(d.lump_index, 'E1M1'), d.gamemode = 'shareware'; end
if isKey(d.lump_index, 'E4M1'), d.gamemode = 'retail'; end
if isKey(d.lump_index, 'MAP01'), d.gamemode = 'commercial'; end
end
