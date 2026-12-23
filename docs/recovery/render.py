import os,subprocess as sp,zipfile,hashlib,shutil,json
from pathlib import Path
b=Path('C:/Users/rithw/.codex/RiderMate-Recovery')
r=Path('C:/Users/rithw/.codex/rm-recovery')
o=Path('C:/Users/rithw/OneDrive/Documents/Ridermate 2.0/RiderMate-Recovery')
trees=[Path(l[9:]) for l in sp.check_output(['git','worktree','list','--porcelain']).decode().splitlines() if l.startswith('worktree ')]
lib=r/'flutter/lib'
def f(n):return next(lib.rglob(n+'.dart'))
def read(n):return f(n).read_text(encoding='utf8')
def write(n,s):f(n).write_text(s,encoding='utf8')
def replace(n,a,b):
 s=read(n);assert a in s,a;write(n,s.replace(a,b))
def cut(s,a,b,v):
 i=s.index(a);return s[:i]+v+s[s.index(b,i):]
def note(s):
 for n in ['SESSION_HANDOFF','RECOVERY_PROGRESS']:
  with (r/'docs/recovery'/f'{n}.md').open('a',encoding='utf8') as h:h.write('\n'+s+'\n')
d=r/'docs/recovery'
ev=o/'06_Test_Evidence'
release=o/'07_Final_Release'
def put(p,s):p.write_text(s,encoding='utf8')
def table(rows):return '\n'.join('| '+' | '.join(str(c).replace('|','/') for c in row)+' |' for row in [rows[0],['---']*len(rows[0]),*rows[1:]])
issues=[
['ID','Area','Cause','Recovery action','Status'],
['RM-36','Garage','SnackBar rendered behind Add vehicle dialog','Field-specific scrollable alert above the form. Edit preserves entered values.','Widget test passed'],
['R-01','Navigation','Four destinations and global redirects bypassed the historical experience','Classic capsule and catalog available by default. Restored Home links to Ride hub, Garage, group map, memories and more.','Runtime review required'],
['R-02','Maps','Permission branch replaced the map. Waiting overlay hid tiles until GPS fix.','Always mount FlutterMap. Separate location action. Fit recorded geometry. No GPS marker for default India overview.','Provider probes passed'],
['R-03','Route planning','Provider error produced invented geometry, 15.4 km and 24 min','Return no routes on failure. Record a distinct outage test.','Pending regression'],
['R-04','Group rides','Ride linked to squads and friends. Group map buried in planner. Default sample invites and friends.','Direct Home, Ride hub and planner access. Use only accepted local friends. Label local session and remove send claim.','No remote transport verified'],
['R-05','Emergency SOS','215 V2437 in TEST, all automatic channels disabled, no primary, SMS and call permissions denied','Keep production guards, dispatch order and recovery. Add visible test sequence.','Live delivery excluded'],
['R-06','Motion and materials','Opaque GlassCard and simplified Home, buttons, splash and onboarding','Recovered historical blur, gradient buttons, image slides, splash motion and animated deck.','Partial design restoration'],
['R-07','Cross-branch features','04019749 included Pro and referral handling beyond the Android safety branch','Recovered Pro preview and invitation entry. Original source archived. No billing or cross-account referral writes.','Provider and schema work pending'],
['R-08','Historical prototypes','Legacy features include sample and simulated behavior','Preview badge on coach, awards, statistics and other prototype paths. Full data audit outstanding.','Partial'],
['R-09','Squad codes','Unknown code message hidden under modal','Inline error for blank or unmatched code. Local squad list only.','Runtime review required']]
inventory=json.loads((d/'inventory.json').read_text())
for n in ['HISTORICAL_VERSION_COMPARISON.md','FEATURE_RECOVERY_MATRIX.md','NAVIGATION.md','source-inventory.csv']:
 shutil.copy2(d/n,o/('03_Feature_Parity' if 'FEATURE' in n else '02_Recovery_Analysis')/n)
for name in ['home','onboarding','login','profile','nav','nav-group-map','profile-garage','rides','safety-settings','safety-contacts','safety-handlebar','coach','social','settings','countdown','rides-summary']:
 p=Path('C:/Users/rithw/OneDrive/Documents/Ridermate 2.0/RiderMate-Final-QA')/'02_UI_Before_After/before'/(name+'.png')
 if p.exists():shutil.copy2(p,o/'04_Original_UI_Reference'/p.name)
for n in ['ph206','phHome','phGarageValidation','phSleepHistory']:
 p=Path('C:/Users/rithw/.codex/worktrees/ridermate-apk-safety/Ridermate-2.0')/'docs/qa/refine212'/(n+'.png')
 if p.exists():shutil.copy2(p,o/'04_Original_UI_Reference'/p.name)
for n in ['target.log','backend.log','final-analysis.log','recheck.log','providers.json','assemble217.log','bundle217.log','verified.jsonl']:
 if (d/n).exists():shutil.copy2(d/n,ev/n)
design="""# Restoring the RiderMate identity

The V2437 baseline and the earlier Android sources show a floating five-tab bar, orange highlights, map card, Copilot, shortcuts, layered cards and animated entry. The 215 build replaced the Home map with a vehicle graphic and routed feature families into a small subset of destinations. This recovery uses the real dashboard data and current SOS button with the original glass surface, button styling, map, photographic onboarding and splash elements. The vehicle graphic remains in the Garage area.

The recovered sources are in recovery/ridermate-original. No purchased artwork or new UI libraries were needed. Review the preserved 206 and 215 images separately from new captures. Visual parity, keyboard behavior, full TalkBack, animation frame pacing, long lists and the complete light theme still need review. Prototype pages must not be used as verified live metrics.
"""
put(o/'RiderMate_Design_Recovery_Report.md',design)
issues[3][-1]='Passed provider fixture and HTTP 503 test'
flows=[['Area','Observed result','Status','Evidence'],['Garage','Invalid year and odometer, corrections and save of zero odometer tested in widget','PASS','verified.jsonl'],['Maps','Both Esri endpoints returned JPEG. Search returned one result. Public route returned 51 points. Desktop network probes only.','PASS','providers.json'],['Groups','Controller lifecycle exercised with local test fixtures. No remote invitation sent.','LOCAL','verified.jsonl'],['SOS','Mock dispatch and cancellation regression suite. No live calls or alerts.','TEST ONLY','verified.jsonl']]
extra=d/'device-results.json'
if extra.exists():flows+=json.loads(extra.read_text(encoding='utf8'))
put(d/'REGRESSION_REGISTER.md','# Recovery defects\n\n'+table(issues)+'\n\n'+table(flows))
shutil.copy2(d/'REGRESSION_REGISTER.md',o/'02_Recovery_Analysis/REGRESSION_REGISTER.md')
for n in ['jarsigner.txt','retry217.log','tests-final.jsonl']:
 if (d/n).exists():shutil.copy2(d/n,ev/n)
verification="""Build 2.0.1 +51530217. Android package com.ridermate.ridermate. APK verified by apksigner and manifest inspected with aapt. Same signing SHA-256 as installed build 51530215. App Bundle reordered manifest first with all 637 uncompressed entries verified identical. JAR signature verified. Self-signed chain and timestamp warnings retained. No publication or Play install. No change to the database service since 215. A signing match alone cannot establish database compatibility on a phone.

"""+(release/'SHA256SUMS.txt').read_text()
results="""Static analysis passed. Flutter 328 passed, backend pytest 23 passed with one deprecation warning. The initial RM-36 widget double lacked serviceHistory. The corrected double implements service history and challans. An intermediate full run had 326 passes and one routing failure following removal of the invented route. The positive test now injects a controlled OSRM response, retains the original checks and asserts the returned values. A separate 503 test requires an empty route list. No simulated route is used as a production fallback.

The 215 V2437 physical evidence is historical only. Its profile, mock contact, two stored rides, cancelled alert and two interrupted countdowns were verified in the earlier run. The V2437 disconnected before the recovery upgrade. No phone data was cleared. No live SMS, WhatsApp, invites, payments or calls were authorized or tested.
"""
gates="""| Gate | Assessment |
|---|---|
| Source | Historical Android reference and isolated working copy protected. Remote OneDrive revisions were unavailable. |
| Critical flows | Partial. Public map probes and isolated tests are useful but do not certify live provider, group or emergency delivery. |
| Parity | Partial. Inventory covers 86 screen files, including two additional branch-specific entries. Direct route access alone does not prove every action. |
| Design | Partial. Original assets, capsule and materials restored. Every motion and state still requires visual review. |
| Quality | Automated suite passed. Physical retest, multi-device and hardware verification remain pending. |

Next verify the signed upgrade with the same V2437 on USB. Compare QA Rider, the two rides, mock contact, history and empty garage before and after. Keep test mode on. No downgrade or data clearing. Confirm the Garage error is readable and Edit retains the brand. Test the permission and offline matrix, OS interruption, real BLE accessory, multiple isolated group clients, staging referrals and provider failure before considering distribution."""
report='# RiderMate recovery candidate 51530217\n\n**Internal review only. Full parity and public release are not approved.**\n\n'+(d/'HISTORICAL_VERSION_COMPARISON.md').read_text(encoding='utf8')+'\n\n'+table(issues)+'\n\n'+results+'\n\n'+table(flows)+'\n\n'+gates+'\n\n'+verification
put(o/'RiderMate_Recovery_Report.md',report)
put(o/'RiderMate_Release_Notes.md','# Recovery 2.0.1 +51530217\n\n'+verification+'\n\n'+table(issues))
put(o/'RiderMate_Final_Test_Report.md','# QA scope\n\n'+results+'\n\n'+table(flows)+'\n\n'+gates)
put(o/'08_Remaining_Issues/GATES.md',gates)
put(o/'06_Test_Evidence/workbooks.json',json.dumps({'03_Feature_Parity/RiderMate_Feature_Parity.xlsx':{**inventory,'Runtime':flows},'02_Recovery_Analysis/RiderMate_Regression_Register.xlsx':{'Defects':issues,'Runtime':flows}}))
put(d/'RECOVERY_REPORT.md',report)
note('APK and App Bundle 51530217 signed. Static analysis passed, 328 Flutter and 23 backend passes. Output '+str(o)+'. Runtime ledger in REGRESSION_REGISTER.md. Next compare physical 215 upgrade on authorized V2437. Do not report prior phone checks as recovery results.')

