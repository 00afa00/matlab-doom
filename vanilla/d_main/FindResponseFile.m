function FindResponseFile(d)
%FINDRESPONSEFILE  An argument @name reads more arguments from that file.
for i = 2:d.myargc
    arg = d.myargv{i};
    if ~isempty(arg) && arg(1) == '@'
        if ~isfile(arg(2:end))
            error('doom:FindResponseFile', 'No such response file!');
        end
        fprintf('Found response file %s!\n', arg(2:end));
        text = fileread(arg(2:end));
        more = regexp(text, '[!-z]+', 'match');
        d.myargv = [d.myargv(1), more, d.myargv(i + 1:end)];
        d.myargc = numel(d.myargv);
        fprintf('%d command-line args:\n', d.myargc);
        fprintf('%s\n', d.myargv{2:end});
        return;
    end
end
end
