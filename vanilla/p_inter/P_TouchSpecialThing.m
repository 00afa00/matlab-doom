function P_TouchSpecialThing(d, special, toucher)
%P_TOUCHSPECIALTHING  A player touches an item: give it, and remove the item.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;
delta = wrap32(d.mo_z(special) - d.mo_z(toucher));

if delta > d.mo_height(toucher) || delta < -8 * 65536
    % out of reach
    return;
end

sound = E.sfx_itemup;
p = d.mo_player(toucher);

% Dead thing touching.
% Can happen with a sliding player corpse.
if d.mo_health(toucher) <= 0
    return;
end

% Identify by sprite.
switch d.mo_sprite(special)
    % armor
    case E.SPR_ARM1
        if ~P_GiveArmor(d, p, 1)
            return;
        end
        d.pl_message{p} = 'Picked up the armor.';

    case E.SPR_ARM2
        if ~P_GiveArmor(d, p, 2)
            return;
        end
        d.pl_message{p} = 'Picked up the MegaArmor!';

    % bonus items
    case E.SPR_BON1
        d.pl_health(p) = d.pl_health(p) + 1;    % can go over 100%
        if d.pl_health(p) > 200
            d.pl_health(p) = 200;
        end
        d.mo_health(d.pl_mo(p)) = d.pl_health(p);
        d.pl_message{p} = 'Picked up a health bonus.';

    case E.SPR_BON2
        d.pl_armorpoints(p) = d.pl_armorpoints(p) + 1;    % can go over 100%
        if d.pl_armorpoints(p) > 200
            d.pl_armorpoints(p) = 200;
        end
        if ~d.pl_armortype(p)
            d.pl_armortype(p) = 1;
        end
        d.pl_message{p} = 'Picked up an armor bonus.';

    case E.SPR_SOUL
        d.pl_health(p) = d.pl_health(p) + 100;
        if d.pl_health(p) > 200
            d.pl_health(p) = 200;
        end
        d.mo_health(d.pl_mo(p)) = d.pl_health(p);
        d.pl_message{p} = 'Supercharge!';
        sound = E.sfx_getpow;

    case E.SPR_MEGA
        if ~strcmp(d.gamemode, 'commercial')
            return;
        end
        d.pl_health(p) = 200;
        d.mo_health(d.pl_mo(p)) = d.pl_health(p);
        P_GiveArmor(d, p, 2);
        d.pl_message{p} = 'MegaSphere!';
        sound = E.sfx_getpow;

    % cards
    % leave cards for everyone
    case E.SPR_BKEY
        if ~d.pl_cards(p, E.it_bluecard + 1)
            d.pl_message{p} = 'Picked up a blue keycard.';
        end
        P_GiveCard(d, p, E.it_bluecard);
        if d.netgame
            return;
        end

    case E.SPR_YKEY
        if ~d.pl_cards(p, E.it_yellowcard + 1)
            d.pl_message{p} = 'Picked up a yellow keycard.';
        end
        P_GiveCard(d, p, E.it_yellowcard);
        if d.netgame
            return;
        end

    case E.SPR_RKEY
        if ~d.pl_cards(p, E.it_redcard + 1)
            d.pl_message{p} = 'Picked up a red keycard.';
        end
        P_GiveCard(d, p, E.it_redcard);
        if d.netgame
            return;
        end

    case E.SPR_BSKU
        if ~d.pl_cards(p, E.it_blueskull + 1)
            d.pl_message{p} = 'Picked up a blue skull key.';
        end
        P_GiveCard(d, p, E.it_blueskull);
        if d.netgame
            return;
        end

    case E.SPR_YSKU
        if ~d.pl_cards(p, E.it_yellowskull + 1)
            d.pl_message{p} = 'Picked up a yellow skull key.';
        end
        P_GiveCard(d, p, E.it_yellowskull);
        if d.netgame
            return;
        end

    case E.SPR_RSKU
        if ~d.pl_cards(p, E.it_redskull + 1)
            d.pl_message{p} = 'Picked up a red skull key.';
        end
        P_GiveCard(d, p, E.it_redskull);
        if d.netgame
            return;
        end

    % medikits, heals
    case E.SPR_STIM
        if ~P_GiveBody(d, p, 10)
            return;
        end
        d.pl_message{p} = 'Picked up a stimpack.';

    case E.SPR_MEDI
        if ~P_GiveBody(d, p, 25)
            return;
        end

        if d.pl_health(p) < 25
            d.pl_message{p} = 'Picked up a medikit that you REALLY need!';
        else
            d.pl_message{p} = 'Picked up a medikit.';
        end

    % power ups
    case E.SPR_PINV
        if ~P_GivePower(d, p, E.pw_invulnerability)
            return;
        end
        d.pl_message{p} = 'Invulnerability!';
        sound = E.sfx_getpow;

    case E.SPR_PSTR
        if ~P_GivePower(d, p, E.pw_strength)
            return;
        end
        d.pl_message{p} = 'Berserk!';
        if d.pl_readyweapon(p) ~= E.wp_fist
            d.pl_pendingweapon(p) = E.wp_fist;
        end
        sound = E.sfx_getpow;

    case E.SPR_PINS
        if ~P_GivePower(d, p, E.pw_invisibility)
            return;
        end
        d.pl_message{p} = 'Partial Invisibility';
        sound = E.sfx_getpow;

    case E.SPR_SUIT
        if ~P_GivePower(d, p, E.pw_ironfeet)
            return;
        end
        d.pl_message{p} = 'Radiation Shielding Suit';
        sound = E.sfx_getpow;

    case E.SPR_PMAP
        if ~P_GivePower(d, p, E.pw_allmap)
            return;
        end
        d.pl_message{p} = 'Computer Area Map';
        sound = E.sfx_getpow;

    case E.SPR_PVIS
        if ~P_GivePower(d, p, E.pw_infrared)
            return;
        end
        d.pl_message{p} = 'Light Amplification Visor';
        sound = E.sfx_getpow;

    % ammo
    case E.SPR_CLIP
        if bitand(d.mo_flags(special), E.MF_DROPPED)
            if ~P_GiveAmmo(d, p, E.am_clip, 0)
                return;
            end
        else
            if ~P_GiveAmmo(d, p, E.am_clip, 1)
                return;
            end
        end
        d.pl_message{p} = 'Picked up a clip.';

    case E.SPR_AMMO
        if ~P_GiveAmmo(d, p, E.am_clip, 5)
            return;
        end
        d.pl_message{p} = 'Picked up a box of bullets.';

    case E.SPR_ROCK
        if ~P_GiveAmmo(d, p, E.am_misl, 1)
            return;
        end
        d.pl_message{p} = 'Picked up a rocket.';

    case E.SPR_BROK
        if ~P_GiveAmmo(d, p, E.am_misl, 5)
            return;
        end
        d.pl_message{p} = 'Picked up a box of rockets.';

    case E.SPR_CELL
        if ~P_GiveAmmo(d, p, E.am_cell, 1)
            return;
        end
        d.pl_message{p} = 'Picked up an energy cell.';

    case E.SPR_CELP
        if ~P_GiveAmmo(d, p, E.am_cell, 5)
            return;
        end
        d.pl_message{p} = 'Picked up an energy cell pack.';

    case E.SPR_SHEL
        if ~P_GiveAmmo(d, p, E.am_shell, 1)
            return;
        end
        d.pl_message{p} = 'Picked up 4 shotgun shells.';

    case E.SPR_SBOX
        if ~P_GiveAmmo(d, p, E.am_shell, 5)
            return;
        end
        d.pl_message{p} = 'Picked up a box of shotgun shells.';

    case E.SPR_BPAK
        if ~d.pl_backpack(p)
            for i = 0:E.NUMAMMO - 1
                d.pl_maxammo(p, i + 1) = d.pl_maxammo(p, i + 1) * 2;
            end
            d.pl_backpack(p) = 1;
        end
        for i = 0:E.NUMAMMO - 1
            P_GiveAmmo(d, p, i, 1);
        end
        d.pl_message{p} = 'Picked up a backpack full of ammo!';

    % weapons
    case E.SPR_BFUG
        if ~P_GiveWeapon(d, p, E.wp_bfg, false)
            return;
        end
        d.pl_message{p} = 'You got the BFG9000!  Oh, yes.';
        sound = E.sfx_wpnup;

    case E.SPR_MGUN
        if ~P_GiveWeapon(d, p, E.wp_chaingun, bitand(d.mo_flags(special), E.MF_DROPPED))
            return;
        end
        d.pl_message{p} = 'You got the chaingun!';
        sound = E.sfx_wpnup;

    case E.SPR_CSAW
        if ~P_GiveWeapon(d, p, E.wp_chainsaw, false)
            return;
        end
        d.pl_message{p} = 'A chainsaw!  Find some meat!';
        sound = E.sfx_wpnup;

    case E.SPR_LAUN
        if ~P_GiveWeapon(d, p, E.wp_missile, false)
            return;
        end
        d.pl_message{p} = 'You got the rocket launcher!';
        sound = E.sfx_wpnup;

    case E.SPR_PLAS
        if ~P_GiveWeapon(d, p, E.wp_plasma, false)
            return;
        end
        d.pl_message{p} = 'You got the plasma gun!';
        sound = E.sfx_wpnup;

    case E.SPR_SHOT
        if ~P_GiveWeapon(d, p, E.wp_shotgun, bitand(d.mo_flags(special), E.MF_DROPPED))
            return;
        end
        d.pl_message{p} = 'You got the shotgun!';
        sound = E.sfx_wpnup;

    case E.SPR_SGN2
        if ~P_GiveWeapon(d, p, E.wp_supershotgun, bitand(d.mo_flags(special), E.MF_DROPPED))
            return;
        end
        d.pl_message{p} = 'You got the super shotgun!';
        sound = E.sfx_wpnup;

    otherwise
        error('doom:P_SpecialThing', 'P_SpecialThing: Unknown gettable thing');
end

if bitand(d.mo_flags(special), E.MF_COUNTITEM)
    d.pl_itemcount(p) = d.pl_itemcount(p) + 1;
end
P_RemoveMobj(d, special);
d.pl_bonuscount(p) = d.pl_bonuscount(p) + 6;    % BONUSADD
if p == d.consoleplayer
    S_StartSound(d, 0, sound);
end
end
