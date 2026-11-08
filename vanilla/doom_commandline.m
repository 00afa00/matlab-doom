function doom_commandline(text)
%DOOM_COMMANDLINE  Runs doom with the parameters of oyna_orijinal.bat, given as one string.
%   A part in double quotes may have spaces, such as a WAD's path.
parts = regexp(text, '"[^"]*"|\S+', 'match');
parts = strrep(parts, '"', '');
doom(parts{:});
end
