#!/usr/bin/env python3
"""Real PhotoStore tests in an exclusively created simulator; never touches existing devices."""
from pathlib import Path
import subprocess,json,time,shutil,plistlib,tempfile
root=Path(__file__).resolve().parents[2];out=root/'.tooling/photokit-qa';out.mkdir(parents=True,exist_ok=True)
app=out/'PhotoKitQA.app';app.mkdir(exist_ok=True)
def run(args,**kw):return subprocess.check_output(list(map(str,args)),text=True,timeout=120,**kw).strip()
sdk=run(['xcrun','--sdk','iphonesimulator','--show-sdk-path'])
subprocess.run(['xcrun','swiftc','-swift-version','5','-parse-as-library','-sdk',sdk,'-target','arm64-apple-ios15.0-simulator',str(root/'flutter_app/ios/Runner/PhotoStore.swift'),str(root/'flutter_app/ios/Runner/PhotoPreparation.swift'),str(Path(__file__).parent/'PhotoKitProbe.swift'),'-o',str(app/'PhotoKitQA')],check=True)
with (app/'Info.plist').open('wb') as f:plistlib.dump({'CFBundleIdentifier':'co.local.personas.qa.photokit','CFBundleName':'PhotoKitQA','CFBundleExecutable':'PhotoKitQA','CFBundlePackageType':'APPL','CFBundleVersion':'1','CFBundleShortVersionString':'1','MinimumOSVersion':'15.0','NSPhotoLibraryUsageDescription':'Synthetic isolated PhotoKit QA','NSPhotoLibraryAddUsageDescription':'Synthetic isolated PhotoKit QA','UILaunchScreen':{},'UIApplicationSceneManifest':{'UIApplicationSupportsMultipleScenes':False,'UISceneConfigurations':{'UIWindowSceneSessionRoleApplication':[{'UISceneConfigurationName':'QA'}]}}},f)
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
runtimes=json.loads(run(['xcrun','simctl','list','runtimes','--json']))['runtimes']
runtime=next(r['identifier'] for r in runtimes if r.get('isAvailable') and r['identifier'].startswith('com.apple.CoreSimulator.SimRuntime.iOS-'))
device=run(['xcrun','simctl','create','Halladin-PhotoKit-QA','com.apple.CoreSimulator.SimDeviceType.iPhone-17e',runtime])
print('Created isolated simulator '+device,flush=True)
try:
 run(['xcrun','simctl','boot',device]);subprocess.run(['xcrun','simctl','bootstatus',device,'-b'],check=True)
 run(['xcrun','simctl','install',device,app]);run(['xcrun','simctl','privacy',device,'grant','photos','co.local.personas.qa.photokit'])
 evidence=root/'docs/production-readiness/evidence/phase2';evidence.mkdir(parents=True,exist_ok=True)
 for phase in ['full','denied']:
  if phase=='denied':
   subprocess.run(['xcrun','simctl','terminate',device,'co.local.personas.qa.photokit'],capture_output=True)
   run(['xcrun','simctl','privacy',device,'revoke','photos','co.local.personas.qa.photokit'])
  run(['xcrun','simctl','launch',device,'co.local.personas.qa.photokit',*(['--denied'] if phase=='denied' else [])])
  data=Path(run(['xcrun','simctl','get_app_container',device,'co.local.personas.qa.photokit','data']))/'Documents'/f'photokit-{phase}.json'
  deadline=time.time()+90
  while not data.exists() and time.time()<deadline:time.sleep(0.5)
  if not data.exists():
   stage=data.parent/'stage.txt'
   if stage.exists():print('Last stage: '+stage.read_text(),flush=True)
   image=Path('/private/tmp')/('halladin-photokit-'+device+'.png')
   result=subprocess.run(['xcrun','simctl','io',device,'screenshot',str(image)],capture_output=True,text=True)
   if image.exists():shutil.copyfile(image,out/'timeout.png')
   print(result.stderr,flush=True)
   raise RuntimeError('PhotoKit probe timed out before producing a report')
  report=json.loads(data.read_text());(evidence/data.name).write_text(json.dumps(report,indent=2)+'\n')
  if not report['passed']:raise RuntimeError(report.get('error','PhotoKit failure'))
  print('PASS PhotoKit '+phase,flush=True)
finally:
 subprocess.run(['xcrun','simctl','shutdown',device],capture_output=True)
 subprocess.run(['xcrun','simctl','delete',device],capture_output=True)
