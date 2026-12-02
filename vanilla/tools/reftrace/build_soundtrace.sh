#!/bin/sh
# Copyright (C) 2026 A.F.A. Part of matlab-doom.
# Free software under the GNU General Public License version 2, with no warranty. See COPYING.
# A build of the reference program that logs every I_StartSound with the M_Random position.
# Only sound's use of M_Random is left in, so that the log can be compared with game logic
# run without the status bar and wipes. Those are the other users, and they do not affect
# the game. See tests/vd_soundtrace.m.
#
# Usage: build_soundtrace.sh <linuxdoom-1.10 folder> <output folder>
SRC="$1"; OUT="$2"; HERE="$(cd "$(dirname "$0")" && pwd)"
sh "$HERE/build.sh" "$SRC" "$OUT"
cd "$OUT" || exit 1
for f in *.c; do
    case "$f" in
        s_sound.c|m_random.c) ;;
        *) sed -i 's/M_Random/M_RandomNotSound/g' "$f" ;;
    esac
done
echo 'int M_RandomNotSound(void) { return 0; }' >> m_random.c
sed -i 's/^int I_StartSound(int id, int vol, int sep, int pitch, int priority) { return 0; }$/extern int rndindex;\nint I_StartSound(int id, int vol, int sep, int pitch, int priority)\n{\n    static FILE *f;\n    if (!f) f = fopen(getenv("SOUNDLOG"), "w");\n    fprintf(f, "%d %d %d %d %d %d %d\\n", gametic, id, vol, sep, pitch, priority, rndindex);\n    fflush(f);\n    return 0;\n}/' i_stub.c
sed -i 's/^extern int rndindex;$/\/\/ rndindex declared above/2' i_stub.c
grep -q SOUNDLOG i_stub.c || { echo "I_StartSound not patched"; exit 1; }
gcc -m32 -O1 -w -std=gnu89 -fno-strict-aliasing -DNORMALUNIX -Iinc -I. -o soundtrace.exe *.c -lm 2>&1 | head -40
