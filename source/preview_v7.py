"""Asset-only old/new animation comparison, not captured Godot gameplay."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import math
R=Path(__file__).resolve().parents[1]
old=R.parent/'Echoes_Sentinel_Lab_v006_recovery'
new=R
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',15)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
def img(root,state,i):
    a=Image.open(root/'assets'/'frames'/f'{state}_{i}.png').convert('RGBA')
    if a.size!=(200,160):a=a.resize((200,160),Image.Resampling.NEAREST)
    return a
frames=[]
for t in range(90):
    im=Image.new('RGB',(800,440),'#111d28');d=ImageDraw.Draw(im)
    d.text((12,8),'ASSET ANIMATION COMPARISON — not gameplay capture',font=font,fill='#cbdce4')
    for row,root in enumerate([old,new]):
        y=34+row*202;d.rectangle((0,y,799,y+196),fill='#0c1721')
        d.text((12,y+7),('0.0.6 previous' if row==0 else '0.0.7 new descent / running landing'),font=font,fill='#e9cf9b')
        d.line((0,y+184,799,y+184),fill='#476275',width=1)
        # Same presentation timing and trajectory, compare asset poses without exaggerating physics.
        if t<18:state='run';idx=(t//3)%6;air=0
        elif t<42:state='forward_flip';idx=min(11,(t-18)//2);a=(t-18)/44;air=85*math.sin(math.pi*a)
        elif t<62:
            a=(t-18)/44;air=85*math.sin(math.pi*a)
            state='fall' if row==0 else 'air_descend';idx=0 if row==0 else min(5,3+(t-42)//6)
        elif t<76:state='land_seq' if row==0 else 'land_run';idx=min(5,(t-62)//2);air=0
        else:state='run';idx=((t-76)//3+1)%6;air=0
        a=img(root,state,idx)
        x=85+int(t*6.4);p=(x-100,round(y+184-air-160))
        im.paste(a,p,a)
        d.text((600,y+13),state.replace('_',' ').upper(),font=small,fill='#afc5cd')
    frames.append(im)
frames[0].save(R.parent/'Echoes_of_Silence_0.0.7_Animation_Comparison.gif',save_all=True,append_images=frames[1:],duration=34,loop=0,optimize=True)
