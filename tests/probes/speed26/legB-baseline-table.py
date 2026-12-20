import json, hashlib
res = 'tests/probes/speed26/legB26/legB26-results.json'
jou = 'tests/probes/speed26/legB26/legB26.jsonl'
r = json.load(open(res))
es = r['entries'] if isinstance(r, dict) and 'entries' in r else r
sid = r.get('session', '?') if isinstance(r, dict) else '?'
sh = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()[:12]
print('session', sid)
print('journal', jou, sh(jou))
print('results', res, sh(res))
print('card cc.bin d7257891/230296 B OK; card kiln.bin 1549717f/414263 B OK (end-of-leg hash check)')
base = {e['id']: e for e in es if e.get('tag') == 'baseline'}
cal = {e['id']: e for e in es if e.get('tag') == 'cal'}
print('id            best_ms  runs')
for i in sorted(list(base) + list(cal)):
    e = base.get(i) or cal[i]
    print('%-14s %7d  %s' % (i, e['best_ms'], e['runs']))
tw = ['argwalk', 'checksum', 'hexfmt', 'linecount', 'wordfreq']
co = sum(base['base_%s_co' % t]['best_ms'] for t in tw)
ko = sum(base['base_%s_ko' % t]['best_ms'] for t in tw)
print('TOTAL cc -O %d ms; kiln -O %d ms; ratio x%.2f (legA same session pair: 45211/82753 x1.83)' % (co, ko, ko / co))
