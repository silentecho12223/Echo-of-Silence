"""Preview original sprite banks against a recorded runtime trace. Not a Godot render."""
from PIL import Image, ImageDraw, ImageFont, ImageOps
from pathlib import Path
import csv,subprocess,math
R=Path(__file__).resolve().parents[1]; prev=R.parent/'Echoes_Sentinel_Lab_v015'
trace=list(csv.DictReader(open(R/'source/motion_trace_v16.csv.txt')))
W,H=960,640
font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
fonts=[ImageFont.truetype(font,15),ImageFont.truetype(bold,20),ImageFont.truetype(font,17)]
N=Image.Resampling.NEAREST
pan=Image.open(R/'assets/panorama.png').convert('RGB')
ground=Image.open(R/'assets/ground_wreck.png').convert('RGB')
cache={}
def sprite(root,state,i,face):
 key=(root,state,i,face)
 if key not in cache:
  p=root/'assets/combat_v12'/f'{state}_{i}.png'
  if not p.exists():p=root/'assets/combat_v12'/'idle_0.png'
  a=Image.open(p).convert('RGBA')
  if face<0:a=ImageOps.mirror(a)
  a=a.resize((200,160),N)
  cache[key]=a
 return cache[key]
def scene(im,top,travel,f,root,state,pose,title,sub):
 d=ImageDraw.Draw(im)
 d.text((25,top+6),title,font=fonts[1],fill='#dfe8e9')
 d.text((935,top+9),sub,font=fonts[0],fill='#a7bac1',anchor='ra')
 x=int(250+travel*.38)%700
 bg=pan.crop((x,0,x+1100,520)).resize((910,200),N)
 im.paste(bg,(25,top+38))
 # common flat test strip; actual original terrain art scrolls beneath character.
 strip=Image.new('RGB',(910,68))
 g=ground.resize((1738,180),N)
 u=int(travel*2)%g.width
 strip.paste(g,( -u,0));strip.paste(g,(g.width-u,0))
 im.paste(strip,(25,top+221))
 a=sprite(root,state,pose,int(f['face']))
 off=0 if root==R else (160-a.getbbox()[3])
 im.paste(a,(W//2-100,top+222-160+off),a)
 d.rectangle((25,top+38,934,top+288),outline='#40525f',width=1)
 # Small floor contact scale with 24 logical-unit spacing.
 for i in range(25):
  tx=25+int((i*48-travel*2)%910)
  d.line((tx,top+225,tx,top+229),fill='#5f7980')
out=R.parent/'Echoes_of_Silence_0.0.16_Motion_Comparison.mp4'
ff=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','60','-i','-','-an','-c:v','libx264','-preset','fast','-crf','19','-pix_fmt','yuv420p','-movflags','+faststart',str(out)],stdin=subprocess.PIPE)
distance=0;last=float(trace[0]['x'])
for f in trace:
 x=float(f['x']);distance+=abs(x-last);last=x
 state=f['state'];pose=int(f['pose'])
 old_state='run_fire' if 'fire' in state else ('idle' if state=='idle' else 'run')
 old_index=int(distance/86*32)%32 if old_state!='idle' else pose%12
 im=Image.new('RGB',(W,H),'#101a24');d=ImageDraw.Draw(im)
 d.text((25,9),'ECHOES OF SILENCE  /  MOTION STUDY',font=fonts[1],fill='#d8c297')
 d.text((935,12),'Half-speed • same recorded movement',font=fonts[0],fill='#8fa7ae',anchor='ra')
 scene(im,35,x,f,prev,old_state,old_index,'0.0.15  •  Previous warped gait','Retimed from previous 32-frame bank')
 scene(im,331,x,f,R,state,pose,'0.0.16  •  Articulated gait',f"{state.upper().replace('_',' ')}  |  {abs(float(f['velocity'])):.0f} units/s")
 if int(f['frame'])==260:im.save('/tmp/v16-preview-frame.png')
 ff.stdin.write(im.tobytes())
ff.stdin.close()
assert ff.wait()==0
print(out)
