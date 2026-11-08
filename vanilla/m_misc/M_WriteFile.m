function ok = M_WriteFile(d, name, bytes) %#ok<INUSD>
%M_WRITEFILE  Write bytes to a file, making its folder if needed. False if that fails.
folder = fileparts(name);
if ~isempty(folder) && ~isfolder(folder)
    mkdir(folder);
end
fid = fopen(name, 'wb');
if fid < 0
    ok = false;
    return;
end
count = fwrite(fid, bytes, 'uint8');
fclose(fid);
ok = count >= numel(bytes);
end
