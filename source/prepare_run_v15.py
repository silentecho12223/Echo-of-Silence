"""Nearest-neighbour single-source motion warps; no crossfading/duplicate limbs."""
from pathlib import Path
import ast,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter,shift,zoom,map_coordinates,label
R=Path(__file__).resolve().parents[1];folder=R/'assets/combat_v12'
for node in ast.parse((R/'source/prepare_art_v12.py').read_text()).body:
 if isinstance(node,ast.FunctionDef) and node.name in ('features','field'):
  exec(compile(ast.Module(body=[node],type_ignores=[]),'<flow>','exec'))
for name in ('run','run_fire'):
 ims=[np.array(Image.open(R/'source/run_keyframes'/f'{name}_{i*2}.png').convert('RGBA')) for i in range(8)]
 yy,xx=np.indices((320,400),dtype=float)
 for i,a in enumerate(ims):
  b=ims[(i+1)%8]
  fdy,fdx=field(a,b);gdy,gdx=field(b,a)
  for j in range(4):
   q=j/4
   if j==0:out=a
   else:
    im,dy,dx,t=(a,fdy,fdx,q) if q<.5 else (b,gdy,gdx,1-q)
    # Preserve upper-body geometry and avoid ghosting. Nearest source only.
    weight=np.clip((yy-95)/70,0,1)*.70+.30
    out=np.stack([map_coordinates(im[:,:,c],[yy-dy*t*weight,xx-dx*t*weight],order=0,mode='constant',cval=0,prefilter=False) for c in range(4)],-1)
   Image.fromarray(out).save(folder/f'{name}_{i*4+j}.png')
