from PIL import Image,ImageDraw
from pathlib import Path
import sys
folder=Path('docs/qa/screenshots')/sys.argv[1]
paths=sorted(folder.glob('*.png'))
for ix in range(0,len(paths),20):
 out=Image.new('RGB',(1000,4*414),'#333333')
 draw=ImageDraw.Draw(out)
 for i,p in enumerate(paths[ix:ix+20]):
  img=Image.open(p)
  img.thumbnail((198,390))
  x=i%5*200;y=i//5*414
  out.paste(img,(x,y))
  draw.text((x,y+390),p.stem,fill='white')
 out.save(folder.parent/(folder.name+str(ix//20)+'.jpg'),quality=90)
