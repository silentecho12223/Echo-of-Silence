"""Offline asset/geometry composition; not an in-engine screenshot."""
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
from pathlib import Path
import math
R=Path(__file__).resolve().parents[1];D=R/'assets/expedition'
N=Image.Resampling.NEAREST
FONT='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';BOLD='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def font(s,b=False):return ImageFont.truetype(BOLD if b else FONT,s)
out=Image.new('RGB',(1920,1230),'#101b23');d=ImageDraw.Draw(out)
d.text((35,23),'E C H O E S   O F   S I L E N C E   /   0.0.17',font=font(32,True),fill='#d5bc90')
d.text((35,67),'THE DEPTHS BELOW  •  Original production artwork and actual layout geometry  •  Offline composition',font=font(21),fill='#a5b6bd')
scenes=[
 ('cistern','01  THE CISTERN','A vertical obstacle to remember',960,260,[(245,258,155),(380,205,220),(465,105,200)],[(55,310,'door',54,82),(140,310,'station',32,60),(550,105,'door',54,82),(905,310,'door',54,82)],(388,205,'idle_0'),None),
 ('gallery','02  HYDRAULIC GALLERY','New traversal ability guarded by living creatures',1320,680,[(190,258,120),(360,218,190),(600,255,130),(825,252,110),(835,151,190),(1050,258,160)],[(930,310,'vent',32,8),(1140,310,'impulse',62,47),(1260,310,'door',54,82),(976,151,'impulse',62,47)],(1030,310,'run_fire_4'),(1100,247)),
 ('archive','03  MEMORY ARCHIVE','The environment shifts from tension to discovery',1180,540,[(200,255,130),(330,202,165),(490,100,175),(670,158,125),(850,205,170)],[(920,205,'memory',68,58),(1115,310,'door',54,82)],(882,205,'idle_2'),(795,152))]
def paste_asset(im,asset,x,y,w,h):
 a=asset.resize((round(w*1.4),round(h*1.4)),N)
 im.paste(a,(round(x*1.4),round(y*1.4)),a if a.mode=='RGBA' else None)
def scene(args):
 room,title,sub,w,cx,ledges,props,player,enemy=args
 bg=Image.open(D/f'{room}.png').convert('RGB');sw=bg.height*640/360
 u=max(0,min(bg.width-sw,(bg.width-sw)*.22+cx*.68*sw/640))
 im=bg.crop((round(u),0,round(u+sw),bg.height)).resize((896,504),N)
 # foreground art crops anchored to floor geometry, with same textures as project
 ground=Image.open(R/'assets/ground_ruins.png').convert('RGB')
 g=ground.crop((round(cx/w*ground.width),0,round(min(w,cx+640)/w*ground.width),ground.height)).resize((896,70),N);im.paste(g,(0,434))
 rocks=[Image.open(R/f'assets/rocks/rock_{i}.png').convert('RGBA') for i in range(8)]
 for start,y,length in ledges:
  if start+length<cx or start>cx+640:continue
  for j in range(2 if length>150 else 1):
   px=start+length*(.27+.48*j)-cx
   off=int((start*7+j*127)%(ground.width-100))
   col=ground.crop((off,0,off+100,ground.height)).resize((35,round((310-y-12)*1.4)),N)
   col=ImageEnhance.Brightness(col).enhance(.36)
   im.paste(col,(round(px*1.4-17),round((y+12)*1.4)))
 for start,y,length in ledges:
  if start+length<cx or start>cx+640:continue
  paste_asset(im,rocks[start%8],start-cx-3,y-3,length+6,28)
  for j in range(math.ceil(length/35)):paste_asset(im,rocks[(start+j)%8],start-cx+j*length/math.ceil(length/35)-3,y-4-j%3,38,20+j%4*2)
 for x,y,k,pw,ph in props:paste_asset(im,Image.open(D/f'{k}.png').convert('RGBA'),x-cx-pw/2,y-ph,pw,ph)
 if enemy:
  x,y=enemy;paste_asset(im,Image.open(D/'drifter_04.png'),x-cx-38,y-21,76,42)
 x,y,pose=player;paste_asset(im,Image.open(R/f'assets/combat_v12/{pose}.png').convert('RGBA'),x-cx-50,y-80,100,80)
 di=ImageDraw.Draw(im);di.rectangle((0,0,895,47),fill='#111c27');di.text((15,7),'A U R E L I O N   /   '+title[4:],font=font(15,True),fill='#d4b98a');di.text((15,29),'SHIELD',font=font(11),fill='#d6e1e6');di.rectangle((88,34,215,39),fill='#93d9e6');di.text((245,29),'SUIT',font=font(11),fill='#d6e1e6');di.rectangle((293,34,420,39),fill='#d4b98a')
 return im
for i,args in enumerate(scenes):
 col=i%2;row=i//2;x=35+col*930;y=118+row*550
 out.paste(scene(args),(x,y));d.text((x,y+510),args[1]+'  /  '+args[2],font=font(20),fill='#e1d5bb')
# Actual original graph schematic and mechanics, not a game image.
x=965;y=668
d.rectangle((x,y,x+896,y+504),fill='#152630',outline='#59727b',width=2)
d.text((x+28,y+23),'THE CONNECTED WORLD',font=font(28,True),fill='#d5bc90')
d.text((x+28,y+63),'Discover  →  receive  →  return  →  transform',font=font(21),fill='#a9c2c7')
nodes={'shore':(x+137,y+240),'cistern':(x+395,y+240),'gallery':(x+690,y+240),'archive':(x+395,y+134)}
for a,b,color in [('shore','cistern','#79b5bb'),('cistern','gallery','#79b5bb'),('cistern','archive','#c3a175'),('archive','gallery','#c3a175')]:d.line((nodes[a],nodes[b]),fill=color,width=4)
for k,p in nodes.items():
 xx,yy=p;d.rectangle((xx-100,yy-27,xx+100,yy+27),fill='#233f4a',outline='#749ca3',width=2);d.text(p,k.upper(),font=font(20,True),anchor='mm',fill='#e0e7e3')
d.text((x+28,y+320),'IMPULSE   •   second jump anywhere',font=font(22),fill='#8fd6e2')
d.text((x+28,y+359),'MEMORY   •   charged cannon / +20 integrity',font=font(22),fill='#d8bf8b')
d.text((x+28,y+398),'LATTICE   •   optional shield efficiency',font=font(22),fill='#8fd6e2')
d.text((x+28,y+451),'New rooms, persistent anchors, recovered records, gated shortcut.',font=font(17),fill='#adbfc4')
out.save(R.parent/'Echoes_of_Silence_0.0.17_The_Depths_Preview.png')
