from openpyxl import load_workbook
from glob import glob
from zipfile import ZipFile,ZIP_DEFLATED
import re,os
for p in glob('0[23]*/*.xlsx'):
 with ZipFile(p) as old,ZipFile(p+'.tmp','w',ZIP_DEFLATED) as new:
  for k in old.namelist():
   data=old.read(k)
   if re.match('xl/worksheets/sheet[0-9]+.xml$',k):
    s=data.decode()
    if 'state="frozen"' not in s:
     m=re.search(r'<((?:\w+:)?)sheetView\b([^>]*?)(/?)>',s)
     if m:
      a=m[1];s=s[:m.start()]+f'<{a}sheetView{m[2]}><{a}pane ySplit="2" topLeftCell="A3" activePane="bottomLeft" state="frozen"/>'+(f'</{a}sheetView>' if m[3] else '')+s[m.end():]
    data=s.encode()
   new.writestr(k,data)
 w=load_workbook(__import__('io').BytesIO(open(p+'.tmp','rb').read()),data_only=True)
 print(p,w.active.freeze_panes,len(w.active.tables))
 assert all(s.freeze_panes=='A3' for s in w)
 if len(w.sheetnames)==13:
  for i,(q,u) in enumerate([(0,0),(5,10),(20,30),(50,100)]):
   rev=(q*3825+u*100)*6
   assert list(w.worksheets[11].values)[2+i][3:]==(q*6,u*600,rev,q*2750*6,rev-q*2750*6-150000)
  cash=150000
  for i in range(12):
   sales=79500 if i>=6 else 0
   costs=10000+30000*(i==0)+55000*(i>=6)
   assert list(w.worksheets[8].values)[2+i][1:]==(cash,sales,costs,cash+sales-costs)
   cash+=sales-costs
  assert all(w.active['B'+str(j)].value==0 for j in [7,8,9])
  assert w.worksheets[10]['B4'].value==123
  src=load_workbook(p)
  forms=[(s.title,c.coordinate) for s in src for row in s for c in row if c.data_type=='f']
  assert all(w[s][c].value is not None and w[s][c].data_type!='e' for s,c in forms)
  print(len(forms),'formulas checked for cached results')
 else: assert all(len(s.tables)==1 for s in w)
 os.replace(p+'.tmp',p)
