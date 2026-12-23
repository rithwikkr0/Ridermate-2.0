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
 old=txt(p).split('## Build 51530215')[0] if p.exists() else '# '+p.stem
 write(p,old.rstrip()+'\n\n## Build 51530215\n\n'+s+'\n')
from reportlab.pdfgen import canvas
from reportlab.lib.utils import simpleSplit
automated=[['Test ID','Module','Test description','Device','Build','Status','Evidence']]
layouts=[['Screen','Device','Scale','Theme','Status']]
suites={};items={}
def link(p):return '../'+p.relative_to(root).as_posix()
for l in txt(log/'215.jsonl').splitlines():
 if not l.startswith('{'):continue
 e=json.loads(l)
 if e['type']=='suite':suites[e['suite']['id']]=Path(e['suite']['path']).stem
 if e['type']=='testStart':items[e['test']['id']]=e['test']
 if e['type']=='testDone' and not e.get('hidden') and not e.get('skipped'):
  t=items[e['testID']];n=t['name'];assert e['result']=='success'
  automated.append(['FL-'+str(e['testID']),suites[t['suiteID']],n,'Flutter VM','51530215','PASS',link(tests/'logs/215.jsonl')])
  m=re.search(r'Home . navigation (\S+) scale (\S+) light (\w+)',n)
  if m:layouts.append(['Home',m[1],m[2],'Light' if m[3]=='true' else 'Dark','PASS'])
assert e.get('success')
nf=len(automated)-1
for i,(s,t) in enumerate(re.findall(r'tests/(\S+?)\.py::(\S+) +PASSED',txt(log/'backend-final.log')),1):
 automated.append(['BE-'+str(i),s,t,'Local pytest','51530215','PASS',link(tests/'logs/backend-final.log')])
nb=len(automated)-1-nf
print('Tests',nf,nb,len(layouts)-1)
assert nf==326 and nb==23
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
def table(p):return [[a.strip() for a in l.strip('|').split('|')] for l in txt(p).splitlines() if l.startswith('|') and '---' not in l]
defects=table(q/'BUG_REGISTER.md')
defects=[defects[0]]+list({r[0]:r for r in defects[1:] if r[0].startswith('RM-')}.values())
for r in defects:
 if r[0]=='RM-002':r[4:]=['Cancel, retry and exception covered by release_recovery_test. Native chooser unverified.','PROVIDER TEST PENDING']
 if r[0]=='RM-015':r[4:]=['Token validation, account matching and unconfigured providers tested. Staging required.','PROVIDER TEST PENDING']
 if r[0]=='RM-017':r[4:]=['Cold-start recovery and no automatic replay. Carrier and physical process death unverified.','PHYSICAL TEST PENDING']
for i,(area,finding,fix) in enumerate([
 ('Authentication','A preset local login could create a demo user','Removed embedded shortcut and automatic provisioning.'),
 ('Account recovery','Unconfigured verification and password reset returned success','Fail closed with unavailable state.'),
 ('Registration','Three Google entry points and a trailing empty divider','Consolidated to one control.'),
 ('Login','Google label exceeded compact button bounds','Shortened label and removed duplicate padding.'),
 ('Ride','Empty Ride page showed two history entries','Retained one empty history action.'),
 ('SOS history','Interrupted countdown label mismatched history check','Aligned stored and displayed status. Repeated SQLite recovery is idempotent.')],24):
 defects.append(['RM-'+str(i),'P1' if i in [24,25,29] else 'P2',area,finding,fix,'FIXED AND RETESTED'])
inventory=json.loads(txt(q/'inventory.json'))
features=table(q/'RiderMate_Feature_Decisions.md')
for i,r in enumerate(features):r.append('Status' if i==0 else 'STATICALLY REVIEWED')
controls=list(csv.reader(txt(q/'CONTROLS.csv').lstrip('\ufeff').splitlines()))
def docrow(name,text,status='EMULATOR VERIFIED'):
 interactions.append(['AVD-'+str(len(interactions)),name,text,'API 36','51530'+name[-3:],status,link(shots/('review213' if name.endswith('213') else 'review214' if name.endswith('214') else 'after')/(name+'.png'))])
interactions=[['ID','Screen','Observed result','Device','Build','Status','Evidence']]
for k,s in [('count213','Tap Home SOS opens the test countdown for QQ'),('cancel-history213','Cancel stops the timer and appears in history'),('live213','Start solo tracking with emulator location fixes'),('pause213','Pause freezes the ride'),('resume213','Resume receives further GPS samples'),('end213','End opens a confirmation'),('summary213','Confirm End saves 90 m and 18 seconds'),('record213','View saved record reports local storage'),('reopened213','Select history item after force-stop and reopen measured trip')]:docrow(k,s)
changes="""The four tabs remain Home, Ride, Garage and Profile. Home now leads with the selected vehicle or a garage action and an original line drawing. Ride groups planning, group tools and recorded metrics. The profile includes the rider identity and grouped settings. Safety setup is separated from the single Home SOS trigger. Primary actions use solid fills and expandable labels. Sign-in and onboarding explain what the app can do. A local demo login, two redundant Google controls and unsupported reset and verification success paths were removed."""
auth="""Google cancellation and retry preserve an existing account in controller tests. Chooser exceptions do not create a session. The client requires a server ID, an HTTPS origin, an ID token and a successful matching backend identity before local Google sign-in. Backend fixtures reject unverified email, expiration, network failure and wrong audience. These are isolated verifier tests. An actual account chooser, OAuth client registration, issuer validation against live keys and staging connectivity remain unverified. Unconfigured OTP and password reset return failure. Existing account rows have not been deleted."""
emergency="""One tap starts the configured countdown. The app snapshots contacts and uses a location when available. Enabled SMS attempts precede WhatsApp submission and a primary call attempt. Channel deadlines are 1100, 1900 and 1100 ms respectively. They limit waiting for submission. Carrier delivery and answered calls are separate, unverified outcomes.

An offline emulator with a synthetic QQ contact and denied SMS and call permissions was stopped during a test countdown on 212. Build 213 identified it as interrupted at startup. A completed test remained separate. A second test was cancelled and its own history entry was recorded. An earlier 211 stop was too late and is excluded from the interruption result.

Cold start reconciles incomplete records in a SQLite transaction before creating controllers. In-flight attempts become uncertain. It never resends them. SQLite fixtures exercised countdown, SMS, WhatsApp, call, before-call and terminal states twice. A failed or unfinished first write can still leave no recoverable record. No foreground service was added to restart messages. Real OS termination during carrier or provider activity remains unverified."""
provider="""Use staging only. Register the Android package and release certificate with OAuth, configure GOOGLE_CLIENT_ID on the backend and the matching server client ID in the app. Set SOS_API_ORIGIN to the authorized HTTPS host. Apply the existing provider migration. Configure approved WhatsApp templates, business sender, managed token, signed webhook and explicit contact consent. See SOS_WHATSAPP_SETUP.md. No live account, messaging, call, publication or infrastructure changes were made."""
physical="""No USB Android target was listed by ADB or Flutter during this run. The only Android runtime used was emulator-5562, API 36 x86_64. Physical passes are zero. No phone app, data, permissions, connectivity, Bluetooth or accessibility preferences were changed.

When the V2437 is connected and authorized, confirm its actual serial, version, certificate, OS and radio settings. Capture a baseline of app-only screens. Install with adb -s SERIAL install -r using the matching signed APK. If signing differs, stop and retain data. Confirm profile, vehicle, contacts and rides before and after restart. Test screen lock, GPS and permission recovery with SOS in TEST. Live communication requires separate authorization and a consenting contact."""
performance="""After the upgrade Android reported 9015 ms for a cold activity start under concurrent testing. The later force-stop restart took 2058 ms. The app process showed 103191 KiB PSS after history reopened. Gfxinfo sampled only two frames and marked one janky. This cannot establish sustained Flutter frame rate or performance improvements. Android System UI briefly stopped responding while preparing 211 under concurrent build load. The 213 app PID log contained debugger and ashmem messages. No fatal exception was observed in that sample."""
scope="""The source scan found 83 screen files and 444 callback declarations. The compact release sweep uses explicit intents on a 320 x 640 emulator. Opened routes, observed controls and automated tests are separate measures. The 72 Home configurations cover nine sizes, four scales and both themes. The geometry golden uses the Flutter test font. Story, community and other hidden prototype branches remain outside release coverage."""
remaining="""Do not use this candidate for emergency reliance. Pending work includes native Google chooser cancellation, staging OAuth and WhatsApp setup, real SIM and dual-SIM behavior, lifecycle interruption on a phone, hardware BLE and impact tests, field GPS, notifications, lock-screen and battery tests. Test-only sequencing does not establish live delivery. The local-to-cloud sync suite uses a mock API. Live outage recovery has not been verified.

Some secondary screens still use fixed dark surfaces or compact labels. Full TalkBack, keyboard, landscape, long-list, every control and all route parameter states remain incomplete. A route opening is not proof of a working integration. Keep the faculty demonstration on the verified local paths. Beta and production remain on hold."""

for i,(area,finding,fix,state) in enumerate([
 ('Memories','Invented collection totals','Use saved data and apply the selected filter','EMULATOR VERIFIED'),
 ('Permissions','Settings link returned to internal settings','Open Android application info','EMULATOR VERIFIED'),
 ('Notifications','Unsupported preferences looked operational','Clarified preferences and scope','VISUAL REVIEW ONLY'),
 ('Garage','Service interval displayed without a record','Wait for a saved service before estimating','EMULATOR VERIFIED'),
 ('Garage','Vehicle edits could lose dependent records or affect another owner','Transactional owner checks, primary updates and service regression tests','AUTOMATED PASS'),
 ('Garage','Dark surfaces persist in light mode and compact tabs require scrolling','Review remaining dark widgets and small service metadata','OPEN')],30):
 defects.append(['RM-'+str(i),'P1' if i==34 else 'P2',area,finding,fix,state])
for name,result in [('filter214','With rides selects the Rides filter'),('app-settings214','Permissions opens application information'),('back214','Back returns to RiderMate'),('light-home214','Switch to light mode'),('restored214','Restore dark mode'),('home215','Upgrade retained vehicle and ride offline'),('count215','Tap SOS in test mode for QQ'),('cancel215','Cancel returns home beyond the deadline'),('check215','History confirms new cancellation'),('form215','Open service form'),('empty215','Blank cost rejected'),('cost215','Correct cost to INR 450'),('saved215','Save computes next service'),('restart215','Force-stop and launch offline retains service date'),('service215','Open service tab and confirm INR 450 at 1280 km'),('reopen215','Reopen ride after upgrade and restart')]:docrow(name,result)
for n,s in [('live','Start solo with injected GPS'),('pause','Pause at 47 m'),('resume','Resume tracking'),('end','Request ride end'),('summary','Save 94 m over 14 seconds'),('records','Restart and open two local rides'),('again','Select and check 94 m trip after restart')]:docrow(n+'215',s)
for folder in ['before','after','review213','review214']:
 (shots/folder).mkdir(exist_ok=True)
shutil.copytree(root/'02_UI_Before_After/after',shots/'before',dirs_exist_ok=True)
shutil.copytree(root/'51530213/04_UI_UX_Report',ui,dirs_exist_ok=True)
for n in ['213','214','215']:
 for p in log.glob('*'+n+'.png'):shutil.copy2(p,shots/('after' if n=='215' else 'review'+n)/p.name)
for r in interactions[1:]:assert (root/'08_QA_Dashboard'/r[-1]).exists(),r
print([(len(t),set(map(len,t))) for t in [defects,features,controls,interactions]])
write(tests/'workbooks.json',json.dumps({'08_Test_Results/RiderMate_Test_Results.xlsx':{'Tests':automated,'Emulator':interactions,'Responsive':layouts},'05_Bug_Register/RiderMate_Bug_Register.xlsx':{'Defects':defects},'04_UI_UX_Report/RiderMate_Feature_Status.xlsx':{'Features':features,'Controls':controls}}))

shutil.copytree(q/'screenshots/release215',shots/'after',dirs_exist_ok=True)
shutil.copytree(root/'09_Physical_Test_Pending',phone,dirs_exist_ok=True)
for p in [q/'SOS_WHATSAPP_SETUP.md',q/'SOS_ANDROID_PERMISSIONS.md']:
 if p.exists():shutil.copy2(p,sos/p.name)
(tests/'logs').mkdir(exist_ok=True)
for p in log.iterdir():
 if p.suffix in ['.txt','.log','.jsonl'] and ('215' in p.name or p.name=='backend-final.log' or p.name in ['launch213.txt','restart213.txt','meminfo213.txt','gfxinfo213.txt']):shutil.copy2(p,tests/'logs'/p.name)
performance='Build 215 took 7235 ms for the first cold activity launch after upgrade and 2043 ms on the subsequent force-stop launch. PSS was 102102 KiB. Android marked both of two sampled frames janky. This is insufficient for frame pacing claims. No fatal error appeared in the sampled app PID log. These are emulator observations only.\n\nBuild 213 baseline follows. '+performance
verification="""The APK passed apksigner verification and aapt reported com.ridermate.ridermate, version 2.0.1 (51530215), arm64-v8a, armeabi-v7a and x86_64. The release APK upgraded the emulator in place. The App Bundle was repacked with the manifest first for JAR stream verification. All 637 entries matched the original uncompressed bytes. Jarsigner verified the signature with self-signed trust chain, missing timestamp and POSIX metadata warnings. Both certificates match the previous signer. Play distribution was not tested.

The binary was built before removing one unused flutter_animate import in garage_dashboard_screen.dart. Static analysis after cleanup was clean. No behavior changed in this cleanup. The initial analyzer warning and rerun are retained in logs.

"""+txt(apk/'SHA256SUMS.txt')
scope+=' Reviewed 53 captures on build 215. Three planning routes showed one screen and the splash was transitional. This leaves 50 distinct views, plus live tracking and the SOS countdown. The interaction ledger records '+str(len(interactions)-1)+' observed steps across builds 213 to 215.'
summary='Supervised local faculty demo only. Public beta and production remain blocked. 326 Flutter tests and 23 backend tests passed, including the Home responsive matrix, a golden check, SQLite recovery and account isolation. No connected phone was available.\n\n'+scope
garage='An offline upgrade preserved the 2024 Classic 350 and the earlier 90 m trip. Missing service cost was rejected. Saving INR 450 at 1280 km calculated the next interval. The service record and ride survived a force-stop and restart. Vehicle updates and primary selection now use owner checks. The service row still shows a trailing separator when workshop is blank.'
emergency+='\n\nBuild 215 repeated cancellation offline and the new CANCELLED entry appeared alongside the previous interruption. SMS and CALL_PHONE were denied. No alerts were sent.'

trip='GPS fixes were simulated. The rider paused and resumed at 47 m. End confirmation showed 90 m while tracking continued. The saved trip measured 94 m over 14 seconds at 24.3 km/h. The same values appeared after restart. Offline tiles were unavailable and maximum speed was not recorded. The recording includes a force-stop and an explicit history intent.'
a=shots/'after'
def pair(x,y):return [(x,a/(x+'.png')),(y,a/(y+'.png'))]
pages=[('Release decision',summary,[]),('Offline solo ride',trip,pair('summary215','again215')),('Garage and persistence',garage,pair('empty215','service215')),('Emergency cancellation','Synthetic QQ contact on the offline emulator. The countdown was cancelled before expiry. No live dispatch was attempted.',pair('count215','check215')),('SOS recovery and limitations',emergency,[]),('Authentication and staging',auth+'\n\n'+provider,[]),('Performance and hardware',performance+'\n\n'+physical,[]),('Release integrity',verification,[]),('Remaining work',remaining,[])]
pdf(tests/'RiderMate_Final_QA_Report.pdf','Release verification',pages)
pdf(phone/'RiderMate_Physical_Test_Report.pdf','Device check',[('Blocked pending an authorized phone',physical,[])])
comparisons=[]
for k,caption in zip('home ride profile garage login register onboarding safety-settings safety-contacts countdown live211 rides history-open settings permission memories-collections settings-notifications'.split(),[
'Vehicle, service date and primary ride action. Last ride metrics may require scrolling on compact devices.','Start solo or expand the group options.','Identity and preferences grouped by purpose.','Saved vehicle and real maintenance history. The tab strip scrolls horizontally.','One Google option. Valid credentials and a configured backend are required.','One Google entry point. Registration still requires a full keyboard and accessibility review.','Original motorcycle art introduces route recording.','Test status and channel requirements are visible.','Inspect only. Calls and messages were excluded.','A single tap opens the test countdown with an explicit cancellation action.','Offline recording with injected coordinates. Map tiles remain unavailable.','History reads from local storage. Counts and values differ between fixtures.','The cancelled event and the prior interruption remain distinct.','Account and app preferences grouped together.','Application settings opened Android info in the 214 run.','Totals use saved records. The empty test collection has zero entries.','Preference visibility does not establish OS delivery.']):
 f={'countdown':'count215','live211':'live215','history-open':'check215'}.get(k,k)
 comparisons.append((k.replace('211','').replace('-',' ').title(),caption,[('Before   /   211',shots/'before'/(k+'.png')),('After   /   215',a/(f+'.png'))]))
pdf(ui/'RiderMate_UI_Comparison.pdf','Visual comparison',comparisons)
shutil.copy2(ui/'RiderMate_UI_Comparison.pdf',ui/'RiderMate_Before_After.pdf')
pdf(ui/'RiderMate_Visual_Audit.pdf','Visual audit',[('Scope and decisions',scope+'\n\n'+changes+'\n\n'+remaining,[]),*comparisons])
for folder,n,title,body in [(perf,'Performance_Report','Android emulator performance',performance),(sos,'SOS_Status','SOS test boundaries',emergency+'\n\n'+provider),(left,'Remaining_Work','Pending verification',remaining+'\n\n'+physical+'\n\n'+provider),(rel,'Release_Notes','RiderMate 2.0.1 +51530215',summary+'\n\n'+changes+'\n\n'+garage+'\n\n'+remaining),(ui,'UI_Regression_Report','Screen review',scope+'\n\n'+changes+'\n\n'+md(interactions)),(ui,'Remaining_UI_Issues','UI follow-up',remaining+'\n\n'+garage+'\n\n'+trip),(rel,'Release_Verification','Signature and build verification',verification),(bugs,'Bug_Register','Defect disposition',md(defects))]:doc(folder,n,title,body)
dash=root/'08_QA_Dashboard'
data=dict(summary={'Build':'51530215','Automated passes':349,'Runtime steps':len(interactions)-1,'Distinct views':52,'Phone passes':0},scope=summary,photos=[link(p) for p in sorted(shots.glob('*/*.png'))],tables=dict(Results=automated,Emulator=interactions,Responsive=layouts,Defects=defects,Features=features,Controls=controls))
write(dash/'results.js','const data='+json.dumps(data)+';')
write(dash/'index.html',txt(Path('tools/qa/dashboard.html')).replace('../03_Test_Reports/RiderMate_Master_QA_Report.pdf',link(tests/'RiderMate_Final_QA_Report.pdf')))
resume=summary+'\n\n'+trip+'\n\n'+garage+'\n\n'+emergency+'\n\n'+remaining+'\n\nEvidence and signed outputs at '+str(dest)+'. Changed file inventory including inherited edits in docs/qa/refine212/modified215.txt. Report generator tools/qa/final_review.py. The only post-build Flutter change removed an unused import. Next run adb devices -l and follow the physical checklist with a verified matching target. Preserve existing data. No live sends.'
for n in ['FINAL_SESSION_HANDOFF','FINAL_REFINEMENT_TRACKER','SESSION_HANDOFF','MASTER_TEST_TRACKER','FEATURE_STATUS']:
 append(q/(n+'.md'),resume)
for n in ['BUG_REGISTER','UI_DEFECT_REGISTER']:append(q/(n+'.md'),md([defects[0]]+[r for r in defects if r[0] in ['RM-002','RM-015','RM-017'] or r[0]>='RM-024']))
append(q/'PHYSICAL_DEVICE_RESULTS.md',physical)
print('Generated',len(interactions)-1,len(data['photos']))

