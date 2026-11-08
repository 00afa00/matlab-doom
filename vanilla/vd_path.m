function vd_path()
%VD_PATH  Put every module folder of the port on the MATLAB path.
here = fileparts(mfilename('fullpath'));
addpath(genpath(here));
rmpath(genpath(fullfile(here, 'tools', 'reftrace')));
end
