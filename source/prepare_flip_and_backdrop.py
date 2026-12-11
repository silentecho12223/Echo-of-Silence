"""Prepare the original somersault artwork and high-detail storm panorama."""
from pathlib import Path
from PIL import Image, ImageEnhance
import numpy as np
from scipy.ndimage import label, find_objects
root=Path(__file__).resolve().parents[1]
im=Image.open(root/'reference'/'Sentinel-forward-flip-atlas.png').convert('RGBA')
for i in range(12):
    x,y=i%6,i//6
    a=np.asarray(im.crop((x*362,y*362,(x+1)*362,(y+1)*362))).copy()
    mask=a[:,:,3]>150
    labs,n=label(mask)
    for k,s in enumerate(find_objects(labs)):
        if s is not None and np.count_nonzero(labs[s]==k+1)<35: mask[labs==k+1]=False
    a[:,:,3]=np.where(mask,255,0)
    sprite=Image.fromarray(a);sprite=sprite.crop(sprite.getbbox())
    sprite=sprite.resize((round(sprite.width*.52),round(sprite.height*.52)),Image.Resampling.NEAREST)
    alpha=sprite.getchannel('A')
    sprite=sprite.convert('RGB').quantize(colors=160,dither=Image.Dither.NONE).convert('RGBA');sprite.putalpha(alpha)
    # Hold the roll around the body instead of attaching inverted feet to the floor.
    canvas=Image.new('RGBA',(200,160))
    canvas.alpha_composite(sprite,(100-sprite.width//2,93-sprite.height//2))
    canvas.save(root/'assets'/'frames'/f'forward_flip_{i}.png')
im=Image.open(root/'reference'/'Aurelion-heavy-panorama.png').convert('RGB')
im=im.crop((0,65,1672,785))
im=ImageEnhance.Brightness(im).enhance(.95)
im.save(root/'assets'/'panorama.png')
print('12 somersault cells; 1672 x 720 storm panorama')
