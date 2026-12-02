#!/bin/sh
# Copyright (C) 2026 A.F.A. Part of matlab-doom.
# Free software under the GNU General Public License version 2, with no warranty. See COPYING.
# Builds id Software's Doom source with no window or sound, and with a line of state
# written for every game tic. This is a development tool for checking the MATLAB port.
# The game itself stays pure MATLAB, and nothing here is needed to play it.
#
# Usage: build.sh <linuxdoom-1.10 folder> <output folder>
SRC="$1"; OUT="$2"; HERE="$(cd "$(dirname "$0")" && pwd)"
rm -rf "$OUT"; mkdir -p "$OUT/inc"; cp "$SRC"/*.c "$SRC"/*.h "$OUT"/; cd "$OUT"
rm -f i_main.c i_net.c i_sound.c i_system.c i_video.c
cp "$HERE/i_stub.c" "$HERE/reftrace.c" .
# Headers that Windows does not have.
echo '#include <limits.h>
#define MAXCHAR ((char)0x7f)
#define MAXSHORT ((short)0x7fff)
#define MAXINT ((int)0x7fffffff)
#define MAXLONG ((long)0x7fffffff)
#define MINCHAR ((char)0x80)
#define MINSHORT ((short)0x8000)
#define MININT ((int)0x80000000)
#define MINLONG ((long)0x80000000)' > inc/values.h
echo '#include <malloc.h>' > inc/alloca.h
echo '#include <string.h>
#define strcasecmp stricmp
#define strncasecmp strnicmp' > inc/strings.h
# Files are binary on Windows.
sed -i 's/O_RDONLY | O_BINARY/O_RDONLY | 0x8000/; s/open (filename, O_RDONLY/open (filename, 0x8000 | O_RDONLY/' w_wad.c
# Names that clash with the Windows C library.
sed -i 's/strupr/doom_strupr/g; s/filelength/doom_filelength/g' *.c *.h
sed -i '/doomdata/s/,0)/)/' d_main.c
# Demos from version 1.9 play on this source.
sed -i 's/if ( \*demo_p++ != VERSION)/if (*demo_p++ < 106)/' g_game.c
# One game tic per frame, never depending on the clock, also outside -timedemo.
sed -i 's/^boolean[[:space:]]*singletics[[:space:]]*=[[:space:]]*false;/boolean singletics = true;/' d_main.c
grep -q 'singletics = true' d_main.c || { echo "singletics not set"; exit 1; }
# Write the trace after every tic.
sed -i 's/^void G_Ticker (void) *$/void RefTrace(void);\nvoid G_Ticker2 (void);\nvoid G_Ticker (void) { G_Ticker2(); RefTrace(); }\nvoid G_Ticker2 (void)/' g_game.c
gcc -m32 -O1 -w -std=gnu89 -fno-strict-aliasing -DNORMALUNIX -Iinc -I. -o reftrace.exe *.c -lm 2>&1 | head -40
