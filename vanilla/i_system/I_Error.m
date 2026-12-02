function I_Error(varargin)
%I_ERROR  Raises a MATLAB error. I_Error(format, ...) or I_Error(d, format, ...).
%   doom.m's cleanup does the shutdowns C does here, when the error reaches it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

args = varargin;
if isa(args{1}, 'DoomState'), args(1) = []; end
error('doom:I_Error', args{:});
end
