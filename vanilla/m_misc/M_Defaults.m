function t = M_Defaults(d)
%M_DEFAULTS  C's defaults[]: name, property of d and base value, in file order.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
t = {'mouse_sensitivity', 'mouseSensitivity', 5
    'sfx_volume', 'snd_SfxVolume', 8
    'music_volume', 'snd_MusicVolume', 8
    'show_messages', 'showMessages', 1
    'key_right', 'key_right', E.KEY_RIGHTARROW
    'key_left', 'key_left', E.KEY_LEFTARROW
    'key_up', 'key_up', E.KEY_UPARROW
    'key_down', 'key_down', E.KEY_DOWNARROW
    'key_strafeleft', 'key_strafeleft', double(',')
    'key_straferight', 'key_straferight', double('.')
    'key_fire', 'key_fire', E.KEY_RCTRL
    'key_use', 'key_use', double(' ')
    'key_strafe', 'key_strafe', E.KEY_RALT
    'key_speed', 'key_speed', E.KEY_RSHIFT
    'sndserver', 'sndserver_filename', 'sndserver'
    'mb_used', 'mb_used', 2
    'use_mouse', 'usemouse', 1
    'mouseb_fire', 'mousebfire', 0
    'mouseb_strafe', 'mousebstrafe', 1
    'mouseb_forward', 'mousebforward', 2
    'use_joystick', 'usejoystick', 0
    'joyb_fire', 'joybfire', 0
    'joyb_strafe', 'joybstrafe', 1
    'joyb_use', 'joybuse', 3
    'joyb_speed', 'joybspeed', 2
    'screenblocks', 'screenblocks', 9
    'detaillevel', 'detailLevel', 0
    'snd_channels', 'numChannels', 3
    'usegamma', 'usegamma', 0};
macros = {'No', 'I''m ready to kick butt!', 'I''m OK.', 'I''m not looking too good!', 'Help!', 'You suck!', ...
    'Next time, scumbag...', 'Come here!', 'I''ll take care of it.', 'Yes'};
for k = 0:9
    t(end + 1, :) = {sprintf('chatmacro%d', k), k, macros{k + 1}}; %#ok<AGROW>
end
end
