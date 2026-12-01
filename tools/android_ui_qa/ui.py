import subprocess,xml.etree.ElementTree as E,re,time
from pathlib import Path
class UI:
 def __init__(self,serial):
  assert serial.startswith('emulator-');self.adb=['/Users/christianguantiva/Library/Android/sdk/platform-tools/adb','-s',serial]
 def run(self,*args):return subprocess.check_output([*self.adb,*map(str,args)],timeout=40)
 def dump(self):
  self.run('shell','rm','-f','/sdcard/halladin-qa-ui.xml')
  self.run('shell','uiautomator','dump','/sdcard/halladin-qa-ui.xml')
  return E.fromstring(self.run('exec-out','cat','/sdcard/halladin-qa-ui.xml'))
 def texts(self):return [n.get('text') or n.get('content-desc') for n in self.dump().iter('node') if n.get('text') or n.get('content-desc')]
 def tap(self,label):
  nodes=[n for n in self.dump().iter('node') if n.get('text')==label or n.get('content-desc')==label]
  if len(nodes)>1:
   clickable=[n for n in nodes if n.get('clickable')=='true']
   if len(clickable)==1:nodes=clickable
  if len(nodes)!=1:raise ValueError(f'Expected one visible control {label}, found{len(nodes)}')
  x1,y1,x2,y2=map(int,re.findall(r'\d+',nodes[0].get('bounds')));self.run('shell','input','tap',(x1+x2)//2,(y1+y2)//2)
 def screenshot(self,path):Path(path).write_bytes(self.run('exec-out','screencap','-p'))
