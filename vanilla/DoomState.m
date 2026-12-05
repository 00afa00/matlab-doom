classdef DoomState < handle
    %DOOMSTATE  Everything that is global in Doom's C source, in one object.
    %   Every translated function takes this object as its first argument, named d.
    %   See CONVENTIONS.md. A handle object is by far the fastest way to share state
    %   between MATLAB files: measured at 0.045 us for a read and two writes, against
    %   2.3 us with global arrays.

    % Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
    % Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
    % Free software under the GNU General Public License version 2, with no warranty. See COPYING.

    properties
        %% ---- Tables, from data/doomdata.mat (see tools/build_data.m) ----
        E                   % enums: d.E.S_PLAY, d.E.MT_PUFF, d.E.sfx_pistol, d.E.MF_SOLID
        sprnames
        finesine            % finesine(i + 1) is finesine[i]
        finecosine          % finecosine(i + 1) is finecosine[i]
        finetangent
        tantoangle
        rndtable
        % states[]: index with the state number + 1
        st_sprite; st_frame; st_tics; st_action; st_nextstate; st_misc1; st_misc2
        actions             % actions{st_action(s + 1)}, empty slot 0 is st_action == 0
        actionNames
        % mobjinfo[]: index with the type number + 1
        mi_doomednum; mi_spawnstate; mi_spawnhealth; mi_seestate; mi_seesound
        mi_reactiontime; mi_attacksound; mi_painstate; mi_painchance; mi_painsound
        mi_meleestate; mi_missilestate; mi_deathstate; mi_xdeathstate; mi_deathsound
        mi_speed; mi_radius; mi_height; mi_mass; mi_damage; mi_activesound; mi_flags
        mi_raisestate
        % weaponinfo[]: index with the weapon number + 1
        wi_ammo; wi_upstate; wi_downstate; wi_readystate; wi_atkstate; wi_flashstate
        sfxnames

        %% ---- WAD ----
        wad_bytes; lump_pos; lump_size; lump_names; lump_index
        firstflat; lastflat; numflats
        numtextures; texture_names; texture_index; textureheight; texture_width
        texturetranslation; flattranslation
        skyflatnum; skytexture
        gamemode            % 'shareware', 'registered', 'retail' or 'commercial'

        %% ---- Level geometry ----
        numvertexes; vx; vy
        numsectors
        sec_floorheight; sec_ceilingheight; sec_floorpic; sec_ceilingpic; sec_lightlevel
        sec_special; sec_tag; sec_soundtraversed; sec_soundtarget; sec_blockbox
        sec_soundorg_x; sec_soundorg_y; sec_validcount; sec_thinglist; sec_specialdata
        sec_linecount; sec_linestart; sec_linelist
        numsides
        sd_textureoffset; sd_rowoffset; sd_toptexture; sd_bottomtexture; sd_midtexture; sd_sector
        numlines
        ln_v1; ln_v2; ln_dx; ln_dy; ln_flags; ln_special; ln_tag; ln_sidenum; ln_bbox
        ln_slopetype; ln_frontsector; ln_backsector; ln_validcount
        numsegs
        seg_v1; seg_v2; seg_offset; seg_angle; seg_sidedef; seg_linedef
        seg_frontsector; seg_backsector
        numsubsectors
        ss_sector; ss_numlines; ss_firstline
        numnodes
        nd_x; nd_y; nd_dx; nd_dy; nd_bbox; nd_children
        blockmaplump; bmaporgx; bmaporgy; bmapwidth; bmapheight; blocklinks
        rejectmatrix

        %% ---- Thinkers. A mobj and its thinker share one id. Id 1 is thinkercap. ----
        th_count = 1
        th_capacity = 0
        th_prev; th_next
        th_func             % 0 null, -1 removed, otherwise d.E.TH_*
        th_data             % th_data{id}: the fields of a door, floor, ceiling, plat or light

        %% ---- Mobjs, index with the id ----
        mo_x; mo_y; mo_z; mo_snext; mo_sprev; mo_angle; mo_sprite; mo_frame
        mo_bnext; mo_bprev; mo_subsector; mo_floorz; mo_ceilingz; mo_radius; mo_height
        mo_momx; mo_momy; mo_momz; mo_validcount; mo_type; mo_tics; mo_state; mo_flags
        mo_health; mo_movedir; mo_movecount; mo_target; mo_reactiontime; mo_threshold
        mo_player; mo_lastlook; mo_tracer
        mo_spawn_x; mo_spawn_y; mo_spawn_angle; mo_spawn_type; mo_spawn_options

        %% ---- Players, index with the player number 1 to 4 ----
        pl_mo = zeros(4, 1); pl_playerstate = zeros(4, 1); pl_viewz = zeros(4, 1)
        pl_viewheight = zeros(4, 1); pl_deltaviewheight = zeros(4, 1); pl_bob = zeros(4, 1)
        pl_health = zeros(4, 1); pl_armorpoints = zeros(4, 1); pl_armortype = zeros(4, 1)
        pl_powers = zeros(4, 6); pl_cards = zeros(4, 6); pl_backpack = zeros(4, 1)
        pl_frags = zeros(4, 4); pl_readyweapon = zeros(4, 1); pl_pendingweapon = zeros(4, 1)
        pl_weaponowned = zeros(4, 9); pl_ammo = zeros(4, 4); pl_maxammo = zeros(4, 4)
        pl_attackdown = zeros(4, 1); pl_usedown = zeros(4, 1); pl_cheats = zeros(4, 1)
        pl_refire = zeros(4, 1); pl_killcount = zeros(4, 1); pl_itemcount = zeros(4, 1)
        pl_secretcount = zeros(4, 1); pl_message = cell(4, 1); pl_damagecount = zeros(4, 1)
        pl_bonuscount = zeros(4, 1); pl_attacker = zeros(4, 1); pl_extralight = zeros(4, 1)
        pl_fixedcolormap = zeros(4, 1); pl_colormap = zeros(4, 1); pl_didsecret = zeros(4, 1)
        % psprites: row is the player, column 1 weapon and 2 flash. state 0 is NULL.
        psp_state = zeros(4, 2); psp_tics = zeros(4, 2); psp_sx = zeros(4, 2); psp_sy = zeros(4, 2)
        % ticcmd
        cmd_forwardmove = zeros(4, 1); cmd_sidemove = zeros(4, 1)
        cmd_angleturn = zeros(4, 1); cmd_buttons = zeros(4, 1)

        %% ---- g_game ----
        gameaction = 0; gamestate = 3; gameskill = 2; respawnmonsters = false
        gameepisode = 1; gamemap = 1; paused = false; usergame = false; viewactive = true
        deathmatch = 0; netgame = false; playeringame = false(4, 1)
        consoleplayer = 1; displayplayer = 1
        gametic = 0; levelstarttic = 0; leveltime = 0
        totalkills = 0; totalitems = 0; totalsecret = 0
        demoplayback = false; netdemo = false; singledemo = false; timingdemo = false
        demodata; demo_p = 0; demofinished = false
        secretexit = false; wminfo = struct(); bodyque = zeros(32, 1); bodyqueslot = 0
        respawnparm = false; fastparm = false; nomonsters = false; menuactive = false
        automapactive = false

        %% ---- SOUND AND SYSTEM LAYER: s_sound, i_sound, i_system, i_video ----
        % Tables from sounds.c, indexed with the sfx or music number + 1. sfx_link is a sfx number, 0 for none.
        sfx_name; sfx_singularity; sfx_priority; sfx_link; sfx_pitch; sfx_volume; sfx_usefulness; sfx_lumpnum
        mus_name; mus_lumpnum; mus_handle
        % s_sound. A channel's origin: mobj id, minus a sector id, S_ButtonOrigin(i), or 0 for none.
        snd_SfxVolume = 15; snd_MusicVolume = 15; numChannels = 3
        ch_sfx = zeros(3, 1); ch_origin = zeros(3, 1); ch_handle = zeros(3, 1)
        mus_paused = false; mus_playing = 0; nextcleanup = 0
        % i_sound. mix_ arrays are the mixer's 8 channels. snd_on is false with no device or a fake clock.
        snd_on = false; snd_line = []; snd_bufbytes = 0; snd_steptable = []; snd_data; snd_rate
        mix_active = false(8, 1); mix_id = zeros(8, 1); mix_pos = zeros(8, 1); mix_rem = zeros(8, 1)
        mix_step = zeros(8, 1); mix_lv = zeros(8, 1); mix_rv = zeros(8, 1); mix_start = zeros(8, 1)
        mix_handle = zeros(8, 1); mix_handlenums = 0
        mus_on = false; mus_sequencer = []; mus_synth = []; mus_sequence = []
        % demovideo: the mixer runs with no device, and music calls are kept as {frame, kind, data}.
        snd_capture = false; mus_log = cell(0, 3); mus_midi = []
        % i_system. fakeclock true means a test run: no window, no sound, a clock that counts its calls.
        fakeclock = false; i_faketime = 0; i_basetime = []; i_keyscript = zeros(0, 3); i_quittic = inf
        % i_video. i_evq has a row type, data1, data2, data3 for each event waiting for I_StartTic.
        paletteSum = 0; pixelSum = 0; frameCounter = 0; i_hashpow = []
        i_alttimer = []; i_lastbutton = 1; i_fig = []; i_im = []; i_palette = []; i_evq = zeros(0, 4); i_keydown = false(1, 256)
        i_grabbed = false; i_center = [0 0]; i_buttons = 0; i_fakepointer = []
        % demovideo: called with d on every finished frame of a fake-clock run.
        i_capture = []

        %% ---- m_random ----
        rndindex = 0; prndindex = 0

        %% ---- r_main, used by the game logic too ----
        viewx = 0; viewy = 0; validcount = 1

        %% ---- RENDERER, SCREENS: v_video, r_main, r_bsp, r_segs, r_plane, r_things, r_draw, r_data, r_sky ----
        % v_video. scr0 to scr4 are 200-by-320 uint8, indexed (y + 1, x + 1).
        scr0; scr1; scr2; scr3; scr4; usegamma = 0; gammatable
        patchcache          % W_CachePatch: patchcache{lump}, the decoded picture
        % r_main
        viewz = 0; viewangle = 0; viewcos = 0; viewsin = 0; viewplayer = 1; viewangleoffset = 0
        extralight = 0; fixedcolormap = 0; centerx = 0; centery = 0; centerxfrac = 0; centeryfrac = 0
        projection = 0; framecount = 0; sscount = 0; detailshift = 0; clipangle = 0
        viewangletox; xtoviewangle; scalelight; scalelightfixed; zlight
        setsizeneeded = false; setblocks = 9; setdetail = 0; screenblocks = 9; detailLevel = 0
        finetangent_ext     % finetangent, followed by what C finds in memory past its end
        % r_draw. columnofs(x + 1) is columnofs[x]. Colormaps and sources are offsets, see r_data.
        viewwidth = 0; scaledviewwidth = 0; viewheight = 0; viewwindowx = 0; viewwindowy = 0
        columnofs = zeros(1120, 1); fuzzpos = 0; fuzzoffset; translationtables
        % The queue of columns and spans waiting to be drawn, in order.
        col_n = 0; col_x; col_x2; col_yl; col_yh; col_frac; col_iscale; col_src; col_cmap
        span_n = 0; span_y; span_x; span_count; span_xfrac; span_yfrac; span_xstep; span_ystep
        span_cmap; span_src
        % r_data. rpool is the WAD's bytes, then the composite textures: every source is an offset in it.
        rpool; colormaps; firstpatch = 0; lastpatch = 0; numpatches = 0
        firstspritelump = 0; lastspritelump = 0; numspritelumps = 0
        spritewidth; spriteoffset; spritetopoffset; spritecolpos
        textures; texturewidthmask; texturecolumnlump; texturecolumnofs; texturecompositesize
        texturecomposite; texturecolpos
        % r_sky
        skytexturemid = 0
        % r_bsp
        curline = 0; sidedef = 0; linedef = 0; frontsector = 0; backsector = 0
        ds_p = 0            % the number of drawsegs in use
        dseg_x1 = zeros(256, 1); dseg_x2 = zeros(256, 1); dseg_scale1 = zeros(256, 1)
        dseg_scale2 = zeros(256, 1); dseg_scalestep = zeros(256, 1); dseg_silhouette = zeros(256, 1)
        dseg_bsilheight = zeros(256, 1); dseg_tsilheight = zeros(256, 1); dseg_curline = zeros(256, 1)
        % Pointers into openings, or -1 for NULL: value at x is openings(pointer + x + 1).
        dseg_sprtopclip = zeros(256, 1); dseg_sprbottomclip = zeros(256, 1)
        dseg_maskedtexturecol = zeros(256, 1)
        solid_first = zeros(256, 1); solid_last = zeros(256, 1); newend = 0
        % r_segs
        rw_angle1 = 0; rw_scalestep = 0; rw_toptexturemid = 0; rw_bottomtexturemid = 0
        worldhigh = 0; worldlow = 0; pixhigh = 0; pixlow = 0; pixhighstep = 0; pixlowstep = 0
        walllights
        % r_plane. openings starts with negonearray and screenheightarray, so they are pointers too.
        openings; lastopening = 0; floorclip; ceilingclip
        lastvisplane = 0; floorplane = 0; ceilingplane = 0
        pl_height = zeros(256, 1); pl_picnum = zeros(256, 1); pl_lightlevel = zeros(256, 1)
        pl_minx = zeros(256, 1); pl_maxx = zeros(256, 1)
        pl_top; pl_bottom   % pl_top(x + 2, plane), with room for [minx - 1] and [maxx + 1]
        spanstart = zeros(200, 1); yslope = zeros(200, 1); distscale = zeros(320, 1)
        basexscale = 0; baseyscale = 0
        cachedheight = zeros(200, 1); cacheddistance = zeros(200, 1)
        cachedxstep = zeros(200, 1); cachedystep = zeros(200, 1)
        % r_things. vs_ arrays: 1 to 128 vissprites, 129 the overflow sprite, 130 avis.
        pspritescale = 0; pspriteiscale = 0; spritelights; numsprites = 0
        spr_numframes; spr_rotate; spr_lump; spr_flip
        vissprite_p = 0
        vs_mobjflags = zeros(130, 1); vs_scale = zeros(130, 1); vs_gx = zeros(130, 1); vs_gy = zeros(130, 1)
        vs_gz = zeros(130, 1); vs_gzt = zeros(130, 1); vs_texturemid = zeros(130, 1); vs_x1 = zeros(130, 1)
        vs_x2 = zeros(130, 1); vs_startfrac = zeros(130, 1); vs_xiscale = zeros(130, 1)
        vs_patch = zeros(130, 1); vs_colormap = zeros(130, 1)
        clipbot = zeros(1280, 1); cliptop = zeros(1280, 1)

        %% ---- p_map ----
        tmbbox = zeros(1, 4); tmthing = 0; tmflags = 0; tmx = 0; tmy = 0
        floatok = false; tmfloorz = 0; tmceilingz = 0; tmdropoffz = 0; ceilingline = 0
        spechit = zeros(1, 64); numspechit = 0
        bestslidefrac = 0; secondslidefrac = 0; bestslideline = 0; secondslideline = 0
        slidemo = 0; tmxmove = 0; tmymove = 0
        linetarget = 0; shootthing = 0; shootz = 0; la_damage = 0; attackrange = 0; aimslope = 0
        usething = 0; bombsource = 0; bombspot = 0; bombdamage = 0
        crushchange = false; nofit = false

        %% ---- p_maputl ----
        opentop = 0; openbottom = 0; openrange = 0; lowfloor = 0
        ic_frac = zeros(1, 512); ic_isaline = false(1, 512); ic_d = zeros(1, 512); ic_count = 0
        trace_x = 0; trace_y = 0; trace_dx = 0; trace_dy = 0
        earlyout = false; ptflags = 0

        %% ---- p_sight ----
        sightzstart = 0; topslope = 0; bottomslope = 0
        strace_x = 0; strace_y = 0; strace_dx = 0; strace_dy = 0; t2x = 0; t2y = 0
        sightcounts = zeros(1, 2)

        %% ---- p_mobj ----
        itemrespawn_x = zeros(1, 128); itemrespawn_y = zeros(1, 128)
        itemrespawn_angle = zeros(1, 128); itemrespawn_type = zeros(1, 128)
        itemrespawn_options = zeros(1, 128); itemrespawntime = zeros(1, 128)
        iquehead = 0; iquetail = 0
        % The start spots: playerstarts(p, :) is x y angle type options.
        playerstarts = zeros(4, 5); deathmatchstarts = zeros(10, 5); deathmatch_p = 0

        %% ---- p_enemy ----
        soundtarget = 0; corpsehit = 0; vileobj = 0; viletryx = 0; viletryy = 0
        braintargets = zeros(1, 32); numbraintargets = 0; braintargeton = 0
        brainspit_easy = 0  % the static int easy in A_BrainSpit
        xspeed = [65536 47000 0 -47000 -65536 -47000 0 47000]
        yspeed = [0 47000 65536 47000 0 -47000 -65536 -47000]

        %% ---- p_pspr, p_user, p_inter ----
        swingx = 0; swingy = 0; bulletslope = 0; onground = false
        maxammo_table = [200 50 300 50]; clipammo_table = [10 4 20 1]

        %% ---- p_spec and the sector movers ----
        % anims: arrays with one entry per animation. picnum and basepic are C numbers.
        anim_istexture; anim_picnum; anim_basepic; anim_numpics; anim_speed; lastanim = 0
        levelTimer = false; levelTimeCount = 0
        linespeciallist = zeros(1, 64); numlinespecials = 0
        activeceilings = zeros(1, 30); activeplats = zeros(1, 30)
        switchlist; numswitches = 0
        btn_line = zeros(1, 16); btn_where = zeros(1, 16); btn_btexture = zeros(1, 16)
        btn_btimer = zeros(1, 16); btn_soundorg = zeros(1, 16)

        %% ---- Game flow: d_main, d_net, g_game, m_menu, m_misc, wi_stuff, f_finale, f_wipe, p_saveg ----
        ui_ready = false    % true once D_DoomMain has set up drawing and the UI; G_Ticker tests it
        quitting = false    % set by I_Quit and by the end of a -timedemo run
        singletics = false
        myargv = {}; myargc = 0; wadfiles = {}; iwadpath = ''; savedir = ''
        devparm = false; modifiedgame = false; autostart = false
        startskill = 2; startepisode = 1; startmap = 1; basedefault = ''; defaultfile = ''
        frame_hook = []     % test hook: called after each I_FinishUpdate
        track_ub = false; rpool_pad = []; ub_ind = []  % test: see R_FlushColumns
        % events
        ev_type = zeros(1, 64); ev_data1 = zeros(1, 64); ev_data2 = zeros(1, 64); ev_data3 = zeros(1, 64)
        eventhead = 0; eventtail = 0
        % D_Display
        wipegamestate = 3; viewactivestate = false; menuactivestate = false; inhelpscreensstate = false
        fullscreen = false; oldgamestate = -1; borderdrawcount = 0; nodrawers = false; noblit = false
        advancedemo = false; demosequence = 0; pagetic = 0; pagename = ''
        % d_net, single player: localcmds and netcmds, a row per player and a column per BACKUPTIC
        maketic = 0; gametime = 0; skiptics = 0; ticdup = 1; oldentertics = 0
        netcmd_forwardmove = zeros(4, 12); netcmd_sidemove = zeros(4, 12); netcmd_angleturn = zeros(4, 12)
        netcmd_buttons = zeros(4, 12); netcmd_chatchar = zeros(4, 12)
        % g_game
        sendpause = false; sendsave = false; starttime = 0
        key_right = 0; key_left = 0; key_up = 0; key_down = 0; key_strafeleft = 0; key_straferight = 0
        key_fire = 0; key_use = 0; key_strafe = 0; key_speed = 0
        mousebfire = 0; mousebstrafe = 0; mousebforward = 0
        joybfire = 0; joybstrafe = 0; joybuse = 0; joybspeed = 0
        forwardmove = [25 50]; sidemove = [24 40]; angleturn = [640 1280 320]
        gamekeydown = false(1, 256); turnheld = 0
        mousearray = zeros(1, 4); mousex = 0; mousey = 0   % mousebuttons[i] is mousearray(i + 2)
        joyarray = zeros(1, 5); joyxmove = 0; joyymove = 0 % joybuttons[i] is joyarray(i + 2)
        dclicktime = 0; dclickstate = 0; dclicks = 0; dclicktime2 = 0; dclickstate2 = 0; dclicks2 = 0
        savegameslot = 0; savedescription = ''; savename = ''
        d_skill = 0; d_episode = 0; d_map = 0
        demoname = ''; demorecording = false; demoend = 0; defdemoname = ''
        % m_misc defaults
        usemouse = 1; usejoystick = 0; mb_used = 2; sndserver_filename = 'sndserver'
        % m_menu
        mouseSensitivity = 5; screenSize = 0; quickSaveSlot = -1
        messageToPrint = 0; messageString = ''; messx = 0; messy = 0; messageLastMenuActive = false
        messageNeedsInput = false; messageRoutine = []
        saveStringEnter = 0; saveSlot = 0; saveCharIndex = 0; saveOldString = ''
        savegamestrings = repmat({''}, 1, 10); endstring = ''; tempstring = ''; inhelpscreens = false
        menus = struct(); currentMenu = 'MainDef'; itemOn = 0; skullAnimCounter = 10; whichSkull = 0; epi = 0
        joywait = 0; mousewait = 0; m_mousey = 0; m_lasty = 0; m_mousex = 0; m_lastx = 0
        m_fontlump = []; m_fontwidth = []; m_fontheight = 0; m_stringstale = 0   % the hu_font, for menus and finale
        % wi_stuff: every static of the file
        wi = struct()
        % f_finale
        finalestage = 0; finalecount = 0; finaletext = ''; finaleflat = ''; laststage = 0
        castnum = 0; casttics = 0; caststate = 0; castdeath = false; castframes = 0; castonmelee = 0
        castattacking = false; castorder = {}
        % f_wipe
        wipe_go = false; wipe_y = []
        % p_saveg: the buffer is doubles, its count is save_p
        save_buf = []; save_p = 0

        %% ---- st_stuff, st_lib, m_cheat ----
        st_plyr = 0; st_firsttime = false; lu_palette = 0; st_clock = 0; st_msgcounter = 0
        st_chatstate = 0; st_gamestate = 0; st_statusbaron = false; st_chat = false; st_oldchat = false
        st_cursoron = false; st_notdeathmatch = false; st_armson = false; st_fragson = false
        % Pictures are lump numbers. st_arms(i, 1) gray, (i, 2) yellow.
        st_sbar = 0; st_tallnum = []; st_tallpercent = 0; st_shortnum = []; st_keys = []; st_faces = []
        st_faceback = 0; st_armsbg = 0; st_arms = []; sttminus = 0
        % Widgets, structs. C's int pointers are function handles: n.num(d) reads *n->num.
        w_ready; w_frags; w_health; w_armsbg; w_arms; w_faces; w_keyboxes; w_armor; w_ammo; w_maxammo
        st_fragscount = 0; st_oldhealth = -1; oldweaponsowned = zeros(1, 9); st_facecount = 0
        st_faceindex = 0; keyboxes = [-1 -1 -1]; st_randomnumber = 0; st_palette = 0; st_stopped = true
        st_calc_lastcalc = 0; st_calc_oldhealth = -1; st_lastattackdown = -1; st_priority = 0
        % cheatseq_t: struct with sequence (uint8) and p, the 1-based index C's pointer is at, 0 for NULL.
        cheat_mus; cheat_god; cheat_ammo; cheat_ammonokey; cheat_noclip; cheat_commercial_noclip
        cheat_powerup; cheat_choppers; cheat_clev; cheat_mypos
        cheat_amap = struct('sequence', uint8([178 38 38 46 255]), 'p', 0)
        cheat_xlate_table = []

        %% ---- hu_stuff, hu_lib ----
        hu_font = []; hu_fontwidth = []; hu_fontheight = 0  % hu_font(c + 1) is hu_font[c], a lump number
        hu_plr = 0; shiftxform = []; chat_on = false; message_on = false
        message_dontfuckwithme = false; message_nottobefuckedwith = false; message_counter = 0
        showMessages = 1; headsupactive = false; always_off = false; chat_dest = zeros(1, 4)
        w_title; w_chat; w_inputbuffer; w_message
        chatchars = zeros(1, 128); hu_head = 0; hu_tail = 0
        hu_lastmessage = ''; hu_shiftdown = false; hu_altdown = false; hu_num_nobrainers = 0
        cmd_chatchar = zeros(4, 1); hulib_lastautomapactive = true
        mapnames; mapnames2; mapnamesp; mapnamest; chat_macros; player_names

        %% ---- am_map ----
        am_cheating = 0; am_grid = 0; am_leveljuststarted = 1; finit_width = 320; finit_height = 168
        f_x = 0; f_y = 0; f_w = 0; f_h = 0; am_lightlev = 0; amclock = 0
        m_paninc_x = 0; m_paninc_y = 0; mtof_zoommul = 0; ftom_zoommul = 0
        m_x = 0; m_y = 0; m_x2 = 0; m_y2 = 0; m_w = 0; m_h = 0
        min_x = 0; min_y = 0; max_x = 0; max_y = 0; max_w = 0; max_h = 0; min_w = 0; min_h = 0
        min_scale_mtof = 0; max_scale_mtof = 0; old_m_w = 0; old_m_h = 0; old_m_x = 0; old_m_y = 0
        f_oldloc_x = 0; f_oldloc_y = 0; scale_mtof = 13107; scale_ftom = 0; am_plr = 0
        marknums = []; markpoints_x = zeros(1, 10); markpoints_y = zeros(1, 10); markpointnum = 0
        followplayer = 1; am_stopped = true; am_lastlevel = -1; am_lastepisode = -1
        am_cheatstate = 0; am_bigstate = 0; am_nexttic = 0; am_litelevelscnt = 0
    end

    methods
        function id = newThinker(d)
            %NEWTHINKER  A free thinker id. Ids are not reused within a level, so a
            %   pointer to a removed mobj still reads what was last there, as the freed
            %   memory normally does in Doom.
            d.th_count = d.th_count + 1;
            id = d.th_count;
            if id > d.th_capacity, d.grow(max(4096, 2 * d.th_capacity)); end
        end

        function grow(d, n)
            old = d.th_capacity;
            add = n - old;
            names = {'th_prev', 'th_next', 'th_func', 'mo_x', 'mo_y', 'mo_z', 'mo_snext', ...
                'mo_sprev', 'mo_angle', 'mo_sprite', 'mo_frame', 'mo_bnext', 'mo_bprev', ...
                'mo_subsector', 'mo_floorz', 'mo_ceilingz', 'mo_radius', 'mo_height', ...
                'mo_momx', 'mo_momy', 'mo_momz', 'mo_validcount', 'mo_type', 'mo_tics', ...
                'mo_state', 'mo_flags', 'mo_health', 'mo_movedir', 'mo_movecount', ...
                'mo_target', 'mo_reactiontime', 'mo_threshold', 'mo_player', 'mo_lastlook', ...
                'mo_tracer', 'mo_spawn_x', 'mo_spawn_y', 'mo_spawn_angle', 'mo_spawn_type', ...
                'mo_spawn_options'};
            for k = 1:numel(names)
                d.(names{k}) = [d.(names{k}); zeros(add, 1)];
            end
            d.th_data = [d.th_data; cell(add, 1)];
            d.th_capacity = n;
        end
    end
end
