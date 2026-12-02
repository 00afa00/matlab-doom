function vd_path()
%VD_PATH  Put every module folder of the port on the MATLAB path.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(genpath(here));
rmpath(genpath(fullfile(here, 'tools', 'reftrace')));
end
