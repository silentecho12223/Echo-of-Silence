"""Extract original generated three-zone terrain, held/air aim, and Veilback sprite atlas.
The source images are the built-in image generation outputs. Preserve native cluster art,
remove connected near-black exterior, align sprites using measured support points.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import binary_propagation,label
R=Path(__file__).resolve().parents[1]
A=R/'assets'; F=R/'reference'
terrain=Image.open(F/'Aurelion-ground-v12.png').convert('RGB')
for i,n in enumerate(['ground_wreck','ground_shore','ground_ruins']):
 y=round(i*terrain.height/3);end=round((i+1)*terrain.height/3)
 terrain.crop((0,y,terrain.width,end)).save(A/(n+'.png'))

def extract(im,x,y):
 w,h=im.size
 cell=im.crop((round(x*w/4),round(y*h/2),round((x+1)*w/4),round((y+1)*h/2))).convert('RGB')
 a=np.array(cell)
 dark=np.max(a,axis=2)<19
 seed=np.zeros_like(dark);seed[0]=dark[0];seed[-1]=dark[-1];seed[:,0]=dark[:,0];seed[:,-1]=dark[:,-1]
 outside=binary_propagation(seed,mask=dark)
 mask=~outside
 lab,n=label(mask)
 counts=np.bincount(lab.ravel());counts[0]=0
 mask=counts[lab]>20
 rgba=np.dstack([a,np.where(mask,255,0).astype(np.uint8)])
 p=Image.fromarray(rgba)
 return p.crop(p.getbbox())

def place(im,height,canvas,center=None,bottom=1):
 s=height/im.height
 im=im.resize((round(im.width*s),height),Image.Resampling.NEAREST)
 if im.width>canvas[0]-4:
  im=im.resize((canvas[0]-4,round(im.height*(canvas[0]-4)/im.width)),Image.Resampling.NEAREST)
 out=Image.new('RGBA',canvas)
 # For Sentinel center on the body not the draping cape. Enemy uses bbox center.
 if center is not None:
  xx=round(canvas[0]*.5-im.width*center)
 else:xx=(canvas[0]-im.width)//2
 xx=max(0,min(canvas[0]-im.width,xx))
 out.alpha_composite(im,(xx,canvas[1]-im.height-bottom))
 return out
combat=Image.open(F/'Sentinel-held-air-fire-v12.png')
folder=A/'combat_v12';folder.mkdir(exist_ok=True)
for y,name in enumerate(['aim_hold','air_fire']):
 for i in range(4):
  im=extract(combat,i,y)
  # Maintain human scale relative to prior 2x art: new standing body ~64 logical pixels.
  height=250 if y==0 else [249,224,235,248][i]
  out=place(im,height,(400,320),.60,3 if y==0 else 12)
  out.save(folder/f'{name}_{i}.png')
  print(name,i,'generated crop',im.size,'retained visible',out.getbbox())
enemy=Image.open(F/'Veilback-atlas-v12.png')
folder=A/'veilback';folder.mkdir(exist_ok=True)
for y in range(2):
 for x in range(4):
  i=y*4+x; im=extract(enemy,x,y)
  out=place(im,[220,220,220,220,215,232,222,235][i],(520,260),None,1)
  a=np.array(out); lab,n=label(a[:,:,3]>0); counts=np.bincount(lab.ravel());counts[0]=0
  keep=counts>=max(12,counts.max()*.015);a[~keep[lab]]=0
  Image.fromarray(a).save(folder/f'veilback_{i}.png')
print('New terrain pixels',terrain.width*terrain.height)
# Extra high-resolution aim variants, running-fire and idle sprite patterns.
angle=Image.open(F/'Sentinel-air-angle-v12.png')
folder=A/'combat_v12'
for y,name in enumerate(['air_diag','air_up']):
 for i in range(4):
  im=extract(angle,i,y)
  out=place(im,[250,235,222,250][i],(400,320),.60,12)
  out.save(folder/f'{name}_{i}.png')
# Run-fire atlas has 3 rows, run-fire cycle and idle breathing.
def extract_rows(im,x,y,rows):
 w,h=im.size
 # use common extractor on a padded single row doubled vertically
 row=im.crop((0,round(y*h/rows),w,round((y+1)*h/rows)))
 tmp=Image.new('RGB',(w,row.height*2));tmp.paste(row,(0,0))
 return extract(tmp,x,0)
# Render genuine additional samples of movement using optical-flow interpolation,
# strictly nearest pixel re-sampling. Keep all source keyframes unchanged.
from scipy.ndimage import gaussian_filter,shift,zoom,map_coordinates,binary_dilation
def features(a):
 a=a.astype(np.float32)/255
 alpha=a[:,:,3]
 return np.stack([alpha*.95,a[:,:,:3].mean(-1)*alpha,(a[:,:,2]-a[:,:,0])*alpha*.5],-1)
def field(a,b):
 aa=features(a)[::4,::4];bb=features(b)[::4,::4]
 h,w=aa.shape[:2];best=np.full((h,w),1e5,np.float32);dy=np.zeros((h,w),np.float32);dx=dy.copy()
 for y in range(-5,6):
  for x in range(-5,6):
   m=shift(bb,(-y,-x,0),order=0,mode='constant',prefilter=False)
   cost=gaussian_filter(((aa-m)**2).sum(-1),2)+.00055*(x*x+y*y)
   mask=cost<best;best[mask]=cost[mask];dy[mask]=y;dx[mask]=x
 return zoom(gaussian_filter(dy,1),4,order=1)*4,zoom(gaussian_filter(dx,1),4,order=1)*4
def between(a,b,steps):
 fy,fx=field(a,b);gy,gx=field(b,a)
 yy,xx=np.indices(a.shape[:2],dtype=float)
 out=[]
 for q in steps:
  def warp(im,y,x,v):
   return np.stack([map_coordinates(im[:,:,c],[yy-y*v,xx-x*v],order=0,mode='constant',cval=0,prefilter=False) for c in range(4)],-1)
  wa=warp(a,fy,fx,q);wb=warp(b,gy,gx,1-q)
  if q>.5:wa,wb=wb,wa
  fill=(wa[:,:,3]<10)&(wb[:,:,3]>127)&binary_dilation(wa[:,:,3]>127,iterations=2)
  wa[fill]=wb[fill];out.append(wa)
 return out
def cycle(name,ims,steps):
 frames=[]
 for i,a in enumerate(ims):
  frames.append(a)
  frames.extend(between(a,ims[(i+1)%len(ims)],steps))
 for i,a in enumerate(frames):
  Image.fromarray(a).save(folder/f'{name}_{i}.png')
 print(name,len(frames),flush=True)
motion=Image.open(F/'Sentinel-runfire-idle-v12.png')
for name,cells,steps in [('run_fire',[(x,y) for y in range(2) for x in range(4)],[.5]),('idle',[(x,2) for x in range(4)],[1/3,2/3])]:
 ims=[]
 for i,(x,y) in enumerate(cells):
  im=extract_rows(motion,x,y,3)
  # Keep crouched running height, body center offset instead of cape-center.
  ims.append(np.array(place(im,247 if name=='idle' else 238,(400,320),.61,3)))
 cycle(name,ims,steps)
run_path=F/'Sentinel-run-v12.png'
if run_path.exists():
 run=Image.open(run_path)
 ims=[np.array(place(extract(run,x,y),242,(400,320),.61,3)) for y in range(2) for x in range(4)]
 cycle('run',ims,[.5])
