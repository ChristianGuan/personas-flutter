"""Validate paired measured scenarios and emit a compact, reproducible comparison."""
from pathlib import Path
import json,csv
root=Path(__file__).resolve().parents[2]
out=root/'docs/production-readiness/evidence/phase2'
rows=[]
for n in [100,500,1000,5000,10000,20000]:
 for phase in ['all','restart']:
  a=json.loads((out/f'pipeline-legacy-{n}-{phase}.json').read_text())
  b=json.loads((out/f'pipeline-adaptive-{n}-{phase}.json').read_text())
  assert len(a['samples'])==len(b['samples'])==(5 if phase=='all' else 1)
  for before,after in zip(a['samples'],b['samples']):
   assert before['scenario']==after['scenario']
   assert before['decisionDigest']==after['decisionDigest']
   assert before['photos']==after['photos'] and before['errors']==after['errors']==0
   assert after['cache']['reservedBytes']<=b['budgetBytes']
   name=after['scenario'];hits=after['timers']['cacheHits']
   if name.startswith(('B_','C_')):
    assert hits/after['photos']>=.99 and after['evictionsInScenario']==0
   if name.startswith('B_'):
    assert after['elapsedMs']<=b['samples'][0]['elapsedMs']*.1
   rows.append({'count':n,'scenario':name,'photos':after['photos'],'beforeMs':round(before['elapsedMs'],3),'afterMs':round(after['elapsedMs'],3),'beforeHits':before['timers']['cacheHits'],'afterHits':hits,'afterMisses':after['timers']['cacheMisses'],'beforeEvictions':before['evictionsInScenario'],'afterEvictions':after['evictionsInScenario'],'afterPeakPssKb':after['peakPssKb'],'afterCpuMs':after['cpuMs'],'firstMatchMs':after['firstMatchMs'],'decisionDigestUnchanged':True})
with (out/'pipeline-comparison.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
report={'pairedScenarios':len(rows),'measuredScenarios':len(rows)*2,'allDecisionDigestsUnchanged':True,'allErrorsZero':True,'adaptiveReservationsWithinBudget':True,'allRepeatedSearchesAtLeast99PercentHits':True,'allRepeatedSearchesAtLeast90PercentFasterThanTheirColdSearch':True,'sampledPssRangeKb':[min(r['afterPeakPssKb'] for r in rows),max(r['afterPeakPssKb'] for r in rows)],'limitations':['Synthetic unique transformed load from400 authorized original AT&T images, not20000 independent real photos','Reference1 yields no matches in transformed load; firstMatchMs=null is intentional; reference2 positive cases reported separately','PSS sampled every250ms; native main looper delay is not Flutter FPS','F uses a new process and cold facial cache; model/reference preparation and filesystem caches excluded','Host contention and emulator measurements are not physical-device guarantees'],'rows':rows}
(out/'pipeline-comparison.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='rows'},indent=2))
