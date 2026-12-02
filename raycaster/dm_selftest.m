function dm_selftest(outDir)
%DM_SELFTEST  Headless smoke test: renders two frames to PNG and times the renderer.
%   dm_selftest            writes doom_frame_start.png / doom_frame_imp.png here
%   dm_selftest(outDir)    writes them into outDir

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 1, outDir = pwd; end
W = 320; H = 200; FOV = deg2rad(66);
T = dm_textures(); S = dm_sprites(); lvl = dm_map();
base = struct('flash', 0, 'recoil', 0, 'bob', 0, 'dmg', 0, 'alive', true, 'ents', {lvl.ents});

% 1) start position
g = base; g.px = lvl.start(1); g.py = lvl.start(2); g.ang = lvl.startAng;
t = tic;
for i = 1:20, F = dm_render(g, lvl, T, S, W, H, FOV); end
el = toc(t) / 20;
fprintf('render: %.1f ms/frame  (~%.0f fps)\n', el * 1000, 1 / el);
assert(isequal(size(F), [H W 3]) && all(F(:) >= 0 & F(:) <= 1), 'frame out of range');
imwrite(F, fullfile(outDir, 'doom_frame_start.png'));

% 2) looking at an imp two cells away (imp at row 3, col 4 -> x=3.5, y=2.5)
g = base; g.px = 3.5; g.py = 5.2; g.ang = -pi/2; g.flash = 1; g.recoil = 4; g.dmg = 0.3;
g.ents(1).flash = 0.5;
F = dm_render(g, lvl, T, S, W, H, FOV);
imwrite(F, fullfile(outDir, 'doom_frame_imp.png'));

% 3) ray / LOS sanity
d = dm_castray(lvl.map, 3.5, 5.2, 0, -1);
assert(abs(d - 4.2) < 1e-9, 'castray distance wrong: %g', d);
assert(dm_los(lvl.map, 3.5, 5.2, 3.5, 2.5), 'LOS should be clear');
assert(~dm_los(lvl.map, 2.5, 22.5, 12.5, 2.5), 'LOS should be blocked');
disp('selftest OK');
end
