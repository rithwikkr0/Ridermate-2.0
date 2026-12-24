from PIL import Image,ImageFont,ImageDraw,ImageOps
from pathlib import Path
import subprocess as sp, json,os,sys,textwrap
os.chdir(Path(__file__).resolve().parent)
timeline=json.loads(Path('storyboard.json').read_text(encoding='utf-8-sig'))
def font(sz,bold=False):
 return ImageFont.truetype(str(Path(os.environ['WINDIR'])/'Fonts'/('arialbd.ttf' if bold else 'arial.ttf')),sz)
def box(d,x,y,s,sz,maxwidth,colour='white',bold=False):
 f=font(sz,bold)
 line=''
 for token in s.split()+['']:
  trial=(line+' '+token).strip()
  if not token or d.textlength(trial,font=f)>maxwidth:
   assert d.textlength(line,font=f)<=maxwidth,line
   d.text((x,y),line,fill=colour,font=f)
   line=token;y+=int(sz*1.22)
  else:line=trial
 return y
def clock(t):return f'{t//60:02}:{t%60:02}'
def srt(t):return '00:'+clock(t)+',000'
orange='#FF853B'; sheet=Image.new('RGB',(1440,1080))
notes=['# RiderMate 2.0 | Narration and edit decisions','', 'Speak at a measured pace. Leave the final two seconds of each shot clear. Record one mono WAV per chapter at 48 kHz.','']
captions=[]; t=0; assets=[]
for i,(duration,label,headline,lines,clip,archive,words) in enumerate(timeline):
 k=f'{i+1:02}';voice='media/'+k+'.wav'
 assets.append((voice,duration,False))
 if clip:assets.append(('media/'+clip+'.mp4',duration,True))
 notes.extend([f'## {clock(t)} – {clock(t+duration)} | {headline}', '',f'{voice} • '+(clip+'.mp4' if clip else 'Graphic')+' • '+label,'',words,''])
 parts=words.split('. ')
 for j,p in enumerate(parts):
  start=t+round(duration*j/len(parts));end=t+round(duration*(j+1)/len(parts))
  captions.extend([str(len(captions)//4+1),srt(start)+' --> '+srt(end),textwrap.fill(p.rstrip('.')+'.',46),''])
 t+=duration
 im=Image.new('RGB',(1920,1080),'#101215');d=ImageDraw.Draw(im)
 d.rectangle((0,0,1920,12),fill=orange)
 box(d,100,75,'RIDER'+ 'MATE   /   2.0',36,680,orange,True)
 box(d,100,235,k+'    /    '+label.upper(),32,1000,orange,True)
 y=box(d,95,308,headline,82,1050,'white',True)+55
 for line in lines:
  d.ellipse((105,y+14,120,y+29),fill=orange)
  y=box(d,150,y,line,38,975,'#DBE1E8')+21
 assert y<933,(k,y)
 box(d,100,973,'AU-TBI     /     ALLIANCE UNIVERSITY                                         '+k+'   /   08',24,1020,'#B5B8BE',True)
 if clip:d.rounded_rectangle((1195,54,1810,1024),40,fill='#202327')
 else:
  for j,line in enumerate(['PHONE','REVIEW','ACTION'] if i!=5 else ['BUTTON','BLE','PHONE']):
   yy=246+j*200
   d.rounded_rectangle((1250,yy,1770,yy+126),22,fill='#24272C')
   box(d,1300,yy+34,line,48,450,orange,True)
   if j<2:d.line((1510,yy+126,1510,yy+200),fill=orange,width=6)
 im.save('edit/'+k+'.png')
 if archive:
  p=Path('../../flutter')/archive
  pic=ImageOps.contain(Image.open(p).convert('RGB'),(535,924));im.paste(pic,(1502-pic.width//2,540-pic.height//2))
 elif clip:box(d,1260,483,'Capture required',42,498,orange)
 d.rectangle((0,1010,1920,1080),fill='#963E0E')
 box(d,100,1020,'INTERNAL   /   ARCHIVE OR LAYOUT ONLY   /   NO LIVE FOOTAGE',34,1710,'white',True)
 sheet.paste(im.resize((480,270)),(480*(i%3),270*(i//3)))
sheet.save('internal_preview.jpg',quality=90)
Path('Narration.md').write_text('\n'.join(notes),encoding='utf8')
Path('captions.srt').write_text('\n'.join(captions),encoding='utf8')
print(t,'seconds')
if '--render' not in sys.argv:sys.exit()
bad=[]
for p,n,isvideo in assets:
 if not Path(p).is_file():bad.append(p);continue
 stream=json.loads(sp.check_output(['ffprobe','-v','error','-select_streams','v:0' if isvideo else 'a:0','-show_streams','-of','json',p]))['streams'][0]
 duration=float(stream['duration'])
 if (duration<n or stream['width']>=stream['height']) if isvideo else not (1<=duration<=n):bad.append(p)
if bad:sys.exit('Missing or invalid media: '+', '.join(bad))
cuts=[]
for i,(n,_,_,_,clip,*_) in enumerate(timeline):
 k=f'{i+1:02}';out=f'edit/{k}.mp4';cuts.append("file '"+k+".mp4'")
 cmd=['ffmpeg','-loglevel','error','-y','-loop','1','-framerate','30','-i','edit/'+k+'.png']
 filters='[0:v]format=yuv420p'
 if clip:
  cmd+=['-i','media/'+clip+'.mp4']
  filters='[1:v]scale=540:924:force_original_aspect_ratio=decrease:force_divisible_by=2,setsar=1[phone];[0:v][phone]overlay=1502-w/2:540-h/2'
 cmd+=['-i','media/'+k+'.wav','-filter_complex',filters+f',fade=in:d=0.35,fade=out:st={n-0.4}:d=0.4,format=yuv420p[v]','-map','[v]','-map',str(2 if clip else 1)+':a','-af','loudnorm=I=-16:TP=-2:LRA=10,apad','-ar','48000','-ac','2','-t',str(n),'-r','30','-c:v','libx264','-crf','18','-preset','veryfast','-c:a','aac',out]
 sp.run(cmd,check=True)
Path('edit/cuts.txt').write_text('\n'.join(cuts))
sp.run(['ffmpeg','-n','-f','concat','-safe','0','-i','edit/cuts.txt','-i','captions.srt','-map','0:v','-map','0:a','-map','1:s','-c','copy','-c:s','mov_text','-disposition:s:0','default','-movflags','+faststart','Review.mp4'],check=True)

