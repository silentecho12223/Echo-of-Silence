"""Extract new bent-leg descent and moving-land poses at real 2x native resolution."""
from PIL import Image
import numpy as np
from scipy.ndimage import label,find_objects
from pathlib import Path
R=Path(__file__).resolve().parents[1];im=Image.open(R/'reference'/'Sentinel-descent-land-atlas.png').convert('RGBA')
for i in range(12):
    x,y=i%6,i//6;a=np.array(im.crop((x*362,y*362,(x+1)*362,(y+1)*362)))
    mask=a[:,:,3]>150;labs,n=label(mask)
    for k,s in enumerate(find_objects(labs)):
        if s is not None and np.count_nonzero(labs[s]==k+1)<35:mask[labs==k+1]=False
    a[:,:,3]=np.where(mask,255,0)
    sprite=Image.fromarray(a);sprite=sprite.crop(sprite.getbbox())
    # Match the scale of the existing running and flip artwork.
    sprite=sprite.resize((round(sprite.width*.48),round(sprite.height*.48)),Image.Resampling.NEAREST)
    alpha=sprite.getchannel("A");sprite=sprite.convert('RGB').quantize(colors=176,dither=Image.Dither.NONE).convert('RGBA');sprite.putalpha(alpha)
    canvas=Image.new('RGBA',(200,160))
    # Early descent remains centered on body, later descent and all strides align to feet.
    foot=[143,148,153,157,159,159][x] if y==0 else 159
    canvas.alpha_composite(sprite,(100-round(sprite.width*.63),foot-sprite.height))
    canvas.save(R/'assets'/'frames'/f'{"air_descend" if y==0 else "land_run"}_{x}.png')
    # The original somersault straightened too early; replace its final 4 poses with coordinated unfolding.
    if y==0 and x<4:
        canvas.save(R/'assets'/'frames'/f'forward_flip_{x+8}.png')
