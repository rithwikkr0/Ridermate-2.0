"""Offline, read-only route capture against one emulator. No button presses."""
from pathlib import Path
import re, subprocess, sys, time, json
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[2]
serial='emulator-5562'
package='com.ridermate.ridermate'
def adb(*args):
 return subprocess.check_output(['adb','-s',serial,*args],timeout=30)
def shell(*args):return adb('shell',*args).decode().strip()
assert shell('getprop','ro.kernel.qemu')=='1'
assert shell('settings','get','global','airplane_mode_on')=='1'
folder=root/'docs/qa/screenshots'/sys.argv[1]
folder.mkdir(exist_ok=True,parents=True)
router=(root/'flutter/lib/core/router/app_router.dart').read_text(encoding='utf8')
names=dict(re.findall(r"static const (\w+)\s*=\s*'([^']+)'",router))
routes=[]
parent=''
for key,raw in re.findall(r"path:\s*(?:AppRoutes\.(\w+)|'([^']+)')",router):
 if key:parent=names[key]
 route=parent if key else raw if raw.startswith('/') else parent+'/'+raw
 if route in ['/weather-status','/assistant','/ride','/garage']:parent=route
 if route in routes or route.startswith('/journal/') or route in ['/sos/countdown','/safety/sos','/coach/listening','/memories/voice','/rides/live','/nav/live','/sos/contacts','/sos/tracking']:continue
 routes.append(route)
routes.remove('/')
routes.append('/')
if len(sys.argv)>2:routes=sys.argv[2:]
elif sys.argv[1] in ('after','release213','release215'):
 routes=[r for r in routes if r not in ['/stats','/stats/hub','/stats/trends','/stats/records','/coach/post-ride','/coach/insights','/coach/hub','/profile/safety-points','/rides/story','/rides/export','/rides/calendar','/rides/hud','/home/weather','/coach','/coach/pre-ride','/social','/social/challenges','/social/leaderboard','/social/chat','/social/friend','/social/create','/social/saved','/achievements','/achievements/goals','/profile/garage','/profile/friends','/home/notifications','/safety/tracking','/sos/contacts']]
 routes=list(dict.fromkeys(routes))
for i,route in enumerate(routes):
 name=route[1:].replace('/','-') or 'splash'
 shell('am','start','-a','android.intent.action.VIEW','-d','ridermate://qa'+route,'-n',package+'/.MainActivity')
 time.sleep(1.25 if name!='splash' else .35)
 focus=shell('dumpsys','window','displays','|','grep','mCurrentFocus')
 if package not in focus:
  print('Blocked',name,flush=True)
  if 'permissioncontroller' in focus:shell('input','keyevent','4')
  continue
 data=adb('exec-out','screencap','-p')
 if data.startswith(b'\x89PNG'):
  (folder/(name+'.png')).write_bytes(data)
  print(i,name,flush=True)
