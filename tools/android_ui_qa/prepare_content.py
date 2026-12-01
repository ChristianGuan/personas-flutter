"""Create only synthetic QA MediaStore entries and seed the isolated profile probe."""
import argparse,json,re,subprocess,uuid,hashlib,os
from pathlib import Path
p=argparse.ArgumentParser(description=__doc__);p.add_argument('--device',required=True);p.add_argument('--fixture',required=True,type=Path);args=p.parse_args()
if not args.device.startswith('emulator-'):p.error('Only an explicitly selected emulator is allowed')
sdk=Path(os.environ.get('ANDROID_HOME',str(Path.home()/'Library/Android/sdk')));a=[str(sdk/'platform-tools/adb'),'-s',args.device]
pkg='co.local.personas.qa.ui';folder='/data/user/0/'+pkg+'/cache/qa-ui/'
def run(*values,data=None):return subprocess.run([*a,*map(str,values)],input=data,capture_output=True,check=True).stdout
run('shell','am','force-stop',pkg)
run('shell','su','0','mkdir','-p',folder)
for name in ['ready','initialized','command','mode','scan-1.json']:run('shell','su','0','rm','-f',folder+name)
fixture=args.fixture.read_bytes();uris=[]
for i in range(3):
 name='halladin-phase2-'+uuid.uuid4().hex+'.png'
 out=run('shell','content','insert','--uri','content://media/external/images/media','--bind','_display_name:s:'+name,'--bind','mime_type:s:image/png','--bind','relative_path:s:Pictures/HalladinPhase2').decode()
 match=re.search(r'content://media/[^\s]+',out)
 if match:uri=match.group(0)
 else:
  row=run('shell','content','query','--uri','content://media/external/images/media','--projection','_id','--where',"\"_display_name='"+name+"'\"").decode()
  found=re.search(r'_id=(\d+)',row)
  if not found:raise RuntimeError('QA MediaStore insertion could not be verified')
  uri='content://media/external/images/media/'+found.group(1)
 run('shell','content','write','--uri',uri,data=fixture);uris.append(uri)
for name,data in [('reference.png',fixture),('reference2.png',fixture),('count',b'3'),('ids.json',json.dumps(uris).encode())]:run('shell','su','0','tee',folder+name,data=data)
uid=run('shell','su','0','stat','-c','%u','/data/user/0/'+pkg).decode().strip();assert uid.isdigit()
run('shell','su','0','chown','-R',uid+':'+uid,folder);run('shell','su','0','restorecon','-RF',folder)
run('shell','pm','grant',pkg,'android.permission.READ_MEDIA_IMAGES');run('shell','su','0','touch',folder+'ready')
run('shell','am','start','-n',pkg+'/co.local.personas.flutter.MainActivity')
root=Path(__file__).resolve().parents[2];out=root/'.tooling'/('ui-content-'+args.device+'.json');out.write_text(json.dumps({'device':args.device,'uris':uris,'fixtureSha256':hashlib.sha256(fixture).hexdigest()},indent=2)+'\n')
print('Created3synthetic MediaStore images; cleanup URIs recorded only in '+str(out))
