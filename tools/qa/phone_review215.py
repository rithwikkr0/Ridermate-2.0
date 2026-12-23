from pathlib import Path
import csv, json, re, shutil, hashlib
q=Path('docs/qa')
log=q/'refine212'
root=Path('C:/Users/rithw/OneDrive/Documents/Ridermate 2.0/RiderMate-Final-QA')
dest=root/'51530215'
dirs=[dest/(str(i).zfill(2)+'_'+s) for i,s in enumerate('Unused Final_APK Before_After_Screenshots Physical_Device_Testing UI_UX_Report Bug_Register Performance_Report SOS_Verification Test_Results Remaining_Work Release_Notes'.split())]
_,apk,shots,phone,ui,bugs,perf,sos,tests,left,rel=dirs
for d in dirs[1:]:d.mkdir(parents=True,exist_ok=True)
def write(p,s):p.write_text(s,encoding='utf8')
def txt(p):
 b=p.read_bytes()
 return b.decode('utf16' if b.startswith(b'\xff\xfe') else 'utf8',errors='replace')
def append(p,s):
 old=txt(p).split('## Build 51530213')[0] if p.exists() else '# '+p.stem
 write(p,old.rstrip()+'\n\n## Build 51530213\n\n'+s+'\n')
import pymupdf as fitz
from reportlab.pdfgen import canvas
from reportlab.lib.utils import simpleSplit
def pdf(target,heading,pages):
 c=canvas.Canvas(str(target),pagesize=(595,842))
 c.setTitle(heading)
 for i,(title,body,photos) in enumerate(pages,1):
  def label(x,y,text,size=11,weight=False,color='#162636'):
   c.setFillColor(color);c.setFont('Helvetica-Bold' if weight else 'Helvetica',size);c.drawString(x,y,text)
  c.setFillColor('#181c22');c.rect(0,773,595,69,fill=True,stroke=False)
  c.setFillColor('#ff7300');c.rect(38,793,4,24,fill=True,stroke=False)
  label(53,800,'RiderMate    /    '+heading,13,True,'#ffffff')
  label(457,800,'2.0.1    +   51530215',10,True,'#ffad66')
  label(38,721,title,22,True)
  y=686
  for par in body.split('\n\n'):
   for line in simpleSplit(par,'Helvetica',11,513):
    label(38,y,line);y-=16
   y-=14
  if photos:
   assert y>533
   for j,(caption,path) in enumerate(photos):
    x=50+j*258;label(x,524,caption,11,True)
    c.drawImage(str(path),x,73,215,430,preserveAspectRatio=True)
  else:assert y>62
  label(38,31,'ANDROID   /   LOCAL REVIEW',9,True);label(511,31,f'{i}  /  {len(pages)}',9,True)
  c.showPage()
 c.save()
def md(rows):return '\n'.join('| '+' | '.join(r)+' |' for r in [rows[0],['---']*len(rows[0]),*rows[1:]])
def doc(folder,n,title,body):write(folder/('RiderMate_'+n+'.md'),'# '+title+'\n\n'+body+'\n')

ev=phone/'Evidence';ev.mkdir(exist_ok=True)
dash=root/'08_QA_Dashboard'
def link(p):return '../'+p.relative_to(root).as_posix()
rows=[['ID','Screen','Observed result','Device','Build','Status','Evidence']]
def add(n,s,status='PASS'):
 p=log/('ph'+n+'.png') if '.' not in n else phone/n
 if p.parent==log:shutil.copy2(p,ev/p.name);p=ev/p.name
 assert p.exists()
 rows.append(['V-'+str(len(rows)),n,s,'V2437','51530215',status,link(p)])
for n,s in [('signer.txt','Existing and replacement APK signer match'),('installed.txt','Version upgraded from 51530206 with original installation time'),('Info','About confirms 2.0.1 build 51530215'),('Home','Cold start shows retained profile and last ride'),('Ride','Tapped Ride tab and reviewed last trip'),('Garage','Tapped Garage. Empty state retained'),('Profile','Tapped Profile and confirmed QA Rider'),('Return','Tapped Home and returned to dashboard'),('Warm','Home key and return to running task'),('Safety','Test mode enabled. Automatic channels off'),('Countdown','One tap started test countdown for QA Contact'),('History','Cancel returned home and history recorded cancellation'),('Restart','Cold restart following countdown force-stop'),('Recovered','Interrupted countdown with no automatic retry. Prior cancellation retained'),('Rides','Both original rides retained after restart, 137 m and 46 m'),('Check','Mock QA Contact retained after restart'),('GPS','Disabled GPS and denied permission accurately displayed'),('Bluetooth','Disconnected accessory state while Bluetooth off')]:add(n,s)
add('Notifications','App preferences visible. OS permission denied and delivery excluded','PARTIAL')
add('Garage','No pre-existing vehicle available to migrate','NO FIXTURE')
for n in ['206','Profile206','Contact206','Ride206','Contact','Cancelled','LockStart','Interrupt']:
 p=log/('ph'+n+'.png');shutil.copy2(p,ev/p.name)
locked=(log/'phLockResult.png').exists()
lock='Screen slept during TEST countdown and Android confirmed keyguard. RiderMate was force-stopped while asleep. '+('After unlock, history showed another interruption with no automatic retry.' if locked else 'Secure unlock required to inspect the newest history entry.')
shutil.copy2(phone/'lock.txt',ev/'lock.txt')
if locked:add('LockResult','Locked interruption recovered after unlock')
from PIL import Image
assert len({Image.open(log/('ph'+n+'.png')).convert('RGB').crop((0,6,360,743)).tobytes() for n in ['Replay','LockResult']})==1
for n,s in [('Replay','Second restart preserved exactly the same visible safety history'),('Guard','Test mode and disabled automatic channels retained across restarts'),('recreation.txt','Android WARM activity recreation in same process, 343 ms'),('BgEnd','Returned after background countdown to simulation with no attempts'),('BgHistory','Closed simulation and verified Marked safe plus three unattempted channels')]:add(n,s)
for n in ['Recreate','BgStart','Unlock','SleepStart','Mock']:
 shutil.copy2(log/('ph'+n+'.png'),ev/('ph'+n+'.png'))
bg='Backgrounded during countdown for eight seconds. On return the app showed simulation only. All three channels reported Not attempted. Closed the simulation and verified the saved Marked safe entry.'
expiry='Android recorded sleep and a locked screen beyond the deadline. The same process returned after unlock. The 09:42:42 UTC simulation showed no attempts on any channel. After closing, two marked-safe records were visible at 15:12 local time. They correspond to separate tests 37 seconds apart. A 952 ms cold restart preserved both without replay.'
defect=['RM-36','P2','Garage','Add vehicle dialog hides invalid year and odometer feedback on V2437','Show validation inside the dialog. Repeat blank year and odometer test.','OPEN']
for n,s in [('SleepResult','Same process after locked expiry. Simulation only and no attempted channels'),('SleepHistory','Marked safe added a second entry with no attempted channels'),('SleepReplay','Cold restart preserved both visible simulations without duplication'),('Catalogue','Local Royal Enfield selection populated Classic 350'),('GarageCancel','Cancelling returned to empty Garage without persisting a vehicle'),('SafetyFinal','Test mode and all automatic channels off as configured'.replace('Test mode and','Test mode on and'))]:add(n,s)
add('GarageValidation',defect[3],'FAIL')
Image.open(log/'phOriginalRide.png').crop((0,380,360,520)).save(log/'phRideMetrics.png')
add('RideMetrics','Reopened original 137 m ride. 29 seconds at 16.9 km/h')
for n in ['sleepExpiry.txt','afterSleep.txt','resumeSleep.txt','postExpiryRestart.txt','closedState.txt']:shutil.copy2(phone/n,ev/n)
assert len({Image.open(log/('ph'+n+'.png')).convert('RGB').crop((0,6,360,743)).tobytes() for n in ['SleepHistory','SleepReplay']})==1
count=sum(r[5]=='PASS' for r in rows)
intro=f'V2437 Android 16, API 36, arm64, 1080 x 2408. Build 51530215 upgraded 51530206 in place with matching signer and unchanged first installation time. No uninstall or data clearing. {count} physical checks passed. One failed validation feedback check, one partial notification check and one missing vehicle fixture. The earlier emulator results remain separate.'
persistence='QA Rider, QA Contact and both saved trips survived the upgrade. The 137 m / 29 s and 46 m / 2 min 11 s entries remained after restart. Garage had no vehicle before or after. Migration of an existing vehicle remains unverified.'
safe='The only contact was a mock QA entry. Test mode was on, no primary contact selected, automatic SMS, WhatsApp and direct call disabled. Android denied SMS and call permissions. Cancellation returned Home and persisted. A second countdown was force-stopped at four seconds. History indicated interruption without retry. No messages or calls were sent.'
perftext='Android reported 824 ms cold activity start after upgrade, 215 ms hot task return and 593 ms cold restart. These are single observations. Android WARM restart in the same process took 343 ms. Cold launch after unlock took 1178 ms. A further restart took 732 ms. Process PSS reached 199904 KiB. Gfxinfo reported one janky frame among only five samples, insufficient to assess sustained performance.'
pending='GPS and Bluetooth were off. Location and notification access were denied. The GPS panel and disconnected accessory state matched. Notification switches represent preferences only. Airplane mode remained off. No connectivity or permission changes. Live delivery, GPS field track, BLE board, extended battery, impact fixtures, notification receipt and lock-screen notification privacy remain unverified. Supervised demo only. Hold beta and production.'

def pair(x,y):return [(n,ev/('ph'+n+'.png')) for n in [x,y]]
pages=[('In-place upgrade',intro,pair('206','Home')),('Retained ride history',persistence,pair('Ride206','Rides')),('Mock contact and SOS',safe,pair('Countdown','History')),('Interrupted activation','The images show the earlier unlocked interruption and recovery. '+lock,pair('Interrupt','Recovered')),('Device limits',pending,pair('GPS','Bluetooth')),('Launch and memory',perftext,pair('Info','Profile'))]
lock+=' Visible history remained identical after a second restart.'
pages.extend([('Locked interruption',lock,pair('LockStart','LockResult')),('Background expiry',bg,pair('BgEnd','BgHistory')),('Screen-off expiry',expiry,pair('SleepStart','SleepResult'))])
pages.extend([('History after restart','The background and locked tests both ran at 15:12. The minute-only display makes their entries look alike. The visible history below the status bar matched after restart.',pair('SleepHistory','SleepReplay')),('Garage validation','RM-36 is open. Save correctly blocked the incomplete vehicle. The validation message appeared behind the dialog with no readable explanation. Cancel restored the empty Garage. No real vehicle was available for migration testing.',pair('GarageValidation','GarageCancel'))])
pdf(phone/'RiderMate_Physical_Test_Report.pdf','V2437 physical QA',pages)
doc(phone,'Physical_Results','V2437 results',md(rows))
dashfile=dash/'results.js'
data=json.loads(txt(dashfile).strip().removeprefix('const data=').rstrip(';'))
data['summary']['Phone passes']=count
data['summary']['Emulator steps']=data['summary'].pop('Runtime steps',32)
data['scope']=intro+' '+pending
data['tables']['Physical']=rows
data['tables']['Defects']=[r for r in data['tables']['Defects'] if r[0]!='RM-36']+[defect]
data['summary']['Phone failures']=1
data['photos']=sorted(set(data['photos']+[link(p) for p in ev.glob('*.png')]))
write(dashfile,'const data='+json.dumps(data)+';')
book=tests/'workbooks.json'
wb=json.loads(txt(book));wb['05_Bug_Register/RiderMate_Bug_Register.xlsx']['Defects']=data['tables']['Defects'];wb['08_Test_Results/RiderMate_Test_Results.xlsx']['Physical']=rows;write(book,json.dumps(wb))
f=tests/'RiderMate_Final_QA_Report.pdf'
base=log/'prephone215.pdf'
if not base.exists():shutil.copy2(f,base)
p=fitz.open(base)
for page in p:
 for term,repl in [('No connected phone was available.','V2437 results follow.')] :
  for rect in page.search_for(term):
   page.add_redact_annot(rect,text=repl,fontsize=9)
 page.apply_redactions()
 if 'Performance and hardware' in page.get_text():
  matches=page.search_for('No USB Android')
  if matches:
   y=matches[0].y0
   page.add_redact_annot(fitz.Rect(32,y-1,565,790));page.apply_redactions()
   assert page.insert_textbox(fitz.Rect(38,y,555,790),intro+'\n\n'+perftext,fontsize=10)>0
p.insert_pdf(fitz.open(phone/'RiderMate_Physical_Test_Report.pdf'))
p.save(f,garbage=4,deflate=True);p.close()
def update(path,body):
 head='## V2437 physical follow-up, 23 December 2026'
 write(path,txt(path).split(head)[0].rstrip()+'\n\n'+head+'\n\n'+body+'\n')
write(bugs/'RiderMate_Bug_Register.md','# Defect disposition\n\n'+md(data['tables']['Defects'])+'\n')
full='\n\n'.join([intro,persistence,safe,lock,bg,expiry,perftext,pending,'RM-36 OPEN. '+defect[3]+'. '+defect[4],'Evidence at '+str(phone)+'. Next verify remaining field and hardware cases with an authorized operator.'])
for n in ['FINAL_SESSION_HANDOFF','FINAL_REFINEMENT_TRACKER','PHYSICAL_DEVICE_RESULTS','SESSION_HANDOFF','MASTER_TEST_TRACKER','FEATURE_STATUS','BUG_REGISTER']:update(q/(n+'.md'),full)
for path,body in [(perf/'RiderMate_Performance_Report.md',perftext),(sos/'RiderMate_SOS_Status.md',safe+'\n\n'+lock+'\n\n'+bg+'\n\n'+expiry),(left/'RiderMate_Remaining_Work.md',full),(rel/'RiderMate_Release_Notes.md',intro+'\n\n'+pending),(rel/'RiderMate_Release_Verification.md',intro),(phone/'RiderMate_Physical_Test_Checklist.md',full)]:
 update(path,body)
 write(path,txt(path).replace('No connected phone was available.','Physical results follow.').replace('No USB Android target was listed by ADB or Flutter during this run.','During the earlier emulator phase no USB device was listed.').replace('Physical passes are zero.','Physical follow-up below supersedes this baseline.'))
check=phone/'RiderMate_Physical_Test_Checklist.md'
write(check,'\n'.join((l.rsplit('|',2)[0]+'| Mock interruption and locked expiry passed. Offline isolation and lock-screen privacy unverified |') if l.startswith('| EXT-13 ') else l for l in txt(check).splitlines())+'\n')
p=fitz.open(f)
for i in [6,17,18,19]:p[i].get_pixmap(matrix=fitz.Matrix(.5,.5)).save(log/f'phoneProof{i}.png')
print(count,len(p),[i for i,page in enumerate(p) if 'No connected phone' in page.get_text() or 'Physical passes are zero' in page.get_text()])

