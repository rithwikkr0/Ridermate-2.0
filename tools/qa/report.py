from pathlib import Path
import csv,json,shutil,re,os
from reportlab.pdfgen import canvas
from reportlab.lib.utils import simpleSplit
root=Path(__file__).resolve().parents[2]
if not (root/'flutter/pubspec.yaml').exists():root=Path('C:/Users/rithw/.codex/worktrees/ridermate-apk-safety/Ridermate-2.0')
q=root/'docs/qa'
out=Path(os.environ.get('RIDERMATE_QA_OUT','C:/Users/rithw/OneDrive/Documents/Ridermate 2.0/RiderMate-Final-QA'))
logs=q/'Test_Logs'
def read(p):
 b=p.read_bytes()
 return b.decode('utf16' if b.startswith(b'\xff\xfe') else 'utf8',errors='replace')
def write(p,s):p.write_text(s,encoding='utf8')
dirs=[out/(str(i).zfill(2)+'_'+key) for i,key in enumerate('Root Release_Candidate UI_Before_After Test_Reports Bug_Register Feature_Audit Performance Emulator_Tools QA_Dashboard Physical_Test_Pending Release_Notes'.split())]
_,rc,shots,rep,bug,feat,perf,tool,dash,phys,rel=dirs
for p in dirs[1:]:p.mkdir(parents=True,exist_ok=True)
(rep/'logs').mkdir(exist_ok=True)
for p in [*logs.glob('rc210*'),*logs.glob('rc211*')]:
 if p.suffix in ['.txt','.log','.jsonl']:shutil.copy2(p,rep/'logs')
for n in ['sweep210.log','sweep-before.log','sweep-after.log','before-cold.txt','before-memory.txt','rc209-tests.log']:
 if (logs/n).exists():shutil.copy2(logs/n,rep/'logs')
for n in ['before','after','review208','review210','repeat-Standard-1.5-20261223-070428']:
 shutil.copytree(q/'screenshots'/n,shots/n,dirs_exist_ok=True)
for p in [*q.glob('*210.mp4'),q/'Offline-211.mp4',q/'Solo-211.mp4']:shutil.copy2(p,shots)
for p in (root/'tools/qa').glob('*.*'):shutil.copy2(p,tool)
shutil.copy2(tool/'dashboard.html',dash/'index.html')
write(dash/'Launch.ps1',"""Set-Location "$PSScriptRoot/.."
Write-Host 'Open http://127.0.0.1:8765/08_QA_Dashboard/ in your browser. Ctrl+C stops the server.'
py -m http.server 8765 --bind 127.0.0.1
""")
def link(p):return '../'+p.relative_to(out).as_posix()
def table(p):return [[c.strip() for c in line.strip('|').split('|')] for line in read(q/p).splitlines() if line.startswith('|') and '---' not in line]
def md(rows):return '\n'.join('| '+' | '.join(r)+' |' for r in [rows[0],['---']*len(rows[0]),*rows[1:]])
def doc(folder,name,title,body):
 s='# '+title+'\n\n'+body+'\n'
 write(folder/('RiderMate_'+name+'.md'),s)
 return s
screens=table('SCREEN_INVENTORY.md')
features=table('RiderMate_Feature_Decisions.md')
controls=list(csv.reader(read(q/'CONTROLS.csv').lstrip('\ufeff').splitlines()))
features[0].append('Status')
for r in features[1:]:r.append('STATICALLY REVIEWED')
cases=[['Test ID','Module','Screen','Test description','Expected result','Actual result','Device','Build','Status','Severity','Root cause','Fix','Retest result','Evidence']]
sizes=[['Screen','Device','Scale','Theme','Status','Build']]
suites={}; tests={}; build='51530211'
def row(key,module,screen,title,expected,actual,device,status,evidence):
 cases.append([key,module,screen,title,expected,actual,device,build,status,'N/A','N/A','N/A','See run evidence',evidence])
for line in read(logs/'rc211.jsonl').splitlines():
 if not line.startswith('{'):continue
 e=json.loads(line)
 if e['type']=='suite':suites[e['suite']['id']]=Path(e['suite']['path']).stem.removesuffix('_test')
 if e['type']=='testStart':tests[e['test']['id']]=e['test']
 if e['type']!='testDone' or e.get('hidden') or e.get('skipped'):continue
 t=tests[e['testID']];n=t['name'];mod=suites[t['suiteID']]
 assert e['result']=='success'
 m=re.search(r'Home . navigation (\S+) scale (\S+) light (\w+)',n)
 if m:sizes.append(['Home',m[1],m[2],'Light' if m[3]=='true' else 'Dark','PASS',build])
 row('FL-'+str(e['testID']),mod,'Home' if m else 'Suite scope',n,'Assertions in '+mod+'_test.dart line '+str(t.get('line')),'Assertions passed','Flutter VM','PASS',link(rep/'logs/rc211.jsonl'))
print(len(cases)-1,len(sizes)-1)
assert len(cases)==311
for i,(file,n) in enumerate(re.findall(r'tests/(\S+?)\.py::(\S+) +PASSED',read(logs/'rc210-backend.log')),1):
 row('BE-'+str(i),file,'API',n.replace('_',' '),'pytest assertions pass','Passed','Local backend','PASS',link(rep/'logs/rc210-backend.log'))
assert len(cases)==330
for backend in cases[311:]:backend[7]='51530210'
build='51530210'
for name,title,obs in [
 ('upgrade','Offline upgrade must retain previous ride','Home shows 0.06 km'),
 ('history-open','Old record must reopen without impossible maximum','60 m, 26 s, maximum not recorded'),
 ('ride-active','Mock GPS must accumulate distance','Nonzero distance and route points'),
 ('ride-paused','Pause should suspend capture','Resume action appears'),
 ('ride-end','End requires confirmation','Confirmation appears'),
 ('ride-summary','Resume then save measured ride','125 m, 17 s, 26.4 km/h'),
 ('record','Local record should disclose cloud uncertainty','Local storage disclosed'),
 ('home-restarted','Offline force-stop should return to Home','Home restored'),
 ('reopened','New record should survive restart','125 m, 17 s, 26.4 km/h'),
 ('cancel','Back must dismiss TEST countdown','Home after six seconds'),
 ('cancelled','Cancel SOS must dismiss TEST countdown','Home after six seconds')]:
 row('AVD-'+name,'Safety' if 'cancel' in name else 'Ride',name,title,title,obs,'API 36 x86_64','EMULATOR VERIFIED',link(shots/'review210'/(name+'.png')))
build='51530211'
for name,obs in [('history','Offline upgrade with 185 m retained'),('history-open','125 m ride survives upgrade'),('cancelled','Cancel SOS returns Home after timer'),('otp','No code or fake confirmation'),('nav-group-map','No sample invitation'),('nav-compare','No fabricated routes'),('settings-about','Correct build number displayed'),('safety-contacts','Contact actions wrap'),('memories-create','Photo controls wrap'),('settings-help','FAQ readable'),('tabs','Repeated tab switching returns Home'),('live211','GPS points accumulate on 211'),('pause211','Pause displays Resume'),('summary211','Ride ends at 82 m in 15 s'),('history211','Restart retains three rides totaling 267 m'),('reopened211','Reopened ride matches 82 m, 15 s and 19.7 km/h')]:
 row('RC-'+name,'Release',name,obs,obs,'Observed on emulator','API 36 x86_64','EMULATOR VERIFIED',link(shots/'after'/(name+'.png')))
manual=[['ID','Area','Procedure and expected result','Status']]
for i,line in enumerate("""SIM SMS|Use consented lab SIMs only. Send one multipart fixture to the designated test handset. Compare each segment, delivery receipt and event ID, then repeat with no service. Never claim delivery without receipts.
WhatsApp|Use sandbox sender, approved template and opted-in test recipient. Match provider ID and signed callback to one event. Reject forged or duplicate callbacks and verify a timeout allows call progression.
Personal call|Use a consented test extension, never emergency services. Test denial then grant. Check one call after messaging attempts and no unsupported answered status.
Dual SIM|Repeat with one SIM, two active SIMs, no default and invalid selection. Inspect outgoing subscription and voice default. Verify no duplicate fallback.
GPS|Compare timestamps and distance against an independent track in open sky and a tunnel. Check loss and reacquisition, cached age and accuracy labels.
Motorcycle|Use a closed course and stationary operator for all interactions. Compare odometer, pause, resume and final persisted distance after relaunch.
ESP32|Pair test board. Send test packet, duplicate ID, malformed length, disconnect and reconnect. Verify matching ACK and one simulated activation only.
Impact sensor|Use an instrumented bench fixture. Replay normal vibration, threshold and saturation samples. Log calibration and compare timestamps. No deliberate crash.
Detection|Replay labeled bench recordings with transport disabled. Count false alarms and missed events separately, verify cancellation and review thresholds before any field use.
Battery|Run matched screen-on and locked one-hour routes on charged test units. Record charge, temperature and GPS sample gaps versus idle.
OEM restrictions|Repeat with battery saver, background restriction and normal mode on each vendor. Inspect foreground service and recovery after process death.
Notifications|Use sandbox push with permission denied and granted. Check foreground, background, channel mute, duplicate IDs and private lock-screen text.
Locked SOS|Use offline TEST mode. Lock during countdown, resume after deadline and kill process mid-event. Verify no replay, no private content and accurate interrupted state.
Payments|Use gateway sandbox for success, decline and repeated webhook. Confirm one ledger record. Live transaction requires separate authorization and reconciliation.
Third-party services|Use staging OAuth, maps and weather credentials. Verify cancel, expired token, 401, quota, offline and recovery without synthetic success.""".splitlines(),1):
 area,step=line.split('|')
 status='PROVIDER TEST PENDING' if i in [2,14,15] else 'PHYSICAL TEST PENDING'
 manual.append(['EXT-'+str(i),area,step,status])
 row('EXT-'+str(i),area,'External',step,'As specified in procedure','Deferred by scope','External',status,'RiderMate_Physical_Test_Checklist.md')
doc(phys,'Physical_Test_Checklist','Deferred validation','Use isolated fixtures, explicit authorization and consenting recipients. Capture build, hardware, OS, settings, timestamps and redacted evidence for each case. Restore permissions and erase fixtures afterwards.\n\n'+md(manual))
bugs=table('BUG_REGISTER.md')[:10]
for j in [8,9]:bugs[j][-1]='FIXED AND RETESTED';bugs[j][-2]='review210/'+('record' if j==8 else 'reopened')+'.png'
for i,line in enumerate("""P2|Dashboard|Competing navigation and emergency controls|Separate reserved areas and four tabs. Home layout matrix|FIXED AND RETESTED
P2|Ride|GPS badge overlaps offline message|Move message below badge. review210/ride-active.png|FIXED AND RETESTED
P2|History|Date cut off at compact width|Use wrapping list. review210/history.png|FIXED AND RETESTED
P1|Ride|Near-zero maximum displayed below mean|Suppress inconsistent readings. review210/history-open.png|FIXED AND RETESTED
P1|Navigation|Synthetic recent places on empty account|Account-keyed empty state. navigation_group_test|FIXED AND RETESTED
P1|Auth|Development authentication fallbacks|Removed synthetic production success. Staging credentials pending|PROVIDER TEST PENDING
P1|Ride|Trip state retained across user switch|Reset active state on switch. refinement_test|FIXED AND RETESTED
P1|SOS|OS termination can interrupt dispatch and leave stale status|Controller recreation checks no replay. Native recovery unresolved|PHYSICAL TEST PENDING
P2|Maps|Fabricated route alternatives and invitation|Redirect comparison to planner and opt in to fixtures only in tests. after/nav-group-map.png|FIXED AND RETESTED
P1|OTP|Any six digits led to Home|Retired legacy verifier. after/otp.png|FIXED AND RETESTED
P2|Contacts|Actions clipped at 320 px|Wrap contact actions and shorten titles. after/safety-contacts.png|FIXED AND RETESTED
P2|Journal|Gallery control clipped|Wrap media buttons. after/memories-create.png|FIXED AND RETESTED
P2|Help|Unreadable answers and fictitious support line|Local FAQ. after/settings-help.png|FIXED AND RETESTED
P2|About|Build label lagged installed package|Match build define. after/settings-about.png|FIXED AND RETESTED""".splitlines(),10):bugs.append(['RM-%03d'%i,*line.split('|')])
fixed=[bugs[0]]+[r for r in bugs[1:] if r[-1].lower().startswith('fixed')]
opened=[bugs[0]]+[r for r in bugs[1:] if r not in fixed]
jsondata={'03_Test_Reports/RiderMate_Test_Cases.xlsx':{'Cases':cases,'Responsive':sizes},'04_Bug_Register/RiderMate_Bug_Register.xlsx':{'Defects':bugs},'05_Feature_Audit/RiderMate_Feature_Status.xlsx':{'Decisions':features,'Screens':screens,'Controls':controls}}
write(rep/'workbooks.json',json.dumps(jsondata))
print(len(fixed)-1,len(opened)-1,len(features)-1,len(controls)-1)
for n in ['RiderMate_Feature_Decisions.md','CONTROLS.csv','STRUCTURE.csv','API.csv','inventory.json','FEATURE_INVENTORY.md','SCREEN_INVENTORY.md']:shutil.copy2(q/n,feat)

def checkpoint(name,body):
 p=q/(name+'.md')
 old=read(p).split('## Release 51530211')[0] if p.exists() else '# '+name.replace('_',' ').title()
 write(p,old.rstrip()+'\n\n## Release 51530211\n\n'+body+'\n')
checkpoint('BUG_REGISTER','Updated dispositions supersede the historical table.\n\n'+md(bugs))
checkpoint('MASTER_TEST_TRACKER','QA-001 remains partial for states outside the captured set. Prior rows are historical. See RiderMate_Test_Cases.xlsx for individual automated results.\n\n'+md([cases[0],*cases[330:]]))
checkpoint('FEATURE_STATUS','Four main destinations. Ride history, garage, local assistant and emergency settings retained. Preview analytics and community feeds hidden by default. See RiderMate_Feature_Decisions.md for design intent and the screenshot index for observed states.')
design="""Home, Ride, Garage and Profile use a dedicated navigation bar. Home reserves a separate emergency action with at least 48 logical pixels of height. Keep routine actions orange, the emergency control red and test state explicit in text. Use wrapping text and controls when width is constrained. Use device theme or a persisted user selection. Read data from account-scoped records. Distinguish local storage from remote acknowledgement. Use the 320 px golden for geometry only. Inspect release screenshots for real glyphs and contrast."""
checkpoint('DESIGN_SYSTEM',design)
checkpoint('TEST_MATRIX','72 Home widget configurations from 9 dimensions, 4 text scales and 2 themes. See Responsive sheet. Navigation golden covers geometry only. API 36 x86_64 at 320 x 640 primarily dark. 390 x 844 at 1.5 on 209. Additional Android APIs, TalkBack, keyboards, landscape and non-Home permutations remain unverified.')
sos="""Default TEST mode bypasses external transports. Automatic channels default off. A user must choose a valid personal primary, opt in to individual channels and leave test mode deliberately. A countdown can be cancelled. Instant mode removes the cancellation interval. Never use live contacts in QA.

One activation snapshots contacts and location. SMS submission precedes the optional provider request and the primary call attempt. Failures are tracked separately. A native submission or call launch does not establish receipt or an answered call. A cached position is timestamped. A missing location must not invent coordinates. Android uses multipart messages and per-part status. A selected subscription applies to SMS. Voice uses system defaults.

The emulator had no SMS or call grants. QQ is a synthetic fixture. Back and Cancel were exercised offline on 210. See review210/countdown.png, cancel-button.png, cancelled.png and safety-history.png. Local mocks exercise channel order, timeouts, permission failures and deduplication. Provider tests use isolated adapters. No SMS, WhatsApp, calls or public posts were made.

The native OS may terminate a running sequence. A stale dispatch record is possible. Recovery avoids automatic replay. No carrier or provider delivery, locked-screen operation, accurate crash sensing or reliable background continuation is certified. Keep communications disabled pending separate validation. Storage is app private, without separate database encryption."""
doc(rep,'SOS_Report','Emergency workflow',sos)
checkpoint('SOS_IMPLEMENTATION_REPORT',sos)
checkpoint('SOS_TEST_RESULTS','Mock and widget evidence from rc211.jsonl. Case 004 uses the Back cancellation widget test. These are scenario references, not 40 separate physical runs.\n\n'+'\n'.join('- '+t['name'] for t in tests.values() if suites.get(t['suiteID']) in ['phase01_sos','sos_countdown_navigation'] and not t['name'].startswith(('loading','(')))+'\n\n'+sos)
checkpoint('SOS_REMAINING_REQUIREMENTS','Verify carrier permissions, multi-SIM behavior, signed callbacks and expired sessions on staging, OS interruption recovery, event retention and restricted permission eligibility before deployment. Configure SOS_API_ORIGIN, authenticated session, consent registry, migration 0003, approved templates and provider credentials on the server. See SOS_WHATSAPP_SETUP.md and the physical checklist.')
for p in q.glob('SOS_*.md'):shutil.copy2(p,rep)
doc(tool,'Emulator_Guide','Offline emulator guide',"""On this laptop use PowerShell in 07_Emulator_Tools. Flutter 3.41.7, Dart 3.11.5, JDK 21, SDK platform 36 and WHPX were used. API 36 x86_64 RiderMate_QA_AVD runs headless with a disposable overlay on emulator-5562. No phone is targeted. Some SDK licences remain outstanding.

```powershell
.\\start_emulator.ps1
.\\install_candidate.ps1 -Apk '..\\01_Release_Candidate\\RiderMate-2.0.1-51530211.apk'
.\\run_ui_tests.ps1 -Device Standard -Scale 1.5
.\\run_regression.ps1
.\\stop_emulator.ps1
```

Use a synthetic local profile and keep airplane mode enabled on this emulator. A fresh overlay will not retain this session's data. Confirm SOS TEST before any countdown. Use adb -s emulator-5562 emu geo fix 77.591 12.97 and increment longitude gradually for a synthetic track. Screenshot scripts capture routes, not assertion results. Start the dashboard with 08_QA_Dashboard/Launch.ps1. The report generator rebuilds this snapshot using the worktree logs. Run new regression sessions into separate logs. Spreadsheet export requires the bundled artifact runtime.""")
doc(feat,'BLE_Protocol','Bench protocol','Service 90f1a000-4ec0-44eb-8a9a-48d369b8aa00. Event and control characteristics replace a000 with a001 and a002. Event byte 0x53 for SOS or 0x54 for test precedes eight ID bytes. ACK is 0x41 and the same ID. Scan timeout 8 s, connect timeout 10 s. Duplicate suppression covers 128 recent IDs. Replay test exercises 100 duplicates in memory. ACK signifies receipt only. Board pairing, firmware, transport security and impact calibration remain unverified.')
measure=[['Build','Launch ms','Restart ms','PSS KiB'],['51530207','7470','Unmeasured','170847'],['51530210','6120','2705','99468'],['51530211','5825','2148','99413']]
performance="""Android am start -W reported 5825 ms after upgrade and 2148 ms on a subsequent process restart. The later process snapshot after tab switches showed 99413 KiB PSS. Initial 207 observations were 7470 ms and 170847 KiB. Different screens, cache state, concurrent build work and software graphics prevent a causal speed or memory claim. Android gfxinfo reported one frame, marked janky. This is inadequate for Flutter frame statistics. The short PID error log contains debugger and ashmem messages, no fatal exception. No sustained power, leak or field GPS measurement."""
doc(perf,'Performance_Report','Performance observations',performance+'\n\n'+md(measure))
changes="""Home now separates Start ride, SOS and navigation. Ride groups history, planning, notes and insights. Garage and Profile are primary tabs. The assistant offers local suggestions. Appearance choices persist. Screens disclose unavailable maps and weather. History wraps dates and reports actual local records. A maximum below the average is suppressed. Group fixtures require test opt-in. Route comparison redirects to planning. The placeholder OTP success page and sample motorcycle shortcut were removed. Help no longer advertises a fictional hotline. No whole module or user database was deleted. EXTENDED_CATALOG and CLASSIC_NAV are source-level rollback options, not validated release modes."""
remaining="""Limit demonstrations to offline navigation, synthetic rides, saved history and TEST cancellation. Do not market emergency delivery or crash detection. Resolve app termination during dispatch, staging Google cancellation and authentication provider validation. Configure authenticated server origin, official templates, webhook secrets and contact consent. Verify map and weather credentials, production storage, retention and signing arrangements. Perform the 15 external procedures before considering wider release.

The inventory counts callback declarations, not generated controls. The compact sweep covers default states and empty states. It does not exercise every action, alternate route parameter, populated social group, permission transition, accessibility service, keyboard, orientation or platform. Additional work includes long-list stress, repeated submissions, online recovery, full screen-reader review and Android versions beyond API 36. The original QA-001 and broader historical rows remain partial. Do not count their old results as this release's passes."""
doc(rel,'Remaining_Work','Release gates',remaining)
doc(rel,'Release_Notes','RiderMate 2.0.1 / 51530211',changes+'\n\n'+remaining+'\n\n'+read(rc/'SHA256SUMS.txt'))
stages=['Recovered safety checkout and preserved 206','Configured local Windows tools. Some SDK licenses outstanding','API 36 only. Read-only emulator','Local HTML with filters, image difference and CSV','Baseline compact capture. Not all parameter states','72 Home combinations and 209 secondary review only','Primary catalog simplified. Extended prototypes preserved','Core flows revised. Secondary review incomplete','Home and four tabs retested','Mock ordering and TEST cancellation. Live dispatch deferred','Route sweep and selected taps. Exhaustive actions pending','Synthetic GPS and persistence. Field accuracy deferred','SQLite and migration tests. OS fault injection incomplete','19 local server passes. No live deployment','Offline force-stop and cancellation. Connectivity transitions pending','BLE parser and replay only. No board','Local suggestions and measured history. Hidden catalog unaudited','Startup and PSS observations only','Text scaling and wrapping. TalkBack pending','Consent and account scoping reviewed. Privacy audit pending','310 Flutter plus 19 backend tests and targeted runtime cases','Compact screenshots reviewed. Alternate states remain','Signed APK and AAB. Verified emulator install','Reports and raw evidence in RiderMate-Final-QA','15 manual procedures deferred']
checkpoint('MASTER_PROGRESS','\n'.join('- %02d  %s'%(i,s) for i,s in enumerate(stages)))
checkpoint('SESSION_HANDOFF','Use '+str(root)+' with preserved local changes on 0c4b5138. Candidate 51530211 in '+str(out)+'. Start at QA-001 remaining alternate states. Do not repeat the completed Home matrix or recorded rides without a regression. No live communications. See RiderMate_Remaining_Work.md and 09_Physical_Test_Pending.')
for n in ['MASTER_PROGRESS','MASTER_TEST_TRACKER','DESIGN_SYSTEM','FEATURE_STATUS','SESSION_HANDOFF','TEST_MATRIX','BUG_REGISTER']:shutil.copy2(q/(n+'.md'),rep)
photos=[link(p) for p in sorted(shots.glob('*/*.png'))]
routes=[l.split()[1] for l in read(logs/'sweep-after.log').splitlines() if re.match(r'^\d+ ',l)]
unique=sorted(set(routes)-{'nav-compare','nav','splash'}|{'countdown','live211'})
write(rep/'visual-index.txt','\n'.join(unique))
scope=f'{len(unique)} distinct compact screen views on 211, excluding repeated Home states, planner aliases and transitional splash. 83 source files, 446 callback declarations. Live ride and pause count as one view. A screenshot does not establish full functionality.'
summary="""RiderMate 2.0.1 build 51530211 is suitable for a supervised offline demonstration. Beta and production release are on hold. No phone or live provider was used. The release worktree is based on 0c4b5138 with uncommitted changes. The older OneDrive checkout remains separate.

310 Flutter tests and 19 local backend tests passed. Zero failures and zero blocked automated cases. The backend was unchanged after its 210 run and emitted one deprecation warning. 27 selected emulator observations across builds 210 and 211 are listed separately. 15 external procedures are deferred. The register contains 23 findings across builds, 20 fixed and retested including historical fixes and 3 unresolved. See the tracker for evidence.

On 210 the emulator recorded 125 m in 17 seconds. After force-stop the saved record showed the same distance, duration and 26.4 km/h average. After the 211 upgrade the two rides totaled 185 m. A third ride on 211 reopened after restart with 82 m, 15 s and 19.7 km/h. Cancel SOS returned to Home beyond the deadline with the synthetic QQ contact. The mock flow and the real transport are separate."""
sign="""APK v2 signature verified for com.ridermate.ridermate with ARM64, ARMv7 and x86_64 libraries. The AAB verified with jarsigner warnings about a self-signed chain and missing timestamp. No Play upload or signing enrollment was tested. The APK and bundle are in 01_Release_Candidate with SHA256SUMS.txt."""
doc(rep,'Master_QA_Report','RiderMate release verification',summary+'\n\n'+scope+'\n\n## Product changes\n\n'+changes+'\n\n## Emergency behavior\n\n'+sos+'\n\n## Measurements\n\n'+performance+'\n\n## Artifacts\n\n'+sign+'\n\n## Remaining work\n\n'+remaining+'\n\n## Progress\n\n'+read(q/'MASTER_PROGRESS.md').split('## Release 51530211')[-1])
def pdf(name,title,pages):
 c=canvas.Canvas(str(rep/('RiderMate_'+name+'.pdf')),pagesize=(595,842))
 c.setTitle('RiderMate | '+title)
 for i,(head,body,pair) in enumerate(pages,1):
  def label(x,y,s,size=11,bold=False,color='#183344'):
   c.setFillColor(color);c.setFont('Helvetica-Bold' if bold else 'Helvetica',size);c.drawString(x,y,s)
  c.setFillColor('#102939');c.rect(0,774,595,68,fill=True,stroke=False)
  label(38,800,'RIDER MATE    /    '+title.upper(),12,True,'#ffffff')
  label(455,800,'2.0.1    +    51530211',10,True,'#ffb26e')
  label(38,723,head,22,True)
  y=686
  for para in body.split('\n\n'):
   for line in simpleSplit(para,'Helvetica',11,511):
    label(38,y,line);y-=16
   y-=12
  if pair:
   assert y>518,(head,y)
   for j,(text,path) in enumerate(pair):
    x=51+j*260
    label(x,506,text,11,True)
    c.drawImage(str(shots/path),x,76,206,412,preserveAspectRatio=True)
  else:assert y>45
  label(38,30,'ANDROID   /   LOCAL QA                                          23 DEC 2026',9,True)
  label(516,30,str(i)+' / '+str(len(pages)),9,True)
  c.showPage()
 c.save()
pdf('Master_QA_Report','Release verification',[('Decision and evidence',summary+'\n\n'+scope+'\n\n'+sign,None),('Product and performance',changes+'\n\n'+performance+'\n\n'+design,None),('Emergency workflow',sos,None),('Release gates',remaining+'\n\nOpen findings are RM-002, RM-015 and RM-017. See the bug register, 09_Physical_Test_Pending and the evidence logs. APK checksum follows.\n\n75F7DA598DC986E1066BBE37D3B3FC54E38DEA411F71333C6F3B5A9CEA7E631A',None)])
pairs=[]
for t,n,a,b,caption in [('Dashboard','home','before','after','A dedicated SOS action sits above the four destination bar. Local ride history reflects the test account.'),('Profile','profile','before','after','Settings and emergency contacts remain accessible from the primary profile.'),('Contact actions','safety-contacts','review210','after','At 320 pixels the previous horizontal action row clipped the delete control. Actions now wrap.'),('Journal capture','memories-create','review210','after','Camera and gallery controls now fit without a horizontal overflow.'),('Phone verification','otp','review210','after','The retired verification path no longer claims that a code was sent or accepts arbitrary digits.'),('Group rides','nav-group-map','review210','after','Removed the automatic fabricated invitation. Live group transport remains unverified.'),('Support','settings-help','review210','after','Local expandable answers replace low-contrast placeholders and an unverified assistance number.')]:
 pairs.append((t,caption,[('Before / '+('207' if a=='before' else '210'),a+'/'+n+'.png'),('After / 211',b+'/'+n+'.png')]))
pdf('Before_After_Report','Visual comparison',pairs)
pdf('UI_UX_Audit','Interface audit',[('Compact review',scope+'\n\n'+design+'\n\n'+changes+'\n\n'+remaining,None),('Emergency cancellation','Test mode discloses that calls and messages are disabled. The timer and the cancel action are visible together.',[('Countdown','after/countdown.png'),('After cancellation','after/cancelled.png')]),('Offline persistence','After restart, history shows all three rides. The summary distinguishes missing speed data from a measured zero.',[('Ride history','after/history211.png'),('Reopened ride','after/reopened211.png')])])
errors=[['ID','Module','Type','Severity','Finding','Status']]+[[r[0],r[2],'UI' if r[0] in ['RM-006','RM-007','RM-010','RM-011','RM-012','RM-020','RM-021','RM-022'] else 'Functional',r[1],r[3],r[-1]] for r in bugs[1:]]
tables={'Results':cases,'Screens':screens,'Features':features,'Controls':controls,'Responsive':sizes,'Errors':errors,'Layout errors':[errors[0]]+[r for r in errors if r[2]=='UI'],'Failed tests':[cases[0]]+[r for r in cases if r[8]=='FAIL'],'Open bugs':opened,'Fixed bugs':fixed,'Performance':measure,'Physical':manual,'Builds':[['Build','File','SHA256']]+[[n.split('.')[0] if '515302' not in n else re.search('515302[0-9]+',n)[0],link(rc/n),h] for h,n in [l.split() for l in read(rc/'SHA256SUMS.txt').splitlines()]],'History':[['Build','Scope','Result'],['51530207','Flutter and backend','232 and 18 passed'],['51530209','Flutter','308 passed, 1 obsolete fixture assertion failed'],['51530210','Flutter and backend','309 and 19 passed'],['51530211','Flutter','310 passed']],'Evidence':[['Screen','Capture']]+[[n,link(shots/'after'/(n+'.png'))] for n in unique]}
payload=dict(summary={'Automated passes':329,'Failures':0,'Runtime checks':27,'Deferred':15,'Open bugs':3,'Screen files':83},scope=scope,tables=tables,photos=photos)
write(dash/'results.js','const data='+json.dumps(payload)+';')
print(scope)

