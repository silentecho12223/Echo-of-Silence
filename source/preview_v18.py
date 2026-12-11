"""Offline composition from production sprites and runtime layout. Not a GPU screenshot."""
from pathlib import Path
import math
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
R=Path(__file__).resolve().parents[1];A=R/'assets';P=A/'presentation';E=A/'expedition';N=Image.Resampling.NEAREST
S=1.5
FONT='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';BOLD='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def font(s,b=False):return ImageFont.truetype(BOLD if b else FONT,round(s*S))
def box(im,x,y,w,h,c):ImageDraw.Draw(im).rectangle([round(x*S),round(y*S),round((x+w)*S)-1,round((y+h)*S)-1],fill=c)
def text(im,s,x,y,size=10,c='#dbe5e7',bold=False):ImageDraw.Draw(im).text((round(x*S),round(y*S)),s,font=font(size,bold),fill=c,anchor='ls')
def paste(im,asset,x,y,w,h):
 a=Image.open(asset).convert('RGBA') if not isinstance(asset,Image.Image) else asset.convert('RGBA')
 a=a.resize((max(1,round(w*S)),max(1,round(h*S))),N);im.paste(a,(round(x*S),round(y*S)),a)
def bar(im,x,y,w,n,ratio,c):
 for i in range(n):
  w0=w/n;box(im,x+i*w0,y,w0-1,6,'#293b43')
  a=max(0,min(1,ratio*n-i))
  if a:box(im,x+i*w0,y,(w0-1)*a,6,c);box(im,x+i*w0,y,(w0-1)*a,1,'#d9e8d6')
def hud(im,room,player,world,hp=112,maxhp=140,shield=79,icons=('impulse','charge','lattice')):
 for key,x,w in [('health',5,226),('systems',235,176),('nav',415,218)]:paste(im,P/(key+'.png'),x,3,w,37)
 gold='#d4bc86';blue='#8ad9e6'
 text(im,'INTEGRITY',15,15,9,gold);text(im,f'{hp:03d} / {maxhp:03d}',144,16,11);bar(im,15,20,205,20,hp/maxhp,gold);text(im,'SUIT VITALS',15,35,7,'#8ba0a8');text(im,f'CORE +{maxhp-100}',161,35,8,gold)
 paste(im,P/'shield.png',244,10,12,12);text(im,'FIELD',261,16,9,blue);text(im,f'{shield:03d}',369,16,10);bar(im,246,21,154,16,shield/100,blue)
 for j,k in enumerate(icons):paste(im,P/(k+'.png'),246+17*j,29,12,12)
 text(im,'AURELION   /   DEPTHS',426,14,9,gold);text(im,room,426,26,11)
 for n in range(math.ceil(world/160)):box(im,426+n*9,31,8,4,gold if n==int(player/160) else ('#638b95' if n<player/160 else '#283942'))
def scene(room,world,cx,ledges,player,pose='idle_0',boss=False,dialogue=False,props=(),enemy=None):
 bg=Image.open(E/(room+'.png')).convert('RGB');sw=bg.height*640/360;u=(bg.width-sw)*(.07+.86*cx/(world-640));im=bg.crop((int(u),0,int(u+sw),bg.height)).resize((round(640*S),round(360*S)),N)
 ground=Image.open(E/'pressure_terrain.png').convert('RGBA')
 for i in range(math.ceil(world/430)):paste(im,ground,i*430-cx,305,430,55)
 rock=[Image.open(A/'rocks'/f'rock_{i}.png').convert('RGBA') for i in range(8)]
 base=Image.open(A/'ground_ruins.png').convert('RGB')
 for x,y,w in ledges:
  if x+w<cx or x>cx+640:continue
  for j in range(2 if w>150 else 1):
   p=x+w*(.27+.48*j)-cx;off=int((x*7+j*127)%(base.width-100));col=ImageEnhance.Brightness(base.crop((off,0,off+100,base.height))).enhance(.4)
   paste(im,col,p-12,y+12,25,310-y-12)
  paste(im,rock[x%8],x-cx-3,y-3,w+6,28)
  for j in range(math.ceil(w/35)):paste(im,rock[(x+j)%8],x-cx+j*w/math.ceil(w/35)-3,y-4-j%3,38,20+j%4*2)
 for i in range(0,world,37):
  xx=i+(i*1.43)%12
  if -28<=xx-cx<=670:paste(im,rock[(i//37)%8],xx-cx-8,305,19+i%23,17)
 for x,y,k,w,h in props:paste(im,E/(k+'.png'),x-cx-w/2,y-h,w,h)
 if enemy:paste(im,E/'drifter_04.png',enemy[0]-cx-38,enemy[1]-21,76,42)
 if boss:
  atlas=Image.open(E/'weighmaster_motion.png');sprite=atlas.crop((7*448,284,8*448,568))
  paste(im,sprite,830-cx-112,168,224,142)
 x,y=player;im0=Image.open(A/'combat_v12'/(pose+'.png'));paste(im,im0,x-cx-im0.width/8,y-im0.height/4,im0.width/4,im0.height/4)
 hud(im,{'conduit':'PRESSURE CONDUIT','weighhouse':'THE WEIGHHOUSE','houses':'THE LOWER HOUSES'}[room],player[0],world,112 if boss else 140,140,74 if boss else 100,('impulse','charge','lattice','reserve','memory') if room=='houses' else ('impulse','charge','lattice','memory'))
 if boss and not dialogue:
  paste(im,P/'boss.png',175,43,290,26);text(im,'THE WEIGHMASTER',185,54,10,'#d4bc86');text(im,'WARNING',365,54,8,'#8ad9e6');bar(im,185,59,270,24,.67,'#d4bc86')
 if dialogue:
  box(im,0,0,640,37,'#080f19');paste(im,P/'dialogue.png',12,269,616,88);paste(im,P/'weighmaster.png',23,281,62,62)
  text(im,'WEIGHMASTER',98,287,11,'#d4bc86');text(im,'A reserve cannot be spent. It must be sufficient.',98,306,13)
  for i in range(6):box(im,99+i*5,344,3,3,'#d4bc86' if i<2 else '#364a54')
  text(im,'ENTER / START  ·  CONTINUE',440,346,9,'#d4bc86')
 return im
scenes=[
 ('Pressure Conduit / optional reserve and guardian','conduit',1440,365,[(245,255,145),(395,202,160),(535,154,235),(845,248,150),(1095,201,165)],(670,154),'aim_hold_3',False,False,[(746,154,'memory',68,58)],(820,263)),
 ('Weighmaster / phase-two encounter','weighhouse',1140,300,[(280,250,110),(500,242,120)],(455,310),'aim_hold_3',True,False,[],None),
 ('The Lower Houses / restored water and distant hope','houses',1180,540,[(285,255,145),(460,215,160),(710,255,145),(910,205,170)],(970,205),'idle_0',False,False,[(988,205,'memory',68,58),(1060,310,'station',32,60)],None),
 ('Animated dialogue presentation / original portrait sprites','weighhouse',1140,300,[(280,250,110),(500,242,120)],(455,310),'idle_0',True,True,[],None)]
out=Image.new('RGB',(2000,1250),'#0c151d');d=ImageDraw.Draw(out)
d.text((28,22),'E C H O E S   O F   S I L E N C E   /   0.0.18',font=ImageFont.truetype(BOLD,32),fill='#d4bc86')
d.text((28,66),'THE MEASURE OF MERCY   •   Production assets + layout geometry   •   Offline composition, not a live screenshot',font=ImageFont.truetype(FONT,20),fill='#a8b9c1')
for i,(name,*args) in enumerate(scenes):
 x=28+(i%2)*984;y=110+(i//2)*570
 out.paste(scene(*args),(x,y));d.text((x,y+545),name,font=ImageFont.truetype(FONT,19),fill='#d7e2e3')
out.save(R.parent/'Echoes_of_Silence_0.0.18_Visual_Preview.png')
