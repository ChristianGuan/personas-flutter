#!/usr/bin/env python3
"""Validate the authorized internal Android candidate without publishing or printing secrets."""
import argparse,base64,hashlib,json,os,re,shutil,subprocess,tempfile,zipfile
from pathlib import Path
import xml.etree.ElementTree as ET
from check_android_pages import inspect

root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--aab',type=Path,default=root/'flutter_app/build/app/outputs/bundle/release/app-release.aab')
parser.add_argument('--out',type=Path,default=root/'.tooling/release-21')
args=parser.parse_args();aab=args.aab.resolve(strict=True);out=args.out.resolve();out.mkdir(parents=True,exist_ok=True)
java=Path('/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin')
if not (java/'java').is_file():java=Path(shutil.which('java')).parent
jar=root/'.tooling/release-checks/bundletool-all-1.18.3.jar'
sdk=Path(os.environ.get('ANDROID_HOME',str(Path.home()/'Library/Android/sdk')))
buildtools=sdk/'build-tools/36.0.0'
def run(command,log,env=None):
 r=subprocess.run(list(map(str,command)),capture_output=True,env=env)
 (out/log).write_bytes(r.stdout+r.stderr)
 if r.returncode:raise RuntimeError(log+' failed; local log retained without command-line passwords')
 return r.stdout
run([java/'java','-jar',jar,'validate','--bundle='+str(aab)],'validate.log')
config=run([java/'java','-jar',jar,'dump','config','--bundle='+str(aab)],'bundle-config.json')
manifest=run([java/'java','-jar',jar,'dump','manifest','--module=base','--bundle='+str(aab)],'manifest.xml')
ns='{http://schemas.android.com/apk/res/android}'
m=ET.fromstring(manifest)
assert m.attrib['package']=='co.local.personas'
assert m.get(ns+'versionCode')=='21' and m.get(ns+'versionName')=='1.0.0'
assert m.find('uses-sdk').get(ns+'targetSdkVersion')=='36'
app=m.find('application');assert app.get(ns+'debuggable')!='true' and app.get(ns+'testOnly')!='true'
assert app.get(ns+'allowBackup')=='false' and app.get(ns+'usesCleartextTraffic')!='true'
assert b'PAGE_ALIGNMENT_16K' in config
permissions=sorted(n.get(ns+'name') for n in m.findall('uses-permission'))
assert not {'android.permission.MANAGE_EXTERNAL_STORAGE','android.permission.READ_CONTACTS','android.permission.RECORD_AUDIO','android.permission.ACCESS_FINE_LOCATION','android.permission.READ_MEDIA_VIDEO'}.intersection(permissions)
verified=run([java/'jarsigner','-J-Duser.language=en','-verify',aab],'aab-signature.log')
assert b'jar verified.' in verified.lower()
aabSigner=run([java/'keytool','-printcert','-jarfile',aab,'-rfc'],'aab-signer.pem')
encoded=re.search(rb'-----BEGIN CERTIFICATE-----([A-Za-z0-9+/=\r\n]+)-----END CERTIFICATE-----',aabSigner).group(1)
assert hashlib.sha256(base64.b64decode(encoded)).hexdigest()=='c0e32c9d006af4c933853fb9fa70185a5057d4242389f9572db744b8f0e55780'
props={k.strip():v.strip() for line in (root/'flutter_app/android/key.properties').read_text().splitlines() if '=' in line and not line.startswith('#') for k,v in [line.split('=',1)]}
ks=(root/'flutter_app/android'/props['storeFile']).resolve()
with tempfile.TemporaryDirectory(prefix='halladin-candidate-sign-') as td:
 for name,key in [('store','storePassword'),('key','keyPassword')]:
  fd=os.open(str(Path(td)/name),os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600)
  with os.fdopen(fd,'w') as f:f.write(props[key])
 run([java/'java','-jar',jar,'build-apks','--bundle='+str(aab),'--output='+str(out/'internal.apks'),'--mode=universal','--overwrite','--ks='+str(ks),'--ks-key-alias='+props['keyAlias'],'--ks-pass=file:'+td+'/store','--key-pass=file:'+td+'/key'],'build-apks.log')
with zipfile.ZipFile(out/'internal.apks') as archive:(out/'halladin-1.0.0-21-internal.apk').write_bytes(archive.read('universal.apk'))
(out/'internal.apks').unlink();apk=out/'halladin-1.0.0-21-internal.apk'
certlog=run([buildtools/'apksigner','verify','--verbose','--print-certs',apk],'apk-signature.log').decode()
with tempfile.TemporaryDirectory(prefix='halladin-cert-') as td:
 passfile=Path(td)/'store';passfile.write_text(props['storePassword']);passfile.chmod(0o600)
 cert=run([java/'keytool','-exportcert','-keystore',ks,'-alias',props['keyAlias'],'-storepass:file',passfile],'certificate.der')
fingerprint=hashlib.sha256(cert).hexdigest()
assert fingerprint=='c0e32c9d006af4c933853fb9fa70185a5057d4242389f9572db744b8f0e55780'
assert fingerprint in certlog
run([buildtools/'zipalign','-c','-P','16','-v','4',apk],'zipalign.log')
pageReports=[]
for artifact in [aab,apk]:
 report=inspect(artifact);assert report['static_16kb_pass'];pageReports.append(report)
 (out/(artifact.suffix[1:]+'-pages.json')).write_text(json.dumps(report,indent=2)+'\n')
patterns=[rb'AKIA[A-Z0-9]{16}',rb'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----\s+[A-Za-z0-9+/=\r\n]{100,}-----END (?:RSA |EC |OPENSSH )?PRIVATE KEY-----']
with zipfile.ZipFile(aab) as archive:
 names=archive.namelist();abis=sorted({n.split('/')[2] for n in names if n.startswith('base/lib/') and n.endswith('.so')})
 assert 'arm64-v8a' in abis
 old=root/'.tooling/release-20/halladin-0.9.3-20.aab'
 if old.exists():
  with zipfile.ZipFile(old) as before:assert set(abis)=={n.split('/')[2] for n in before.namelist() if n.startswith('base/lib/') and n.endswith('.so')}
 assert not any(n.endswith(('.jks','.keystore','key.properties','/.env')) or '/qa-filter/' in n or '/readiness-corpus' in n for n in names)
 appbytes=archive.read('base/lib/arm64-v8a/libapp.so')
 assert b'https://halladin.cloud' in appbytes
 assert not any(s in appbytes for s in [b'QA_PRIVATE_PHOTO_ID',b'qa-ui',b'real Flutter UI and native pipeline',b'actual service/controller/SQLite'])
 for name in names:
  if name.endswith(('.so','.dex','.json','.properties','.xml')):
   data=archive.read(name)
   assert not any(re.search(pattern,data) for pattern in patterns),'Potential secret pattern in '+name
 models={}
 for name,expected in [('yunet.onnx','8f2383e4dd3cfbb4553ea8718107fc0423210dc964f9f4280604804ed2552fa4'),('sface.onnx','0ba9fbfa01b5270c96627c4ef784da859931e02f04419c829e83484087c34e79')]:
  actual=hashlib.sha256(archive.read('base/assets/models/'+name)).hexdigest();assert actual==expected;models[name]=actual
copy=out/'halladin-1.0.0-21-internal.aab'
if aab!=copy:shutil.copyfile(aab,copy)
report={'package':'co.local.personas','versionName':'1.0.0','versionCode':21,'targetSdk':36,'minSdk':m.find('uses-sdk').get(ns+'minSdkVersion'),'aabPath':str(copy),'aabBytes':copy.stat().st_size,'aabSha256':hashlib.sha256(copy.read_bytes()).hexdigest(),'apkPath':str(apk),'apkSha256':hashlib.sha256(apk.read_bytes()).hexdigest(),'certificateSha256':fingerprint,'matchesOriginalUploadCertificate':True,'abis':abis,'permissions':permissions,'models':models,'bundletoolValidate':True,'static16KB':True,'elf64Libraries':pageReports[0]['elf64_libraries'],'zipalign16KB':True,'productionHttpsOriginPresent':True,'debuggable':False,'backupDisabled':True,'qaFixturesAbsent':True,'knownSecretPatternsAbsent':True,'secretScanScope':'known patterns + source/config review; not a guarantee of absence of every possible secret','internalOnly':True,'productionApproved':False,'playVersionCodeConfirmation':'owner confirmed maximum20 and authorized21 on2026-11-30','uploadPerformed':False}
(out/'verification.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
