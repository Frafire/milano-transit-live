#!/usr/bin/env bash
# Build the game from the ATM timetable (GTFS) and the track files in data/.
# Usage: ./build.sh [path/to/unzipped/gtfs] [YYYYMMDD service day]
# Without a path it uses data/gtfs_m3, the M3 extract kept in the project (feed version in its README).
# ALL_LINES=1 also builds M1, M4 and the buses: that needs the full feed (path to it as first argument).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
GTFS="$(cd "${1:-$ROOT/data/gtfs_m3}" && pwd)"
DAY="${2:-20260923}"
B="$ROOT/build"; mkdir -p "$B"
find "$ROOT/data" -maxdepth 1 -type f -exec cp {} "$B"/ \;
export PYTHONPATH="$ROOT/tools" GTFS
cd "$B"
echo "== timetable for service day $DAY"
STOP_FIX="$ROOT/data/fermate_m3.json" python3 "$ROOT/tools/build_data.py" "$GTFS" "$DAY" data.json
gzip -9 -kf data.json
echo "== M3";  LINE=M3 python3 "$ROOT/tools/build_line.py" > m3.log
if [ -n "${ALL_LINES:-}" ]; then
  echo "== M4";  LINE=M4 python3 "$ROOT/tools/build_line.py" > m4.log
  echo "== M1";  LINE=M1 TRACKS=osm_m1.txt python3 "$ROOT/tools/build_trips.py" > m1.log
  echo "== bus 130"; ROUTE=B130 SIZE=18 python3 "$ROOT/tools/build_bus.py"
  echo "== bus 64";  ROUTE=B64 SIZE=12 DISPLAY=1 python3 "$ROOT/tools/build_bus.py"
fi
grep -h "tail clashes\|not covered\|test loop" m3.log || true
echo "== normal day driven by the agents"
node "$ROOT/tools/precompute_live.js"
echo "== tests"
python3 "$ROOT/tests/check_tails.py"
python3 "$ROOT/tests/check_depot.py"
python3 "$ROOT/tests/sinottico_check.py"      # (the drawings: nodes and pieces closer than 10 px, only reported)
python3 "$ROOT/tests/nome_deposito_check.py"  # (the depot is "Deposito Rogoredo" (ROD), not San Donato: Giovanni 17 Nov 2026)
python3 "$ROOT/tests/nomi_segnali_deposito_check.py"  # (the depot signals named as on the ACEI board: heads 78-N and N+19, talpe 78+N and 20-N)
python3 "$ROOT/tests/binari_lisci_check.py"  # (the tracks on the map without corners between the OSM points, at most 0.5 m off them: Giovanni 18 Nov 2026)
node "$ROOT/tests/lint_check.js"            # (names nothing defines, functions written twice, code after a return; skipped without ESLint)
node "$ROOT/tests/engine_test.js"
node "$ROOT/tests/platform_speed_test.js"   # (written on 30 Oct and never run by the build)
node "$ROOT/tests/day_agents_check.js" 5 24
node "$ROOT/tests/interlocking_check.js" 5 24
node "$ROOT/tests/timetable_check.js"
python3 "$ROOT/tests/itineraries_check.py"
node "$ROOT/tests/routes_rules_check.js"
node "$ROOT/tests/closures_check.js"
node "$ROOT/tests/c1_check.js"
node "$ROOT/tests/radio_check.js"
python3 "$ROOT/tests/radio_excel_check.py"   # (the radio files up to date with the Excels; skipped without openpyxl)
node "$ROOT/tests/radio_varieta_check.js"    # (the phrases said most in a day with one text only: a note; data/radio_uso_m3.json from tools/radio_conteggio.js)
python3 "$ROOT/tests/schema_check.py"
node "$ROOT/tests/pc_check.js"
node "$ROOT/tests/pcf_check.js"
node "$ROOT/tests/ricoveri_check.js"         # (the tail of Brenta and Bin rimessa Centrale 2 in a closure, the Excel's sheet Ricoveri)
node "$ROOT/tests/instr_check.js"
node "$ROOT/tests/giornate_check.js"         # (two whole days with a DCT who goes along: an investimento with San Donato closed, a strike with the whole line closed)
node "$ROOT/tests/precedenze_sd_check.js"     # (San Donato: the depot train in time before the tails, Precedenza 8; tails first in the ripresa after a closure, Precedenza 29)
node "$ROOT/tests/illegal_sd_check.js"
node "$ROOT/tests/sheds_check.js"
node "$ROOT/tests/faults_check.js"
node "$ROOT/tests/headway_check.js" || echo "WARNING: trains closer than 2 minutes"
# (the changes of cab beyond the signal that clears the way back, Giovanni 20 Nov 2026: a warning until the tails of
# Comasina are settled, position 1 reaches past #A10)
node "$ROOT/tests/cambio_banco_check.js" || echo "WARNING: changes of cab not beyond their signal (tests/cambio_banco_check.js)"
# Saturday and Sunday: their own service days of the same feed (GTFS s_ and f_), built the same way next to build/
# (SAT_DAY, SUN_DAY: a Saturday and a Sunday of the feed); the main checks of the day driven by the agents on them
SAT_DAY="${SAT_DAY:-20260919}"; SUN_DAY="${SUN_DAY:-20260920}"
for pair in "sat:$SAT_DAY" "sun:$SUN_DAY"; do
  n="${pair%%:*}"; d="${pair##*:}"; BD="$ROOT/build_$n"; mkdir -p "$BD"
  find "$ROOT/data" -maxdepth 1 -type f -exec cp {} "$BD"/ \;
  echo "== $n: timetable for service day $d"
  (cd "$BD" && STOP_FIX="$ROOT/data/fermate_m3.json" python3 "$ROOT/tools/build_data.py" "$GTFS" "$d" data.json > bd.log && gzip -9 -kf data.json && LINE=M3 python3 "$ROOT/tools/build_line.py" > m3.log && \
    grep -h "tail clashes\|not covered" m3.log && node "$ROOT/tools/precompute_live.js" > pre.log && python3 "$ROOT/tests/check_tails.py" && python3 "$ROOT/tests/check_depot.py" && \
    node "$ROOT/tests/day_agents_check.js" 5 24 && node "$ROOT/tests/timetable_check.js" && (node "$ROOT/tests/headway_check.js" || echo "WARNING ($n): trains closer than 2 minutes"))
done
# the historical timetables of the M3 (Giovanni 10 Nov 2026; data/storico: Expo 2015, Milano Cortina 2026): their GTFS is
# made by tools/orari_storici.py (the PDF) and tools/storico_corse.py (the runs; the "ogni X'-Y'" stretches are a
# PROPOSTA), built like a day of today in build_storico/<nome>_<1|6|7>, packed as dati/m3_<nome>_<1|6|7>.js and loaded only
# with gioca.html?orario=<nome>. The fleet of that year (FLOTTA: the year in <nome>, tools/fleet_m3.py). Playable (data/linee.json "orari"): their checks only warn, they never stop the build (the day driven
# by the agents has 30 minutes at most: a day that never ends is a warning too). Milano Cortina 2026: a departure up to
# 150 s late (very high frequency up to 2 at night, Giovanni 19 Nov 2026), the others 120 s
for nome in expo2015 milanocortina2026; do
  G="$ROOT/data/storico/gtfs_m3_$nome"; [ -d "$G" ] || continue
  for n in 1 6 7; do
    d=$(python3 -c "import json; print(json.load(open('$ROOT/data/storico/m3_${nome}_corse.json'))['giorni'][{'1': 'feriale', '6': 'sabato', '7': 'festivo'}['$n']])")
    BD="$ROOT/build_storico/${nome}_$n"; mkdir -p "$BD"
    find "$ROOT/data" -maxdepth 1 -type f -exec cp {} "$BD"/ \;
    echo "== M3 $nome ($n): service day $d"
    (cd "$BD" && STOP_FIX="$ROOT/data/fermate_m3.json" python3 "$ROOT/tools/build_data.py" "$G" "$d" data.json > bd.log && gzip -9 -kf data.json && FLOTTA="${nome//[!0-9]/}" WASH_CACHE_DIR="$B" LINE=M3 python3 "$ROOT/tools/build_line.py" > m3.log && \
      grep -h "real fleet\|tail clashes" m3.log && timeout 1800 node "$ROOT/tools/precompute_live.js" > pre.log && \
      { python3 "$ROOT/tests/check_tails.py" && python3 "$ROOT/tests/check_depot.py" && MAX_LATE=$([ "$nome" = milanocortina2026 ] && echo 150 || echo 120) node "$ROOT/tests/day_agents_check.js" 5 24 && node "$ROOT/tests/timetable_check.js"; } > checks.log 2>&1 && echo "   checks ok") \
      || echo "WARNING (M3 $nome $n, a check failed, the day is still packed and playable): see build_storico/${nome}_$n/checks.log"
  done
done
# M2, tappa 1 (in test): its own timetable extract (data/gtfs_m2) and the turni, in build_m2/<1|6|7>; nothing of the
# M3 build is used or changed. tools/assemble_m2.py packs it.
GTFS_M2="$ROOT/data/gtfs_m2"
echo "== M2: signals placed in the editor (data/rules_m2.json)"
python3 "$ROOT/tests/m2_signals_check.py" "$ROOT"
# the signals Giovanni gave are kept field by field (his export of 6 Nov, the first 42)
python3 "$ROOT/tests/m2_restore_check.py" "$ROOT"
for pair in "1:$DAY" "6:$SAT_DAY" "7:$SUN_DAY"; do
  n="${pair%%:*}"; d="${pair##*:}"; BD="$ROOT/build_m2/$n"; mkdir -p "$BD"
  cp "$ROOT/data/operations_m2.json" "$ROOT/data/osm_m2.txt" "$ROOT/data/osm_m2_platforms.json" "$ROOT/data/banchine_m2.json" "$BD"/
  echo "== M2 ($n): timetable for service day $d, turni, runs on the real tracks"
  # the runs on the tracks: the M1's builder (tools/build_trips.py); PICK_DOT 0.3: see the note there (Garibaldi)
  (cd "$BD" && python3 "$ROOT/tools/build_data.py" "$GTFS_M2" "$d" data.json 2> bd.log && gzip -9 -kf data.json && \
    python3 "$ROOT/tools/turni_m2.py" && LINE=M2 TRACKS=osm_m2.txt PICK_DOT=0.3 PLATFORMS=osm_m2_platforms.json PLATFORM_EDITS=banchine_m2.json TRACK_DIRS=1 python3 "$ROOT/tools/build_trips.py" > trips.log && \
    python3 "$ROOT/tools/depositi_m2.py" "$ROOT/data/depositi_m2.json" && python3 "$ROOT/tests/m2_depositi_check.py" "$ROOT/data/depositi_m2.json" && \
    python3 "$ROOT/tools/lisci_m2.py" && python3 "$ROOT/tests/m2_lisci_check.py" && \
    python3 "$ROOT/tools/net_m2.py" "$ROOT/data" && python3 "$ROOT/tests/m2_net_check.py" && \
    grep -h "^patterns\|written" trips.log && python3 "$ROOT/tests/m2_check.py")
done
cd "$B"
echo "== page"
python3 "$ROOT/tools/assemble.py"
echo "== the page in a browser (depot, test loop, radio)"
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/page_check.js"; else echo "(skipped: Playwright not installed)"; fi
echo "== the menu in a browser (only the chosen line is loaded)"
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/home_check.js"; else echo "(skipped: Playwright not installed)"; fi
echo "== the panels of each line (data/capacita.json)"
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/caps_check.js"; else echo "(skipped: Playwright not installed)"; fi
echo "== the M2 signals on the map and in the editor (track choice, sizes by zoom)"
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/m2_editor_check.js"; else echo "(skipped: Playwright not installed)"; fi
python3 "$ROOT/tests/m2_scheda_check.py"
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/m2_fronts_check.js"; else echo "(skipped: Playwright not installed)"; fi
if node -e "require('playwright')" 2>/dev/null; then node "$ROOT/tests/velette_m3_check.js"; else echo "(skipped: Playwright not installed)"; fi
