#!/bin/bash
# englisch_bauen.sh <godot> <ziel/englisch.pck> : baut das englische Sprachpaket aus scripts/ und docs/englisch
set -e
GD=$1; ZIEL=$(realpath -m "$2"); HIER=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d)
mkdir -p $T/p $T/leer; cp -a $HIER/scripts $HIER/project.godot $HIER/export_presets.cfg $T/p/
sed -i '/^config\/icon=/d;/^boot_splash/d' $T/p/project.godot; sed -i '/icon/d' $T/p/export_presets.cfg
(cd $HIER; python3 tools/uebersetzen.py bau $T/p) >&2
echo 'config_version=5' > $T/leer/project.godot
timeout 80 $GD --headless --path $T/p --export-pack "Windows Desktop" $T/voll.pck > $T/log 2>&1 </dev/null || true
[ -f $T/voll.pck ] || { tail -20 $T/log; exit 1; }
rm -f $ZIEL; timeout 60 $GD --headless --path $T/leer --script $HIER/tools/englisch_packen.gd -- $T/voll.pck $ZIEL 2>&1 </dev/null | grep -E "englisch|ERROR"
ls -la $ZIEL; rm -rf $T
