function lvl = dm_map()
%DM_MAP  Level layout for MATLAB DOOM.
%   Legend:  # brick   % stone   = tech panel   ~ hell marble
%            . floor   P player start   X exit pad
%            E enemy   A ammo clip      M medikit

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

rows = {
'########################'
'#..........#...........#'
'#..E.......#....E......#'
'#..........#...........#'
'#....%%....#....====...#'
'#....%%....#....=..=...#'
'#..........#....=A.=...#'
'#..........#....=..=...#'
'######.#########=..=...#'
'#..............#.......#'
'#..M...........#.....E.#'
'#..............#.......#'
'#....E.........####.####'
'#..............#.......#'
'#######.########...~...#'
'#......................#'
'#..E......~~~~~....A...#'
'#.........~...~........#'
'#.........~.X.~........#'
'#.........~...~....E...#'
'#....M....~~.~~........#'
'#......................#'
'#.P..................E.#'
'########################'
};
ch = char(rows);
[nr, nc] = size(ch);

map = zeros(nr, nc);
map(ch == '#') = 1;
map(ch == '%') = 2;
map(ch == '=') = 3;
map(ch == '~') = 4;

lvl.map  = map;
lvl.exit = (ch == 'X');

[r, c] = find(ch == 'P');
lvl.start    = [c(1) - 0.5, r(1) - 0.5];
lvl.startAng = -pi/2;                 % facing "up" (towards smaller y)

ents = struct('kind', {}, 'x', {}, 'y', {}, 'hp', {}, 'alert', {}, ...
              'tx', {}, 'ty', {}, 'cd', {}, 'flash', {});
kinds = {'E', 1; 'A', 3; 'M', 4};
for k = 1:size(kinds, 1)
    [r, c] = find(ch == kinds{k, 1});
    for i = 1:numel(r)
        ents(end+1) = struct('kind', kinds{k, 2}, 'x', c(i) - 0.5, 'y', r(i) - 0.5, ...
            'hp', 100, 'alert', false, 'tx', 0, 'ty', 0, 'cd', 0.5, 'flash', 0); %#ok<AGROW>
    end
end
lvl.ents = ents;
end
