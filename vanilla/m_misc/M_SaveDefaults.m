function M_SaveDefaults(d)
%M_SAVEDEFAULTS  Write the config file.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

folder = fileparts(d.defaultfile);
if ~isempty(folder) && ~isfolder(folder)
    mkdir(folder);
end
f = fopen(d.defaultfile, 'w');
if f < 0
    return;                                 % can't write the file, but don't complain
end
t = M_Defaults(d);
for i = 1:size(t, 1)
    if isnumeric(t{i, 2})
        v = d.chat_macros{t{i, 2} + 1};
    else
        v = d.(t{i, 2});
    end
    if ischar(t{i, 3})
        fprintf(f, '%s\t\t"%s"\n', t{i, 1}, v);
    else
        fprintf(f, '%s\t\t%d\n', t{i, 1}, v);
    end
end
fclose(f);
end
