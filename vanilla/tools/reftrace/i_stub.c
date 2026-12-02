/* Copyright (C) 2026 A.F.A. Part of matlab-doom.
   Free software under the GNU General Public License version 2, with no warranty. See COPYING. */
/* A system layer with no window, sound or network, for the reference trace.
   Part of a build of id Software's Doom source, GPL version 2. See build.sh. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include "doomdef.h"
#include "doomstat.h"
#include "m_misc.h"
#include "m_argv.h"
#include "d_main.h"
#include "d_net.h"
#include "g_game.h"
#include "i_system.h"
#include "i_video.h"
#include "i_sound.h"
#include "i_net.h"
#include "v_video.h"
#include "w_wad.h"
#include "d_event.h"

char *sndserver_filename = "none";
int mb_used = 16;

/* ---- system ---- */
static ticcmd_t emptycmd;
static int timeNow;
void I_Init(void) {}
byte *I_ZoneBase(int *size) { *size = 16 * 1024 * 1024; return (byte *) malloc(*size); }
int I_GetTime(void) { return timeNow++; }
void I_StartFrame(void) {}

/* Scripted keys, from the file named by REFKEYS: lines of "gametic d|u keycode", in order.
   REFQUIT is the gametic at which the program quits. */
static FILE *keyFile;
static int keyTic = -1, keyCode;
static char keyDir;
static void nextKey(void)
{
    if (!keyFile || fscanf(keyFile, "%d %c %d", &keyTic, &keyDir, &keyCode) != 3) keyTic = -1;
}
void I_StartTic(void)
{
    static int started;
    char *quit = getenv("REFQUIT");
    if (!started)
    {
        char *name = getenv("REFKEYS");
        started = 1;
        if (name) keyFile = fopen(name, "r");
        nextKey();
    }
    while (keyTic >= 0 && keyTic <= gametic)
    {
        event_t ev;
        ev.type = keyDir == 'd' ? ev_keydown : ev_keyup;
        ev.data1 = keyCode;
        ev.data2 = ev.data3 = 0;
        D_PostEvent(&ev);
        nextKey();
    }
    if (quit && gametic >= atoi(quit)) exit(0);
}
ticcmd_t *I_BaseTiccmd(void) { return &emptycmd; }
void I_Quit(void) { exit(0); }
byte *I_AllocLow(int length) { return (byte *) calloc(1, length); }
void I_Tactile(int on, int off, int total) {}
void I_Error(char *error, ...)
{
    va_list a;
    va_start(a, error);
    fprintf(stderr, "I_Error: ");
    vfprintf(stderr, error, a);
    fprintf(stderr, "\n");
    va_end(a);
    exit(strncmp(error, "timed", 5) == 0 ? 0 : 1);
}

/* ---- video ---- */
void I_InitGraphics(void) {}
void I_ShutdownGraphics(void) {}
static unsigned paletteSum;
void I_SetPalette(byte *palette)
{
    int k;
    paletteSum = 0;
    for (k = 0; k < 768; k++) paletteSum = paletteSum * 31 + palette[k];
}
void I_UpdateNoBlit(void) {}

/* One line for each finished frame: frame gametic gamestate rndindex palette pixels.
   With REFDUMP set, frame number N is written to that folder as a raw 64000 byte file for
   every N divisible by REFDUMPEVERY. Rows are stored one after another. */
extern int rndindex;
void I_FinishUpdate(void)
{
    static FILE *out;
    static int frame;
    char *name = getenv("REFFRAMES");
    unsigned sum = 0;
    int k;
    if (!name) return;
    if (!out) out = fopen(name, "w");
    for (k = 0; k < SCREENWIDTH * SCREENHEIGHT; k++) sum = sum * 31 + screens[0][k];
    fprintf(out, "%d %d %d %d %u %u\n", frame, gametic, (int) gamestate, rndindex, paletteSum, sum);
    fflush(out);
    {
        char *dir = getenv("REFDUMP");
        char *every = getenv("REFDUMPEVERY");
        if (dir && (!every || frame % atoi(every) == 0))
        {
            char path[512];
            FILE *f;
            sprintf(path, "%s/f%06d.raw", dir, frame);
            f = fopen(path, "wb");
            if (f) { fwrite(screens[0], 1, SCREENWIDTH * SCREENHEIGHT, f); fclose(f); }
        }
    }
    frame++;
}
void I_WaitVBL(int count) {}
void I_ReadScreen(byte *scr) { memcpy(scr, screens[0], SCREENWIDTH * SCREENHEIGHT); }
void I_BeginRead(void) {}
void I_EndRead(void) {}

/* ---- sound ---- */
void I_InitSound() {}
void I_UpdateSound(void) {}
void I_SubmitSound(void) {}
void I_ShutdownSound(void) {}
void I_SetChannels() {}
int I_GetSfxLumpNum(sfxinfo_t *sfx) { return 0; }
int I_StartSound(int id, int vol, int sep, int pitch, int priority) { return 0; }
void I_StopSound(int handle) {}
int I_SoundIsPlaying(int handle) { return 0; }
void I_UpdateSoundParams(int handle, int vol, int sep, int pitch) {}
void I_InitMusic(void) {}
void I_ShutdownMusic(void) {}
void I_SetMusicVolume(int volume) {}
void I_PauseSong(int handle) {}
void I_ResumeSong(int handle) {}
int I_RegisterSong(void *data) { return 1; }
void I_PlaySong(int handle, int looping) {}
void I_StopSong(int handle) {}
void I_UnRegisterSong(int handle) {}
int I_QrySongPlaying(int handle) { return 0; }

/* ---- network ---- */
void I_InitNetwork(void)
{
    doomcom = (doomcom_t *) malloc(sizeof(*doomcom));
    memset(doomcom, 0, sizeof(*doomcom));
    doomcom->ticdup = 1;
    doomcom->extratics = 0;
    doomcom->id = DOOMCOM_ID;
    doomcom->numplayers = 1;
    doomcom->numnodes = 1;
    doomcom->deathmatch = false;
    doomcom->consoleplayer = 0;
    netgame = false;
}
void I_NetCmd(void) {}

/* ---- main ---- */
int main(int argc, char **argv)
{
    myargc = argc;
    myargv = argv;
    D_DoomMain();
    return 0;
}
