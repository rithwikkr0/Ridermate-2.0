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

import re,csv
d=r/'docs/recovery'
prev=Path('C:/Users/rithw/.codex/worktrees/ridermate-apk-safety/Ridermate-2.0')
def rel(p):return p.relative_to(r).as_posix()
def git(*args):return sp.check_output(['git',*args]).decode('utf8','replace')
def historical(ref):return set(git('ls-tree','-r','--name-only',ref,'flutter/lib').splitlines())
def put(name,text):(d/name).write_text(text,encoding='utf8')
def table(rows):return '\n'.join('| '+' | '.join(str(c).replace('|','/') for c in row)+' |' for row in [rows[0],['---']*len(rows[0]),*rows[1:]])
refs=['83082d57','7e2635ff','04019749','origin/main','0c4b5138']
hist={ref:historical(ref) for ref in refs}
screens=set(n for items in hist.values() for n in items if '/screens/' in n and n.endswith('.dart'))|{rel(p) for p in lib.rglob('*.dart') if 'screens' in p.parts}
def code(n):
 return Path(n).read_text(encoding='utf8',errors='replace') if Path(n).is_file() else ''
def old(ref,n):return git('show',ref+':'+n) if n in hist[ref] else ''
def sig(s):return hashlib.sha256(s.replace('\r','').encode()).hexdigest()[:10] if s else '-'
def summary(s):return str(len(re.findall(r'\.animate\(|AnimationController\(|Animated\w+\(',s)))
rows=[['Screen','Module','Original source','Reference','Original hash','215/216 hash','Recovery hash','Change / cause','Action','Verification']]
for n in sorted(screens):
 ref=next((k for k in ['0c4b5138','7e2635ff','83082d57','04019749','origin/main'] if n in hist[k]),'')
 before=old(ref,n) if ref else ''
 mid=code(prev/n);now=code(n)
 change='Added after baseline' if not before else 'Source absent' if not now else 'Additional branch restoration' if not mid else 'Screen unchanged from reference' if sig(before)==sig(mid) else 'Implementation changed after reference'
 rows.append([Path(n).stem,n.split('/')[3],n,ref or 'new',sig(before),sig(mid),sig(now),change,'Recovery edit' if sig(now)!=sig(mid) else 'Retained / check access','Source only. See runtime ledger'])
paths=sorted(set.union(*hist.values())|{rel(p) for p in lib.rglob('*.dart')})
def info(ref):
 content=git('show',ref+':flutter/lib/core/router/app_router.dart')
 return [ref,git('log','-1','--format=%s',ref).strip(),str(len(hist[ref])),str(len(hist[ref]&screens)),str(content.count('GoRoute('))]
comparison=[['Ref','Commit','Library paths','Screens','GoRoute declarations']]+[info(ref) for ref in refs]
for name,base in [('215 + RM36',prev),('Recovery',r)]:
 fset=list((base/'flutter/lib').rglob('*.dart'))
 comparison.append([name,'Working tree',str(len(fset)),str(len([p for p in fset if 'screens' in p.parts])),str(code(base/'flutter/lib/core/router/app_router.dart').count('GoRoute('))])
put('HISTORICAL_VERSION_COMPARISON.md','# Historical comparison\n\n'+table(comparison)+'\n\nLocal branch review covered '+str(len(git('branch','-a').splitlines()))+' refs, reflogs and the empty stash list. GitHub navigation history includes 1fd01dc3 and 83082d57. Antigravity scratch was a Vite project. Both IDE history stores were inventoried. No OneDrive remote revision API was available. Local synced evidence is preserved.\n\n0c4b5138 supplies the pre-simplification Android presentation and recent safety lineage. The original phone screenshots for 206 show the dashboard, five destinations and glossy surfaces. This is supporting design evidence, not proof of the exact source of that binary. Build 215 has the strongest physical storage and no-send evidence. Its changes form the functional base, plus RM-36 from 216. No historical build proved live dispatch or network group sync.\n')
put('FEATURE_RECOVERY_MATRIX.md','# Source parity by screen\n\nSHA-256 prefixes identify normalized source versions. A source match does not prove functionality. See the critical flow report for root causes and runtime evidence.\n\n'+table(rows))
with (d/'source-inventory.csv').open('w',encoding='utf8',newline='') as h:
 w=csv.writer(h);w.writerow(['Path',*refs,'Before','Recovery','Motion references before','Motion references now'])
 for n in paths:w.writerow([n,*[int(n in hist[ref]) for ref in refs],sig(code(prev/n)),sig(code(n)),summary(code(prev/n)),summary(code(n))])
nav=[['Route constant','Path','Source references','Access status']]
allcode={p:code(p) for p in lib.rglob("*.dart")}
for key,path in re.findall(r"static const (\w+) = '([^']+)'",read('app_router')):
 targets=[p.stem for p in allcode if p.name!='app_router.dart' and ('AppRoutes.'+key in allcode[p] or "'"+path+"'" in allcode[p])]
 nav.append([key,path,', '.join(targets) or 'No direct reference','Check UI' if targets else 'Audit alias or orphan'])
put('NAVIGATION.md','# Static route references\n\n'+table(nav))
put('inventory.json',json.dumps({'Screens':rows,'Routes':nav,'History':comparison}))
for n in ['HISTORICAL_VERSION_COMPARISON.md','NAVIGATION.md','source-inventory.csv']:shutil.copy2(d/n,o/'02_Recovery_Analysis'/n)
shutil.copy2(d/'FEATURE_RECOVERY_MATRIX.md',o/'03_Feature_Parity/FEATURE_RECOVERY_MATRIX.md')
(o/'01_Original_Backup/README.md').write_text('# Restricted local backup\n\n'+str(b)+'\n\nGit bundle, worktree source snapshots, uncommitted patch, signing configuration, IDE history and artifact digest manifests remain in the restricted local directory. Existing large releases remain at the paths in releases.json. Keep them in place. Do not distribute the backup. No physical app database was extracted.')
print(comparison)


