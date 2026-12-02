function build_strings(srcDir, outFile)
%BUILD_STRINGS  Turn d_englsh.h and dstrings.c into the file dstrings/dstrings.m.
%   build_strings('...\linuxdoom-1.10', 'dstrings\dstrings.m'). The strings are never typed by
%   hand, so a mistake in copying them cannot happen. Only needed if the file is lost.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

text = fileread(fullfile(srcDir, 'd_englsh.h'));
text = strrep(text, char(13), '');
S = struct();
names = {};
% A definition runs on while a line ends in a backslash.
lines = strsplit(text, newline);
k = 1;
while k <= numel(lines)
    line = lines{k};
    tok = regexp(line, '^#define\s+(\w+)\s*(.*)$', 'tokens', 'once');
    k = k + 1;
    if isempty(tok), continue; end
    body = tok{2};
    while ~isempty(body) && body(end) == '\'
        body = [body(1:end - 1) lines{k}]; %#ok<AGROW>
        k = k + 1;
    end
    if strcmp(tok{1}, '__D_ENGLSH__'), continue; end
    S.(tok{1}) = cValue(body, S);
    names{end + 1} = tok{1}; %#ok<AGROW>
end

% The list of quit messages. Missing commas in the C source join some of them, as in C.
text = strrep(fileread(fullfile(srcDir, 'dstrings.c')), char(13), '');
a = regexp(text, 'endmsg\[[^\]]*\]\s*=\s*\{', 'end', 'once');
b = a + find(text(a + 1:end) == '}', 1);
body = regexprep(text(a + 1:b - 1), '//[^\n]*', '');
parts = splitAtCommas(body);
endmsg = cell(1, 23);       % NUM_QUITMESSAGES + 1. What C leaves out is NULL, here empty.
for j = 1:numel(parts)
    endmsg{j} = cValue(parts{j}, S);
end

fid = fopen(outFile, 'w');
assert(fid > 0, 'build_strings:open', 'Cannot write %s', outFile);
fprintf(fid, 'function S = dstrings()\n');
fprintf(fid, '%%DSTRINGS  The printed strings of d_englsh.h and dstrings.c: S.STSTR_DQDON, S.endmsg{k}.\n');
fprintf(fid, '%%   Written by tools/build_strings.m from the C source. Do not edit.\n');
fprintf(fid, '\n%% %s\n%% %s\n%% %s\n\n', ...
    'Based on Doom''s C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.', ...
    'Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.', ...
    'Free software under the GNU General Public License version 2, with no warranty. See COPYING.');
fprintf(fid, 'persistent T\n');
fprintf(fid, 'if ~isempty(T), S = T; return; end\n');
for j = 1:numel(names)
    fprintf(fid, 'S.%s = %s;\n', names{j}, literal(S.(names{j})));
end
fprintf(fid, 'S.endmsg = cell(1, %d);\n', numel(endmsg));
for j = 1:numel(endmsg)
    if ~isempty(endmsg{j})
        fprintf(fid, 'S.endmsg{%d} = %s;\n', j, literal(endmsg{j}));
    end
end
fprintf(fid, 'T = S;\n');
fprintf(fid, 'end\n');
fclose(fid);
fprintf('build_strings: %d strings, %d quit messages\n', numel(names), sum(~cellfun(@isempty, endmsg)));
end

function parts = splitAtCommas(body)
% The commas outside string literals.
parts = {};
inString = false;
start = 1;
k = 1;
while k <= numel(body)
    c = body(k);
    if inString && c == '\'
        k = k + 1;
    elseif c == '"'
        inString = ~inString;
    elseif c == ',' && ~inString
        parts{end + 1} = body(start:k - 1); %#ok<AGROW>
        start = k + 1;
    end
    k = k + 1;
end
if ~isempty(strtrim(body(start:end))), parts{end + 1} = body(start:end); end
end

function v = cValue(body, S)
% Adjacent string literals and names of earlier strings, joined; or a character literal.
v = '';
k = 1;
n = numel(body);
while k <= n
    c = body(k);
    if isspace(c)
        k = k + 1;
    elseif c == '"'
        k = k + 1;
        while body(k) ~= '"'
            if body(k) == '\'
                k = k + 1;
                switch body(k)
                    case 'n', v(end + 1) = newline; %#ok<AGROW>
                    case 't', v(end + 1) = char(9); %#ok<AGROW>
                    otherwise, v(end + 1) = body(k); %#ok<AGROW>
                end
            else
                v(end + 1) = body(k); %#ok<AGROW>
            end
            k = k + 1;
        end
        k = k + 1;
    elseif c == ''''
        v = body(k + 1);
        return;
    else
        tok = regexp(body(k:end), '^\w+', 'match', 'once');
        assert(~isempty(tok) && isfield(S, tok), 'build_strings:name', 'Cannot read "%s".', body(k:end));
        v = [v S.(tok)]; %#ok<AGROW>
        k = k + numel(tok);
    end
end
v = char(v);
end

function s = literal(v)
% A MATLAB expression for a string, with newlines as character 10.
if isempty(v), s = ''''''; return; end
pieces = strsplit(v, newline, 'CollapseDelimiters', false);
s = '[';
for k = 1:numel(pieces)
    if k > 1, s = [s ' 10']; end %#ok<AGROW>
    if ~isempty(pieces{k})
        if numel(s) > 1, s = [s ' ']; end %#ok<AGROW>
        s = [s '''' strrep(pieces{k}, '''', '''''') '''']; %#ok<AGROW>
    end
end
s = [s ']'];
if numel(pieces) == 1, s = s(2:end - 1); end
end
