// Precedenze 8 and 29 (San Donato, Giovanni 14 Dec 2026): a train out of the depot (#A06) and one out of a tail want the
// same platform. "Ad inizio giornata per favorire i treni in uscita" the depot train in time goes first (riga 8); "nel caso
// di ripresa dopo un guasto o un problema grave" the tail goes first (riga 29). web/routes.js on a small network: the
// depot track and a tail join at a switch onto the platform track; a third train stands on the platform, then leaves.
// The caller (web/agents.js, depotFirst) says which case it is: st.depotFirst[k] true / false, or nothing (no precedence:
// the one that has waited longer). Run from anywhere: node tests/precedenze_sd_check.js
const R = require('../web/routes.js');
const netEdges = [{ a: 10, b: 13, len: 200, cat: 'yard' }, { a: 11, b: 13, len: 200, cat: 'main' }, { a: 13, b: 12, len: 200, cat: 'main' }, { a: 12, b: 14, len: 200, cat: 'main' }];
const pathEdges = [{ e: [[0, 1, 0, 200], [2, 1, 200, 400]] }, { e: [[1, 1, 0, 200], [2, 1, 200, 400]] }];
const itineraries = [
  { id: 'SD-11', start: 6, frm: 'uscita deposito Rogoredo', to: 'San Donato binario 3', ways: [[0, 2]], when: 'servizio normale', prio: 'alta' },
  { id: 'SD-9', start: 7, frm: 'San Donato tronchetto 2', to: 'San Donato binario 3', ways: [[1, 2]], when: 'servizio normale', prio: 'alta' }];
const RT = R.create({ sigall: { 0: [[190, 6, 0]], 1: [[190, 7, 0]] }, pathEdges, netEdges, itineraries, times: { blade: 0, signal: 0 } });
const DEP = 1, TAIL = 2, PLAT = 9;
let bad = 0;
function run(label, df, first, expect, waits) {
  const st = RT.fresh(); st.t = 1000; if (df != null) st.depotFirst = { [DEP]: df };
  let onPlat = true;
  const occ = ei => ({ 0: [[DEP, 80, 185]], 1: [[TAIL, 80, 185]], 2: onPlat ? [[PLAT, 50, 155]] : [] })[ei] || [];
  const ask = k => RT.request(st, k, k === DEP ? 0 : 1, 190, k === DEP ? 6 : 7, occ);
  // both wait for the platform (the depot train since waits.dep, the tail since waits.tail)
  st.t = 1000 + waits.dep; ask(DEP); st.t = 1000 + waits.tail; ask(TAIL);
  st.t = 1300; ask(DEP); ask(TAIL);
  onPlat = false; st.t = 1310;
  // the platform is free: the one named first asks first
  const a = ask(first), b = ask(first === DEP ? TAIL : DEP);
  const got = a ? first : b ? (first === DEP ? TAIL : DEP) : null;
  const ok = got === expect;
  if (!ok) bad++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}: the platform to ${got === DEP ? 'the depot train (SD-11)' : got === TAIL ? 'the tail train (SD-9)' : 'nobody'}${ok ? '' : ', expected ' + (expect === DEP ? 'the depot train' : 'the tail train')}`);
}
// riga 8: the depot train in time goes first, also when the tail train asks first and has waited longer
run('normal service, depot train in time, tail asks first', true, TAIL, DEP, { dep: 60, tail: 0 });
run('normal service, depot train in time, depot asks first', true, DEP, DEP, { dep: 60, tail: 0 });
// riga 29: in the ripresa the tail goes first, also when the depot train asks first and has waited longer
run('ripresa after a closure, depot asks first', false, DEP, TAIL, { dep: 0, tail: 60 });
run('ripresa after a closure, tail asks first', false, TAIL, TAIL, { dep: 0, tail: 60 });
// neither (a depot train early): the same priority, the one that has waited longer than 90 s more goes first
run('no precedence, the depot train waited 3 minutes longer', undefined, TAIL, DEP, { dep: 0, tail: 180 });
if (bad) { console.log(bad + ' problem(s)'); process.exit(1); }
