function I_Error(varargin)
%I_ERROR  Raises a MATLAB error. I_Error(format, ...) or I_Error(d, format, ...).
%   doom.m's cleanup does the shutdowns C does here, when the error reaches it.
args = varargin;
if isa(args{1}, 'DoomState'), args(1) = []; end
error('doom:I_Error', args{:});
end
