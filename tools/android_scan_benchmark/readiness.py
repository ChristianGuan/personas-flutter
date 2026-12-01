from pathlib import Path
import subprocess,json,sys,time
import argparse,hashlib
root=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser(description='Run native full-pipeline scenarios in an explicitly selected emulator; build with run.py first.')
parser.add_argument('--device',required=True)
parser.add_argument('--profile',choices=['legacy','adaptive'],required=True)
parser.add_argument('--counts',nargs='+',type=int,default=[100,500,1000,5000,10000,20000])
args=parser.parse_args()
if not args.device.startswith('emulator-'):parser.error('An emulator serial is required; this runner never touches a physical user device')
if any(n<1 or n>20000 for n in args.counts):parser.error('Counts must be between1 and20000')
out=root/'docs/production-readiness/evidence/phase2';out.mkdir(parents=True,exist_ok=True)
adb=['/Users/christianguantiva/Library/Android/sdk/platform-tools/adb','-s',args.device]
for file in ['debug/app-debug.apk','androidTest/debug/app-debug-androidTest.apk']:
 subprocess.run([*adb,'install','-r','-t',str(root/'.tooling/android-scan-benchmark/project/app/build/outputs/apk'/file)],check=True)
profile=args.profile
counts=args.counts
for count in counts:
 for phase in ['all','restart']:
  name=f'pipeline-{profile}-{count}-{phase}'
  if (out/(name+'.json')).exists(): print('Already recorded '+name,flush=True);continue
  if phase=='restart':subprocess.run([*adb,'shell','am','force-stop','co.local.personas.speedbench'],check=True)
  command=[*adb,'shell','am','instrument','-w','-r','-e','class','co.local.personas.flutter.PipelineReadinessTest','-e','localBenchmark','true','-e','count',str(count),'-e','phase',phase,'-e','profile',profile,'co.local.personas.speedbench.test/androidx.test.runner.AndroidJUnitRunner']
  report=None;log=[]
  print('START '+name,flush=True)
  process=subprocess.Popen(command,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
  for line in process.stdout:
   log.append(line)
   if 'progress=' in line:
    row=json.loads(line.split('progress=',1)[1]);print(f"{name}: {row['scenario']} {row['photos']} photos {row['elapsedMs']:.1f}ms hits={row['timers'].get('cacheHits')} evictions={row['evictionsInScenario']}",flush=True)
   if 'metrics=' in line:report=json.loads(line.split('metrics=',1)[1])
  code=process.wait();(out/(name+'.log')).write_text(''.join(log))
  if code or report is None or 'OK (1 test)' not in ''.join(log):raise SystemExit('FAILED '+name)
  report['hostScope']='emulator under development-host load; not a physical-device performance promise'
  report['appApkSha256']=hashlib.sha256((root/'.tooling/android-scan-benchmark/project/app/build/outputs/apk/debug/app-debug.apk').read_bytes()).hexdigest()
  (out/(name+'.json')).write_text(json.dumps(report,indent=2)+'\n')
  print('PASS '+name,flush=True)
