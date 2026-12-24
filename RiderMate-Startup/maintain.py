from pathlib import Path as P
import shutil
r=P("12_Test_Reports")
out=r/"authoring"
out.mkdir(exist_ok=True)
for f in ['sample.jpg','shots.jpg','shots.txt','axis.jpg','refs.py','scan.py','axis.py','docs.py','review_pages.py','words.ps1','export.ps1','package_review.py',*[p.name for p in P('.').glob('RiderMate_*.jpg')]]:
 p=P(f)
 if p.is_file() and not (out/f).exists():p.rename(out/f)
for f in ['export.ps1','words.ps1']:
 p=out/f;p.write_text(p.read_text().replace('Set-Location $PSScriptRoot','Set-Location (Resolve-Path "$PSScriptRoot/../..")'))
a=P('06_App_Audit')
src=(a/'RiderMate_App_Audit.md').read_text(encoding='utf-8-sig')
rows=[s.split(' | ') for s in src.splitlines() if s.count(' | ')==4][1:]
rows=[x for x in rows if x[2].startswith("P")];print(len(rows));assert len(rows)==34
P('FEATURE_STATUS.md').write_text('# Android 2.0.1 feature review\n\nSee [full evidence](06_App_Audit/RiderMate_App_Audit.md). All statuses require device confirmation before release.\n\nFeature | Assessment | Priority\n---|---|---\n'+'\n'.join(' | '.join(x[:3]) for x in rows),encoding='utf8')
issues='# Open checks by priority\n\nUse only mock dispatch. Do not install the archived binary for a pilot. Review [release notes](RiderMate_Release_Notes.md).\n'
for priority in ['P0','P1','P2','P3']:
 group=[x for x in rows if x[2]==priority]
 if group:issues+='\n## '+priority+'\n\n'+'\n'.join('- **'+x[0]+'**. '+x[4]+' See '+chr(96)+x[3]+chr(96)+'.' for x in group)+'\n'
(a/'RiderMate_Known_Issues.md').write_text(issues,encoding='utf8')
P('KNOWN_ISSUES.md').write_text(issues.replace('(RiderMate_Release_Notes.md)','(06_App_Audit/RiderMate_Release_Notes.md)'),encoding='utf8')
P('.gitignore').write_text('12_Test_Reports/*.apk\n12_Test_Reports/*.log\n12_Test_Reports/authoring/\n13_Research_Inputs/*\n08_Demo_Video/media/*\n**/.pio/\n*.zip\n')
print(len(rows))


