"""Independent sprite motion for piston-driven limbs and aperture lighting.
The original art is never replaced by a generic geometric creature."""
import numpy as np
from PIL import Image
from pathlib import Path
R=Path(__file__).resolve().parents[1]/'assets/expedition'
im=Image.open(R/'weighmaster.png').convert('RGBA').resize((448,284),Image.Resampling.NEAREST)
a=np.array(im);h,w=a.shape[:2];Y,X=np.mgrid[:h,:w];cx=w*.5;cy=h*.43
# Both lateral assemblies flex, but the central frame and planted legs stay still.
arm=np.clip((np.abs(X-cx)-w*.20)/(w*.17),0,1)*np.clip((Y-h*.15)/(h*.24),0,1)
# Weight/piston movement is more pronounced below the shoulder.
arm*=np.clip((h*.98-Y)/(h*.12),0,1)
core=np.exp(-(((X-cx)/(w*.115))**2+((Y-cy)/(h*.13))**2)*2)
atlas=Image.new('RGBA',(w*8,h*4))
for row,mode in enumerate(['guard','warning','exposed','sweep']):
 for frame in range(8):
  p=frame/7
  if mode=='guard': lift=3*np.sin(p*np.pi*2);spread=1.5*np.sin(p*np.pi*2);light=.04+.04*np.sin(p*np.pi*2)
  elif mode=='warning':lift=18*p;spread=9*p;light=.10+.6*p
  elif mode=='exposed':lift=-7*np.sin(p*np.pi);spread=11*np.sin(p*np.pi);light=.45+.35*np.sin(p*np.pi*2)
  else:lift=28*np.sin(p*np.pi);spread=5*np.sin(p*np.pi);light=.16+.2*p
  sx=np.clip(np.rint(X-np.sign(X-cx)*arm*spread).astype(int),0,w-1)
  sy=np.clip(np.rint(Y+arm*lift).astype(int),0,h-1)
  b=a[sy,sx].copy()
  for ch,color in enumerate([255,221,128]):
   b[:,:,ch]=np.clip(b[:,:,ch]*(1-core*light*.6)+color*core*light*.6,0,255)
  atlas.paste(Image.fromarray(b),(frame*w,row*h))
atlas.save(R/'weighmaster_motion.png')
