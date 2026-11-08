function bytes = M_ReadFile(d, name) %#ok<INUSD>
%M_READFILE  The bytes of a file, as a uint8 column.
fid = fopen(name, 'rb');
if fid < 0
    error('doom:M_ReadFile', 'Couldn''t read file %s', name);
end
bytes = fread(fid, inf, '*uint8');
fclose(fid);
end
