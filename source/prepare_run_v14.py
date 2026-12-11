from pathlib import Path
from PIL import Image
import numpy as np,ast
from scipy.ndimage import label,binary_propagation
R=Path(__file__).resolve().parents[1]
for node in ast.parse((R/'source/prepare_art_v12.py').read_text()).body:
 if isinstance(node,ast.FunctionDef) and node.name=='extract':exec(compile(ast.Module(body=[node],type_ignores=[]),'<extract>','exec'))
for name in ['run','run_fire']:
 loc=R/'reference'/('Sentinel-'+name.replace('_','')+'-v14.png')
 if not loc.exists():continue
 sheet=Image.open(loc)
 poses=[extract(sheet,i%4,i//4) for i in range(8)]
 scale=238/max(p.height for p in poses)
 for i,p in enumerate(poses):
  a=np.asarray(p);ys,xs=np.where(a[:max(8,int(p.height*.17)),:,3]>128)
  # Helmet center consistent across frames, common scale rather than per-frame resizing.
  head_x=float(np.median(xs)) if len(xs) else p.width*.65
  p=p.resize((round(p.width*scale),round(p.height*scale)),Image.Resampling.NEAREST)
  out=Image.new('RGBA',(400,320))
  x=round(219-head_x*scale);x=max(0,min(400-p.width,x))
  out.alpha_composite(p,(x,317-p.height))
  for j in range(2):out.save(R/'assets/combat_v12'/f'{name}_{i*2+j}.png')
