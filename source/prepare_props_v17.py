from PIL import Image,ImageEnhance
from pathlib import Path
import numpy as np,math
R=Path(__file__).resolve().parents[1];D=R/'assets/expedition'
im=Image.open(R/'reference/Depths_Props_Atlas.png').convert('RGBA')
names=['door','station','impulse','memory','vent','drifter_base']
for i,name in enumerate(names):
 x=i%3*512;y=i//3*512
 a=im.crop((x,y,x+512,y+512))
 ar=np.array(a)
 # Remove faint generated background haze, preserve object's opaque silhouette.
 alpha=ar[:,:,3];alpha[alpha<40]=0
 a=Image.fromarray(ar);a=a.crop(a.getbbox())
 a.save(D/f'{name}.png')
 if name=='drifter_base':
  # Animate the original wings about the torso, preserving the armored central shell and embedded sensor.
  w,h=a.size;arr=np.array(a)
  for ix in range(12):
   phase=math.tau*ix/12
   out=np.zeros_like(arr)
   yy=np.arange(h)
   for col in range(w):
    f=max(0,(abs(col-(w-1)/2)-w*.13)/(w*.37))
    # vertical bending localized to the outer fin membrane
    shift=round(f**1.25*(10+23*math.sin(phase+f*.8)))
    sy=yy+shift
    mask=(sy>=0)&(sy<h)
    out[mask,col]=arr[sy[mask],col]
   Image.fromarray(out).save(D/f'drifter_{ix:02d}.png')
print({p.name:Image.open(p).size for p in D.glob('*.png')})
