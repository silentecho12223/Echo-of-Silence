from PIL import Image,ImageDraw
from pathlib import Path
import random, math
out=Path('assets/presentation');out.mkdir(exist_ok=True)
S=2
def frame(name,w,h,notch=5):
    im=Image.new('RGBA',(w*S,h*S));d=ImageDraw.Draw(im);r=random.Random(w+h)
    pts=[(notch,0),(w-notch,0),(w,notch),(w,h-notch),(w-notch,h),(notch,h),(0,h-notch),(0,notch)]
    d.polygon([(x*S,y*S) for x,y in pts],fill=(9,19,27,243),outline=(83,104,111,255),width=2)
    for y in range(3,h-3):
        for x in range(4,w-4):
            if r.random()<.16:
                d.point((x*S+r.randrange(2),y*S+r.randrange(2)),fill=r.choice([(28,43,48,180),(49,60,61,180),(15,31,38,230)]))
    d.line([(notch*S,2),(w*S-notch*S,2)],fill='#a39270',width=1)
    d.line([(notch*S,(h-2)*S),(w*S-notch*S,(h-2)*S)],fill='#223f48',width=2)
    for x in [notch+2,w-notch-3]:
        for y in [4,h-5]:
            d.rectangle((x*S,y*S,x*S+2,y*S+2),fill='#a59368')
    im.save(out/(name+'.png'))
frame('health',226,37);frame('systems',176,37);frame('nav',218,37);frame('dialogue',616,88,9);frame('notice',430,31,5);frame('boss',290,26,5);frame('record',488,162,9)
# Distinct tiny engraved suit-system symbols: not copied from another UI.
colors=['#90d9e4','#c9ac79','#88c9d4','#e4cb7e','#9bbbcb','#acc399']
for k,name in enumerate(['shield','memory','impulse','charge','lattice','reserve']):
    im=Image.new('RGBA',(28,28));d=ImageDraw.Draw(im)
    d.polygon([(7,1),(21,1),(27,7),(27,21),(21,27),(7,27),(1,21),(1,7)],fill='#0b1b25',outline='#526773',width=2)
    c=colors[k]
    if name=='shield':d.polygon([(7,7),(14,4),(21,7),(20,16),(14,22),(8,16)],outline=c,width=2)
    elif name=='memory':
        d.polygon([(14,4),(21,14),(14,24),(7,14)],outline=c,width=2);d.line((14,8,14,20),fill=c,width=2)
    elif name=='impulse':
        for y in (5,13):d.line([(6,y+6),(14,y),(22,y+6)],fill=c,width=2)
    elif name=='charge':d.polygon([(15,4),(7,15),(13,15),(11,24),(22,11),(15,11)],fill=c)
    elif name=='lattice':
        for x in (7,14,21):d.line((x,6,x,22),fill=c,width=1)
        for y in (7,14,21):d.line((6,y,22,y),fill=c,width=1)
    else:
        d.rectangle((7,5,21,23),outline=c,width=2);d.rectangle((11,9,17,19),fill=c)
    im.save(out/(name+'.png'))
# Existing art cropped to portrait, preserve approved Sentinel.
for name,p in [('sentinel','assets/combat_v12/idle_0.png'),('custodian','assets/boss/boss_0.png')]:
    im=Image.open(p).convert('RGBA');b=im.getbbox();im=im.crop(b)
    w,h=im.size; im=im.crop((int(w*.12),0,int(w*.95),int(h*.47)))
    im.thumbnail((116,116),Image.Resampling.NEAREST)
    base=Image.new('RGBA',(124,124),(12,25,34,255));d=ImageDraw.Draw(base)
    for j in range(0,124,5):d.line((0,j,123,j),fill=(19,35,43,255))
    base.alpha_composite(im,((124-im.width)//2,(124-im.height)//2))
    d.rectangle((1,1,122,122),outline='#6d817f',width=2);base.save(out/(name+'.png'))
