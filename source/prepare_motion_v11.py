"""Original sprite inbetweens derived from existing approved Sentinel raster poses.
Nearest-neighbor sampling preserves pixel clusters; local block matching estimates movement,
not opacity blending. Original keyframes preserved. No third-party sprites."""
from PIL import Image
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter, shift, zoom, map_coordinates
ROOT=Path(__file__).resolve().parents[1]/'assets'
FR=ROOT/'frames'
# Interpolate recurring cycles and authored sequences, not legacy single frames.
cycles=['idle','run','run_fire','shield_walk']
sequences=['fire_seq','shield_deploy','shield_retract','jump_seq','land_seq','air_descend','land_run','aim_fire']
def features(a):
    a=a.astype(np.float32)/255
    alpha=a[:,:,3]
    return np.stack([alpha*.95,((a[:,:,0]+a[:,:,1]+a[:,:,2])/3)*alpha, (a[:,:,2]-a[:,:,0])*alpha*.5],-1)
def field(a,b):
    # Coarse patch motion, regularized by weighted cost, preserving sharp alpha.
    aa=features(a)[::2,::2];bb=features(b)[::2,::2]
    h,w=aa.shape[:2]
    best=np.full((h,w),1e5,np.float32); dy=np.zeros((h,w),np.float32);dx=dy.copy()
    for y in range(-6,7):
        for x in range(-6,7):
            moved=shift(bb,(-y,-x,0),order=0,mode='constant',prefilter=False)
            cost=gaussian_filter(((aa-moved)**2).sum(-1),2.0)+.00032*(x*x+y*y)
            mask=cost<best
            best[mask]=cost[mask];dy[mask]=y;dx[mask]=x
    return zoom(gaussian_filter(dy,1.2),2,order=1)*2,zoom(gaussian_filter(dx,1.2),2,order=1)*2
def midpoint(a,b):
    fy,fx=field(a,b);gy,gx=field(b,a)
    yy,xx=np.indices(a.shape[:2],dtype=float)
    def warp(im,y,x):
        return np.stack([map_coordinates(im[:,:,c],[yy-y*.5,xx-x*.5],order=0,mode='constant',cval=0,prefilter=False) for c in range(4)],-1)
    wa=warp(a,fy,fx);wb=warp(b,gy,gx)
    # Choose one image at each pixel; no translucent doubled limbs.
    # Keep first pose's silhouette as primary; use B only for small uncovered areas.
    from scipy.ndimage import binary_dilation
    fill=(wa[:,:,3]<10)&(wb[:,:,3]>127)&binary_dilation(wa[:,:,3]>127,iterations=2)
    wa[fill]=wb[fill]
    # Original pixel art uses binary/near-binary silhouettes, remove isolated fragments.
    from scipy.ndimage import label
    lbl,n=label(wa[:,:,3]>10)
    counts=np.bincount(lbl.ravel());counts[0]=0
    keep=counts>=5
    wa[~keep[lbl]]=0
    return wa
out=ROOT/'motion';out.mkdir(exist_ok=True)
for name in cycles+sequences:
    imgs=[np.array(Image.open(FR/f'{name}_{i}.png').convert('RGBA')) for i in range(6)]
    result=[]
    for i,a in enumerate(imgs):
        result.append(a)
        if i<5 or name in cycles: result.append(midpoint(a,imgs[(i+1)%6]))
    for i,a in enumerate(result):
        Image.fromarray(a).save(out/f'{name}_{i}.png')
    print(name,len(result),flush=True)
# Preview contact sheet with actual new run cycle and firing frames.
sheet=Image.new('RGB',(12*100,3*80),(17,27,39))
for row,name in enumerate(['run','run_fire','shield_walk']):
    for i in range(12):
        im=Image.open(out/f'{name}_{i}.png').convert('RGBA').resize((100,80),Image.Resampling.NEAREST)
        sheet.paste(im,(i*100,row*80),im)
sheet.save(ROOT.parent/'source'/'motion_contact.png')
