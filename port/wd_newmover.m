function m = wd_newmover(sec, part, steps, speed, loop, crush, reopen)
%WD_NEWMOVER  A moving floor or ceiling. With no arguments, an empty list of them.
%   sec      the sector being moved
%   part     'floor' or 'ceil'
%   plan     the full route: one row per step, [target height, pause on arrival]
%   steps    what is left of the plan; the first row is the current target
%   speed    units per second
%   timer    seconds left in the current pause; inf means stopped until restarted
%   loop     start the plan again when it ends (crushers, looping platforms)
%   crush    keep moving into the player and hurt them
%   reopen   go back to the start of the plan if someone is in the way
%   onArrive [floor picture, sector special] to apply on finishing, or []

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin == 0
    m = struct('sec', {}, 'part', {}, 'plan', {}, 'steps', {}, 'speed', {}, ...
        'timer', {}, 'loop', {}, 'crush', {}, 'reopen', {}, 'onArrive', {});
    return;
end
if nargin < 5, loop = false; crush = false; reopen = false; end
m = struct('sec', sec, 'part', part, 'plan', steps, 'steps', steps, 'speed', speed, ...
    'timer', 0, 'loop', loop, 'crush', crush, 'reopen', reopen, 'onArrive', []);
end
