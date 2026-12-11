"""An isolated asset-timing preview, not a captured gameplay session."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[1]
A=ROOT/'assets'
P=ROOT.parent/'Echoes_of_Silence_Energy_Effects_Preview.gif'
sizes={'muzzle':(96,60,18,30),'bolt':(78,38,65,19),'shield_open':(84,104,24,52),'shield_live':(84,104,24,52),'shield_close':(84,104,24,52),'impact':(78,78,39,39),'hostile':(78,38,65,19)}
atlases={n:Image.open(A/'vfx'/f'{n}.png').convert('RGBA') for n in sizes}
def vfx(im,name,i,x,y,clip=0,flip=False):
 w,h,ax,ay=sizes[name]; col=i%6;row=i//6
 tile=atlases[name].crop((col*w,row*h,(col+1)*w,(row+1)*h))
 if flip:tile=tile.transpose(Image.Transpose.FLIP_LEFT_RIGHT);ax=w-ax
 elif clip:tile=tile.crop((clip,0,w,h));ax-=clip
 im.alpha_composite(tile,(round(x-ax),round(y-ay)))
def actor(im,name,i,x,y):
 fr=Image.open(A/'frames'/f'{name}_{i}.png').convert('RGBA');im.alpha_composite(fr,(x-75,y-120))
pan=Image.open(A/'panorama.png').convert('RGBA')
base=Image.new('RGBA',(720,247),'#172735')
for x in [0,360]:
 base.alpha_composite(pan.crop((350,100,710,324)),(x,23))
 d=ImageDraw.Draw(base);d.rectangle((x,186,x+359,246),fill='#172630')
 # Real ground texture section.
 tile=Image.open(A/'terrain_tile.png').convert('RGBA')
 base.alpha_composite(tile.crop((0,0,360,min(tile.height,61))),(x,186))
d=ImageDraw.Draw(base);d.rectangle((0,0,719,24),fill='#111e2a');d.text((10,6),'CANNON / PLASMA DISCHARGE',fill='#d4e9ef');d.text((370,6),'SHIELD / FIELD DEPLOY + REFLECT',fill='#d4e9ef');d.line((359,0,359,246),fill='#6e8793')
images=[]
# 30 fps, 2.6 second loop.
for f in range(78):
 t=f/30;im=base.copy()
 fire=t%.57
 pose=1 if fire<.009 else 2 if fire<.047 else 3 if fire<.092 else 4 if fire<.147 else 5 if fire<.205 else 0
 actor(im,'fire_seq' if fire<.25 else 'idle',pose if fire<.25 else int(t*2)%6,85,186)
 if fire<.18:vfx(im,'muzzle',min(11,int(fire/.18*12)),122,111)
 if fire<.25:
  x=122+fire*840
  vfx(im,'bolt',int(fire*36)%12,x,111,max(0,65-round(fire*840)-3))
 st=t-.28
 sx=447;sy=186;em=(sx+21,sy-49.5)
 if st<0:actor(im,'idle',int(t*2)%6,sx,sy)
 elif st<.22:
  actor(im,'shield_deploy',min(5,int(st/.22*6)),sx,sy)
  vfx(im,'shield_open',min(11,int(st/.22*12)),*em)
 elif st<1.72:
  actor(im,'shield_deploy',5,sx,sy);vfx(im,'shield_live',int((st-.22)*30)%24,*em)
  if .58<=st<.88:vfx(im,'hostile',int(st*36)%12,710-(st-.58)*760,em[1],flip=True)
  if .88<=st<1.06:vfx(im,'impact',min(11,int((st-.88)/.18*12)),em[0]+29,em[1])
  if .88<=st<1.20:vfx(im,'bolt',int((st-.88)*36)%12,em[0]+29+(st-.88)*690,em[1],max(0,65-round((st-.88)*690)-3))
 elif st<1.96:
  release=(st-1.72)/.24;actor(im,'shield_retract',min(5,int(release*6)),sx,sy)
  vfx(im,'shield_close',min(11,int(release*12)),*em)
 else:actor(im,'idle',int(t*2)%6,sx,sy)
 d=ImageDraw.Draw(im);d.text((10,229),'12-frame corona + animated wake',fill='#d0e1ec');d.text((370,229),'Formation / circulating energy / collapse',fill='#d0e1ec')
 images.append(im.convert('RGB'))
palette=images[0].quantize(colors=256); images=[im.quantize(palette=palette,dither=Image.Dither.NONE) for im in images]; images[0].save(P,save_all=True,append_images=images[1:],duration=33,loop=0,optimize=True)
print(P)
