"""The M2 signals in data/rules_m2.json against what Giovanni gave:
(a) the 116 signals of his editor export of 6 Nov 2026 (tests/fixtures/m2_export_2026-11-06.txt, the Cologno - Gessate
    side, 6 of them "vela + manovra" of the old editor) are in the file, each field identical; the only addition is
    the id (code) for the ones the export did not have, and the editor's "moved" flag is not kept; the ones Giovanni
    changed afterwards (CHANGED_EXPORT) keep their place, track and way;
(b) the first 42 (Assago - Famagosta, tests/fixtures/m2_signals_42.json) are unchanged, field by field, except the
    changes Giovanni asked for afterwards, listed in CHANGED below.
Usage: python3 tests/m2_restore_check.py [repo root]. Exit code 1 if one fails."""
import json, os, sys
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
F = os.path.join(ROOT, 'tests', 'fixtures')
R = json.load(open(os.path.join(ROOT, 'data', 'rules_m2.json')))['signals']
txt = open(os.path.join(F, 'm2_export_2026-11-06.txt')).read()
EXP = json.loads(txt[txt.index('{'):])['signals']
OLD = json.load(open(os.path.join(F, 'm2_signals_42.json')))
# id -> the fields Giovanni changed afterwards in the first 42: the names of Assago Forum - Assago Nord from the
# colleague's list (21 and 22 Nov); B24a moved off the next track, with a short pole (17 Dec)
CHANGED = {'M2-s006': {'name_from': 'Giovanni 21/11/2026, elenco del collega: partenza da Assago Forum (pari) (era B01a)', 'name': 'S60a'}, 'M2-s007': {'name_from': 'Giovanni 21/11/2026, elenco del collega: partenza illegale da Assago Forum (pari) (era B02b)', 'name': 'S60b'}, 'M2-s008': {'name_from': 'Giovanni 21/11/2026, elenco del collega: protezione di Assago Forum (dispari) (era B03a)', 'name': 'S51'}, 'M2-s009': {'name_from': 'Giovanni 21/11/2026, elenco del collega (era B04a)', 'name': 'S62'}, 'M2-s010': {'name_from': 'Giovanni 21/11/2026, elenco del collega (era B05a)', 'name': 'S53'}, 'M2-s011': {'name_from': 'Giovanni 21/11/2026, elenco del collega (era B06a)', 'name': 'S64'}, 'M2-s012': {'name_from': 'Giovanni 21/11/2026, elenco del collega (era B07a)', 'name': 'S55'}, 'M2-s013': {'name_from': 'Giovanni 21/11/2026, elenco del collega: protezione di Assago Nord (pari) (era POSTO 126a)', 'name': 'S66'}, 'M2-s014': {'name_from': 'Giovanni 21/11/2026, elenco del collega: partenza da Assago Nord (dispari) (era B08a)', 'name': 'S57'}, 'M2-s015': {'name_from': 'Giovanni 21/11/2026, elenco del collega: partenza da Assago Nord verso Famagosta (pari) (era S57a)', 'name': 'S68'}, 'M2-s017': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B10a)', 'name': 'S70'}, 'M2-s018': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B11a)', 'name': 'S72'}, 'M2-s020': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B13a)', 'name': 'S74'}, 'M2-s022': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B15a)', 'name': 'S76'}, 'M2-s024': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B17a)', 'name': 'S78'}, 'M2-s026': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B19a)', 'name': 'S80'}, 'M2-s028': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B21a)', 'name': 'S82'}, 'M2-s030': {'name': 'S84', 'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B23a)'}, 'M2-s033': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B26a)', 'name': 'S86'}, 'M2-s035': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B28a)', 'name': 'S88'}, 'M2-s036': {'name_from': 'Giovanni 22/11/2026, elenco del collega: pari da Assago Nord a Famagosta (era B29a)', 'name': 'S90'}, 'M2-s038': {'name_from': 'la tavola con il 45, senza numero: contata come S92 (Giovanni 22/11/2026, elenco del collega)', 'name': 'S92'}, 'M2-s031': {'w': 371, 'lat': 45.426349, 'lon': 9.16204, 'on_track': [45.42634, 9.162064], 'offset_m': 2.1, 'heading': 207, 'mount': 'corto'}, 'M2-s041': {'name_from': 'nome provvisorio (B = da cambiare), Giovanni 5/11/2026; non è S100: è sulla linea da Abbiategrasso a Famagosta (Giovanni 22/11/2026)'}}
DELETED = {'M2-s040': 'B32a, Giovanni 6 Nov: drifted far from its track, deleted'}   # of the first 42
# signals of the export Giovanni changed afterwards (not compared): id -> what he asked
CHANGED_EXPORT = {'M2-mw46zpmvnp': 'a marmotta (photo of 6 Nov), same place, track and way'}
# signals of the export Giovanni corrected on 22 Nov (where they were): turned or made illegale (S74a, S36b, the one at the
# depot of Gorgonzola); and the names, all from the colleague's list since then: not compared
FIXED_22NOV = {(45.542247, 9.424317): 'M2-mw479inkd', (45.521077, 9.332752): 'M2-mw41erak52', (45.540798, 9.418153): 'M2-mw472nm527'}
NOT_COMPARED = ('name', 'name_from')
bad = 0
def check(ok, what):
    global bad
    print(('ok   ' if ok else 'FAIL ') + what); bad += not ok
same_place = lambda a, b: abs(a['lat'] - b['lat']) < 1e-9 and abs(a['lon'] - b['lon']) < 1e-9 and a.get('dir') == b.get('dir')
miss, diff = [], []
for e in EXP:
    if e.get('id') in CHANGED_EXPORT:
        s = [x for x in R if x.get('id') == e['id']]
        if not (len(s) == 1 and all(s[0].get(k) == e.get(k) for k in ('w', 'lat', 'lon', 'on_track', 'heading', 'dir'))): miss.append(e)
        continue
    if (e['lat'], e['lon']) in FIXED_22NOV:
        if not any(x.get('id') == FIXED_22NOV[(e['lat'], e['lon'])] for x in R): miss.append(e)
        continue
    got = [s for s in R if (e.get('id') and s.get('id') == e['id']) or (not e.get('id') and same_place(s, e))]
    if len(got) != 1: miss.append(e); continue
    s = got[0]; want = {k: v for k, v in e.items() if k not in ('moved',) + NOT_COMPARED}
    have = {k: v for k, v in s.items() if not (k == 'id' and not e.get('id')) and k not in NOT_COMPARED}
    if have != want: diff.append((e.get('id') or (e['lat'], e['lon']), sorted(set(have.items()) ^ set(want.items()), key=str) if all(not isinstance(v, (list, dict)) for v in list(have.values()) + list(want.values())) else 'fields differ'))
check(not miss, 'export of 6 Nov: %d of %d signals in the file' % (len(EXP) - len(miss), len(EXP)))
check(not diff, 'export of 6 Nov: every field identical (%d differ%s)' % (len(diff), ': ' + str(diff[:3]) if diff else ''))
# only the signals of this export: later exports (13 Dec, Cadorna - Caiazzo) add semafori with their own manovra
in_exp = lambda s: any((e.get('id') and s.get('id') == e['id']) or (not e.get('id') and same_place(s, e)) for e in EXP)
man = [s for s in R if s.get('manovra') and in_exp(s)]
check(len([e for e in EXP if e.get('manovra')]) == len(man) == 6, 'vela + manovra of the old editor: %d in the file, as in the export (6)' % len(man))
byid = {s.get('id'): s for s in R}
d42 = []
for o in OLD:
    if o['id'] in DELETED:
        if o['id'] in byid: d42.append((o['id'], 'should be deleted'))
        continue
    s = byid.get(o['id'])
    if s is None: d42.append((o['id'], 'missing')); continue
    want = dict(o, **CHANGED.get(o['id'], {}))
    if s != want: d42.append((o['id'], sorted(k for k in set(s) | set(want) if s.get(k) != want.get(k))))
check(not d42, 'the first 42 (Assago - Famagosta) unchanged, %d deleted by Giovanni (%d differ%s)' % (len(DELETED), len(d42), ': ' + str(d42[:3]) if d42 else ''))
# the export of 6 Nov, 11:44 (Famagosta: shunts, galleria signals, S01 and S02 with their marmotta): in the file as given
txt2 = open(os.path.join(F, 'm2_export_2026-11-06b.txt')).read(); EXP2 = json.loads(txt2[txt2.index('{'):])['signals']
bad2 = [e['id'] for e in EXP2 if byid.get(e['id']) != {k: v for k, v in e.items() if k != 'moved'}]
check(not bad2, 'export of 6 Nov 11:44: %d signals in the file, each field identical%s' % (len(EXP2) - len(bad2), ': ' + ', '.join(bad2) if bad2 else ''))
# the export of 17 Nov (the Cologno branch, Cascina Gobba - Cologno Nord): in the file as given, except the names, set from
# the colleague's list of the M2 signals (Elenco segnali, 16 Nov) by their place along the branch (and the numbers Giovanni
# had put in desc, now in the name)
txt3 = open(os.path.join(F, 'm2_export_2026-11-17.txt')).read(); EXP3 = json.loads(txt3[txt3.index('{'):])['signals']
bad3 = [e['id'] for e in EXP3 if not byid.get(e['id']) or {k: v for k, v in byid[e['id']].items() if k not in ('name', 'desc')} != {k: v for k, v in e.items() if k not in ('moved', 'name', 'desc')}]
named = [byid[e['id']]['name'] for e in EXP3 if byid.get(e['id']) and e['type'] == 'main']
check(not bad3 and all(n.startswith('POSTO 2') for n in named), 'export of 17 Nov: %d signals in the file, each field identical but the name; %d main signals named from the list%s' % (len(EXP3) - len(bad3), len(named), ': ' + ', '.join(bad3) if bad3 else ''))
sys.exit(1 if bad else 0)
