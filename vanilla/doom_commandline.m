function doom_commandline(text)
%DOOM_COMMANDLINE  Runs doom with the parameters of oyna_orijinal.bat, given as one string.
%   A part in double quotes may have spaces, such as a WAD's path.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

parts = regexp(text, '"[^"]*"|\S+', 'match');
parts = strrep(parts, '"', '');
doom(parts{:});
end
