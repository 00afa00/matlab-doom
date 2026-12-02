/* Copyright (C) 2026 A.F.A. Part of matlab-doom.
   Free software under the GNU General Public License version 2, with no warranty. See COPYING. */
/* Writes one line for each game tic, so that a port can be compared tic by tic:
   gametic gamestate leveltime rndindex player x y z angle momx momy health armor
   ammo... thinkers mobjs mobjsum.
   mobjsum adds up the position, state number, tics and health of every thing, in list order. */
#include <stdio.h>
#include <stdlib.h>
#include "doomdef.h"
#include "doomstat.h"
#include "p_local.h"
#include "m_random.h"
#include "d_think.h"
#include "info.h"

extern int prndindex;
static FILE *out;

void RefTrace(void)
{
    thinker_t *t;
    mobj_t *mo;
    player_t *p = &players[0];
    unsigned sum = 0;
    int things = 0, thinkers = 0, k;

    if (!out)
    {
        char *name = getenv("REFTRACE");
        out = fopen(name ? name : "reftrace.txt", "w");
    }
    if (gamestate == GS_LEVEL)
    {
        for (t = thinkercap.next; t != &thinkercap; t = t->next)
        {
            thinkers++;
            if (t->function.acp1 != (actionf_p1) P_MobjThinker) continue;
            mo = (mobj_t *) t;
            things++;
            sum = sum * 31 + (unsigned) mo->x;
            sum = sum * 31 + (unsigned) mo->y;
            sum = sum * 31 + (unsigned) mo->z;
            sum = sum * 31 + (unsigned) (mo->state - states);
            sum = sum * 31 + (unsigned) mo->tics;
            sum = sum * 31 + (unsigned) mo->health;
        }
    }
    fprintf(out, "%d %d %d %d", gametic, (int) gamestate, leveltime, prndindex);
    if (gamestate == GS_LEVEL && p->mo)
    {
        fprintf(out, " %d %d %d %u %d %d", p->mo->x, p->mo->y, p->mo->z,
                (unsigned) p->mo->angle, p->mo->momx, p->mo->momy);
        fprintf(out, " %d %d %d", p->health, p->armorpoints, (int) p->readyweapon);
        for (k = 0; k < NUMAMMO; k++) fprintf(out, " %d", p->ammo[k]);
        fprintf(out, " %d %d %u", thinkers, things, sum);
    }
    fprintf(out, "\n");
    fflush(out);
}
