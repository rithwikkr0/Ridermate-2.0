from pathlib import Path
import csv,re,json,collections
qa=Path('docs/qa')
lib=Path('flutter/lib')
items=[]; screens=[]; other=[]
def save(name, rows):
 with (qa/name).open('w',newline='',encoding='utf-8-sig') as out:
  csv.writer(out).writerows(rows)
for p in sorted(lib.rglob('*.dart')):
 text=p.read_text(encoding='utf8')
 src=p.relative_to(lib).as_posix()
 module=src.split('/')[1] if src.startswith('features/') else 'Shared'
 found=re.findall(r'class (\w+Screen)\s+extends\s+(?:StatefulWidget|StatelessWidget|ConsumerWidget)',text)
 count=0
 for i,line in enumerate(text.splitlines(),1):
  if line.strip().startswith('//'):continue
  for key in re.findall(r'\b(on(?:Tap|Pressed|LongPress|Changed|Submitted|Selected|Saved|FieldSubmitted|DoubleTap|Dismissed|TapDown|HorizontalDragEnd|VerticalDragEnd|Refresh|LongPressStart|PanUpdate|PageChanged|EditingComplete|Reorder|TapOutside))\s*:',line):
   items.append([module,src,i,key,'Review enabled state' if 'null' in line else 'Declared']);count+=1
  for key in re.findall(r'\b(GoRoute|StatefulShellBranch|FloatingActionButton|showDialog|showModalBottomSheet|showBottomSheet|PopupMenuButton|Tab|TabBar|TextField|TextFormField|StreamSubscription|Timer\.periodic|MethodChannel|EventChannel|BackgroundService|http\.\w+|_client\.\w+)\b',line):
   other.append([module,src,i,key])
 if found or p.name.endswith('_screen.dart'):
  choice='IMPROVE';why='Check input states and accessibility'
  for pat,action,reason in [
   ('achievement|leaderboard|challenge|social_feed|create_post|saved_post','HIDE','Keep social publishing and rewards outside primary navigation'),
   ('ride_hud|ride_story|export_share|personal_records|performance_trend|ai_|analytics_hub|ride_calendar|weather_details','MOVE','Direct prototype links to local records or an honest availability message'),
   ('journal|memor|friend|squad|route_planning','MERGE','Expose from Ride and keep individual data and links'),
   ('dashboard_screen|arrival_check|contact|ride_history|sos_countdown|handlebar','KEEP','Core riding, vehicle or emergency task')]:
   if re.search(pat,p.name):choice,why=action,reason;break
  screens.append([module,src,', '.join(found) or p.stem,count,choice,why])
save('CONTROLS.csv',[['Module','File','Line','Callback','Static status']]+items)
save('STRUCTURE.csv',[['Module','File','Line','Construct']]+other)
router=(lib/'core/router/app_router.dart').read_text(encoding='utf8')
db=(lib/'core/services/database_service.dart').read_text(encoding='utf8')
manifest=Path('flutter/android/app/src/main/AndroidManifest.xml').read_text(encoding='utf8')
api=[]
for p in Path('backend/app').rglob('*.py'):
 text=p.read_text(encoding='utf8')
 for m in re.finditer(r'@(?:router|app)\.(get|post|delete|put|patch)\("([^"]+)"',text):
  api.append([str(p),m[1],m[2]])
save('API.csv',[['File','Method','Path relative to router']]+api)
out={'screens':screens,'callbacks':len(items),'constructs':dict(collections.Counter(row[-1] for row in other)),
'routes':re.findall(r"path:\s*(AppRoutes\.\w+|'[^']+')",router),
'tables':sorted(set(re.findall(r'CREATE TABLE (?:IF NOT EXISTS )?(\w+)',db,re.I))),
'permissions':re.findall(r'uses-permission android:name="([^"]+)"',manifest),
'backend':len(api)}
(qa/'inventory.json').write_text(json.dumps(out,indent=2))
for filename in ['SCREEN_INVENTORY.md','FEATURE_INVENTORY.md']:
 p=qa/filename
 old=p.read_text(encoding='utf8').split('\n## Refinement build')[0]
 p.write_text(old+'\n## Refinement build\n\n'+str(len(screens))+' screen files and '+str(len(items))+' literal callbacks across lib. See CONTROLS.csv, STRUCTURE.csv, API.csv and inventory.json. Dynamic controls may repeat and callback counts are not distinct buttons.\n',encoding='utf8')
(qa/'RiderMate_Feature_Decisions.md').write_text('# Feature decisions\n\nThe catalogue records intended treatment. See the implementation report for verified changes. Existing data and routes remain in the source. No module was deleted.\n\n| Module | Screen | Decision | Reason |\n|---|---|---|---|\n'+''.join(f'| {m} | {s} | {decision} | {why} |\n' for m,src,s,n,decision,why in screens),encoding='utf8')
print(len(screens),len(items),len(api),len(out['tables']))
