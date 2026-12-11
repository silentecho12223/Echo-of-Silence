"""Original fine pixel mist textures and short-range light masks."""
from PIL import Image
import numpy as np
from pathlib import Path
R=Path(__file__).resolve().parents[1]/'assets'
rng=np.random.default_rng(7351)
w,h=768,176
for name,coarse,base in [('mist_distant',(29,8),(.38,.62,.72)),('mist_near',(16,5),(.22,.39,.48))]:
    field=np.zeros((h,w),float)
    for i,scale in enumerate([1,2,4,8]):
        a=rng.random((coarse[1]*scale,coarse[0]*scale))
        a[:,0]=a[:,-1]=(a[:,0]+a[:,-1])*.5
        b=Image.fromarray(np.uint8(a*255),'L').resize((w,h),Image.Resampling.BICUBIC)
        field+=np.asarray(b)/255*(.58**i)
    field=(field-field.min())/(field.max()-field.min())
    yy=np.linspace(0,1,h)[:,None]
    env=np.sin(np.pi*yy)**1.7
    alpha=np.uint8(np.clip((field-.31)*100*env,0,90))
    # Quantize into visible little pixel clusters rather than a smooth blur.
    alpha=(alpha//5)*5;alpha[:,0]=alpha[:,-1]=(alpha[:,0].astype(int)+alpha[:,-1])//2
    rgba=np.zeros((h,w,4),np.uint8);rgba[:,:,:3]=np.uint8(np.array(base)*255);rgba[:,:,3]=alpha
    Image.fromarray(rgba,'RGBA').save(R/(name+'.png'))
y,x=np.mgrid[-64:64,-64:64];r=np.sqrt(x*x+y*y)/64
a=np.uint8(np.clip((1-r)**2*112,0,112));a[r>1]=0;a=a//8*8
data=np.zeros((128,128,4),np.uint8);data[:,:,:3]=[82,207,252];data[:,:,3]=a
Image.fromarray(data,'RGBA').save(R/'energy_glow.png')
