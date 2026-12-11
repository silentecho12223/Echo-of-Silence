from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import label, find_objects
root=Path(__file__).resolve().parents[1]
frames=root/'assets'/'frames';frames.mkdir(exist_ok=True)
rocks=root/'assets'/'rocks';rocks.mkdir(exist_ok=True)
counts={}
def clean(a,threshold=150):
    ar=np.asarray(a.convert('RGBA')).copy()
    mask=ar[:,:,3]>threshold
    labs,num=label(mask)
    for k,s in enumerate(find_objects(labs)):
        if s is not None and np.count_nonzero(labs[s]==k+1)<35: mask[labs==k+1]=False
    ar[:,:,3]=np.where(mask,255,0)
    a=Image.fromarray(ar)
    return a.crop(a.getbbox())
def atlas(file,names,bounds,scale):
    im=Image.open(root/'reference'/file)
    for y,row in enumerate(names):
        for x,n in enumerate(row):
            a=clean(im.crop((x*256,bounds[y],(x+1)*256,bounds[y+1])))
            a=a.resize((round(a.width*scale*4/3),round(a.height*scale*4/3)),Image.Resampling.NEAREST)
            alpha=a.getchannel('A')
            a=a.convert('RGB').quantize(colors=160,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGBA');a.putalpha(alpha)
            canvas=Image.new('RGBA',(200,160))
            align=.64
            if n in ['fire','shield']:align=.43
            elif n in ['up','updiag','fire_seq','run_fire','aim_fire','shield_deploy','shield_walk','shield_retract']:align=.55
            lift=5 if n=='run' and x in [2,3] else 0
            canvas.alpha_composite(a,(100-round(align*a.width),159-a.height-lift))
            idx=counts.get(n,0);counts[n]=idx+1
            canvas.save(frames/f'{n}_{idx}.png')
atlas('Sentinel-animation-atlas.png',[['idle']*6,['run']*6,['rise','apex','fall','land','fire','shield'],['start','brake','crouch','updiag','up','recover']],[0,265,503,748,1024],.465)
atlas('Sentinel-combat-atlas.png',[[n]*6 for n in ['fire_seq','run_fire','shield_deploy','shield_walk']],[0,260,500,770,1024],.465)
atlas('Sentinel-motion-atlas.png',[[n]*6 for n in ['jump_seq','land_seq','shield_retract','aim_fire']],[0,256,510,756,1024],.49)
im=Image.open(root/'reference'/'Aurelion-clear-panorama.png').convert('RGB')
im=im.resize((1278,720),Image.Resampling.NEAREST).crop((0,18,1278,558))
im.save(root/'assets'/'panorama.png')
t=Image.open(root/'reference'/'Aurelion-terrain-atlas.png').convert('RGBA')
for name,top,bottom in [('terrain_tile',0,330),('ledge_tile',330,550),('debris_tile',550,724)]:
    a=clean(t.crop((0,top,t.width,bottom)),110)
    a=a.resize((round(a.width*.64),round(a.height*.64)),Image.Resampling.NEAREST)
    a.save(root/'assets'/f'{name}.png')
t=Image.open(root/'reference'/'Aurelion-rock-atlas.png').convert('RGBA')
for y in range(2):
    for x in range(4):
        a=clean(t.crop((round(x*t.width/4),y*362,round((x+1)*t.width/4),(y+1)*362)))
        a=a.resize((round(a.width*.64),round(a.height*.64)),Image.Resampling.NEAREST)
        a.save(rocks/f'rock_{y*4+x}.png')
print(counts,'total',sum(counts.values()))

# Apply the current release art after regenerating the legacy/base frames.
import runpy
runpy.run_path(str(root/"source"/"prepare_flip_and_backdrop.py"))

runpy.run_path(str(root/"source"/"prepare_descent.py"))
