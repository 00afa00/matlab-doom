function M_LoadDefaults(d)
%M_LOADDEFAULTS  Set the defaults, then read the config file over them. Chat macros are number
%   k in the table, C's chat_macros[k].

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

t = M_Defaults(d);
d.chat_macros = cell(1, 10);
for i = 1:size(t, 1)
    setDefault(d, t{i, 2}, t{i, 3});
end

% check for a custom default file
i = M_CheckParm(d, '-config');
if i && i < d.myargc - 1
    d.defaultfile = d.myargv{i + 2};
    fprintf('\tdefault file: %s\n', d.defaultfile);
else
    d.defaultfile = d.basedefault;
end

% read the file in, overriding any set defaults
if ~isfile(d.defaultfile)
    return;
end
text = fileread(d.defaultfile);
lines = strsplit(strrep(text, sprintf('\r'), ''), newline);
parm = 0;
names = t(:, 1);
for k = 1:numel(lines)
    tok = regexp(lines{k}, '^\s*(\S{1,79})\s+(.*\S)\s*$', 'tokens', 'once');
    if isempty(tok), continue; end
    strparm = tok{2};
    isstring = false;
    if strparm(1) == '"'
        isstring = true;
        value = strparm(2:end - 1);
    elseif numel(strparm) > 1 && strparm(1) == '0' && strparm(2) == 'x'
        v = sscanf(strparm(3:end), '%x', 1);
        if ~isempty(v), parm = v; end
    else
        v = sscanf(strparm, '%i', 1);
        if ~isempty(v), parm = v; end
    end
    j = find(strcmp(tok{1}, names), 1);
    if isempty(j), continue; end
    if ischar(t{j, 3}) == isstring
        if isstring
            setDefault(d, t{j, 2}, value);
        else
            setDefault(d, t{j, 2}, parm);
        end
    end
end
end

function setDefault(d, where, value)
if isnumeric(where)
    d.chat_macros{where + 1} = value;
else
    d.(where) = value;
end
end
