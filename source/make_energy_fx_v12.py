"""4x-native original rasterized plasma VFX, with coherent motion and layered light."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from math import pi,sin,cos
R=Path(__file__).resolve().parents[1]/'assets'/'vfx';R.mkdir(exist_ok=True)
def atlas(name,frames):
    w,h=frames[0].size;sheet=Image.new('RGBA',(6*w,((len(frames)+5)//6)*h))
    for i,f in enumerate(frames):sheet.alpha_composite(f,((i%6)*w,(i//6)*h))
    sheet.save(R/(name+'.png'))
def render(field,hostile=False):
    # Discrete palette bands (rather than Gaussian-smoothed outlines); alpha has a wider halo.
    colors=np.array([(10,45,102),(28,84,161),(46,147,205),(73,201,231),(129,239,248),(205,255,251),(255,255,225)])
    if hostile:colors=np.array([(77,25,18),(133,48,25),(184,80,31),(226,137,50),(255,195,98),(255,233,166),(255,249,213)])
    levels=np.digitize(field,[.22,.39,.56,.72,.90,1.10]);rgba=np.zeros((*field.shape,4),dtype=np.uint8)
    rgba[:,:,:3]=colors[levels];rgba[:,:,3]=np.where(field<.055,0,np.clip(field*278,0,255)).astype(np.uint8)
    return Image.fromarray(rgba,'RGBA')
def grid(w,h,ox,oy):
    yy,xx=np.mgrid[:h*2,:w*2].astype(float);return xx/2-ox,yy/2-oy
def sparks(im,ox,oy,i,spread=1,hostile=False,mode='burst'):
    d=ImageDraw.Draw(im);rng=np.random.default_rng(861);a=1-i/11 if mode=='burst' else 1.
    for k in range(24):
        ang=rng.uniform(-1.4,1.4) if spread==1 else rng.uniform(-pi,pi)
        dist=rng.uniform(8,48)*(i/11+.1) if mode=='burst' else (4+rng.uniform(4,30))
        x=ox+cos(ang)*dist;y=oy+sin(ang)*dist*.72
        c=(255,227,162) if hostile else (171,252,255)
        if 0<=2*x<im.width and 0<=2*y<im.height:
            d.line([(round(x*2),round(y*2)),(round((x-4*cos(ang))*2),round((y-4*sin(ang))*2))],fill=(*c,round(220*a)),width=2+(k%7==0))
    return im
def muzzle(i):
    x,y=grid(128,80,24,40);u=i/11;f=max(0,1-u)**1.3
    extent=30+43*np.sin(pi*min(u+.2,.9));width=5+18*np.sin(pi*min(u+.18,.94))
    front=np.clip((extent-x)/max(1,extent),0,1)
    cone=np.exp(-((y/(width*(.42+.65*np.sin(np.clip(x/extent,0,1)*pi))))**2))*np.clip(1-np.maximum(x,0)/extent,0,1)**.4
    cone*=np.where(x>=-4,1,0)
    star=np.exp(-(abs(x)*.07+abs(y)*.17))*1.9
    ring=np.exp(-((np.sqrt(((x-9-30*u)*.8)**2+(y*1.0)**2)-(5+31*u))/2.2)**2)
    fil=np.sin(x*.57+y*.33+u*11)*np.sin(y*.48-x*.27-u*16)+.15*np.sin(x*1.45+y*.95-u*21)
    spine=np.exp(-(y/(2.1+3*np.sin(np.clip(x/extent,0,1)*pi)))**2)*np.clip(1-np.maximum(x,0)/extent,0,1)**.32
    spine*=((x>=-3)&(x<=extent))
    upper=np.exp(-((y-(3+7*u)*np.sin(x*.15+u*5))/(1.9+u))**2)*front*(x>=0)
    field=(cone*(.65+.36*fil)+star+ring*.75+spine*.82+upper*.31)*f
    if i>7:field*=.7
    return sparks(render(field),24,40,i)
def bolt(i,hostile=False):
    x,y=grid(104,50,86,25);phase=2*pi*i/12;s=-x
    extent=76
    envelope=np.clip(1-s/extent,0,1);width=3.4+7.2*envelope
    spine=np.sin(s*.13-phase)*1.85*(1-envelope)
    core=np.exp(-((y-spine)/(width*.40))**2)*np.clip(envelope,0,1)**.45
    plume=np.exp(-((y-spine)/width)**2)*envelope**.7
    turbulence=.5+.5*np.sin(s*.29-phase*2+y*.40)*np.cos(y*.43+s*.17+phase)
    fil1=np.exp(-((y-4.1*np.sin(s*.12-phase))/(1.25+envelope))**2)*envelope
    fil2=np.exp(-((y+4.1*np.sin(s*.12-phase))/(1.1+envelope))**2)*envelope
    nose=np.exp(-((x+4)/6.0)**2-(y/5.5)**2)*1.35
    field=np.where((s>=-7)&(s<=extent),core*.82+plume*(.35+.24*turbulence)+.28*(fil1+fil2)+nose,0)
    im=render(field,hostile);d=ImageDraw.Draw(im)
    for k in range(17):
        q=(k*7+i*3)%75;yy=round(sin(k*4.2+i*.39)*(4+q*.15))
        v=(255,201,122) if hostile else (116,227,253)
        d.point(((86-q)*2,(25+yy)*2),fill=(*v,round(175*(1-q/78))))
    return im
def shield(i,n,mode):
    x,y=grid(112,140,32,70);t=i/(n-1)
    f=1 if mode=='live' else (1-(1-t)**2.2 if mode=='open' else (1-t)**1.3)
    if f<.01:return Image.new('RGBA',(224,280))
    phase=i/n*2*pi;rx=19+20*f;ry=20+43*f
    a=np.arctan2(y/ry,x/rx);r=np.sqrt((x/rx)**2+(y/ry)**2)
    span=1.18*f;mask=(np.abs(a)<span)&(x>0)
    taper=np.clip((span-np.abs(a))/.13,0,1)
    # Double curved field shell: hot leading edge, dim bulk interior, a tiled wave within.
    shell=np.exp(-((r-1)/.047)**2)*(1.03+.18*np.sin(a*15-phase*2))
    halo=np.exp(-((r-1)/.14)**2)*.25
    inner=np.exp(-((r-.79)/.04)**2)*(.25+.12*np.sin(a*18+phase))
    membrane=np.maximum(0,1-abs(r-.81)/.27)*.39
    cells=(np.maximum(0,np.cos(a*26-phase*1.5+r*8))**7+np.maximum(0,np.cos(a*26+phase*.9-r*10))**10)*membrane*.9
    wave=np.exp(-((r-(.70+.26*((i/n+.12*np.sin(a*5))%1)))/.034)**2)*.25
    field=(shell+halo+inner+membrane+cells+wave)*mask*taper*f
    anchor=np.exp(-(x*x+y*y)/(8+8*f))*f
    field+=anchor*.87
    im=render(field);d=ImageDraw.Draw(im)
    for j in range(10):
        a0=-span+2*span*(j/9)
        if (j+i)%3!=0:
            xx=32+rx*cos(a0);yy=70+ry*sin(a0)
            d.rectangle((round(xx*2),round(yy*2),round(xx*2)+2,round(yy*2)+2),fill=(233,255,251,round(230*f)))
    return im
def impact(i):
    x,y=grid(104,104,52,52);t=i/11;r=np.sqrt(x*x+y*y);a=np.arctan2(y,x)
    f=(1-t)**1.6
    ring=np.exp(-((r-(3+38*t))/2.1)**2)*(.65+.35*np.sin(a*11+i*.56))
    spokes=np.maximum(0,np.cos(a*7+.3))**10*np.exp(-((r-(7+27*t))/(7+8*t))**2)
    core=np.exp(-(r/(4+8*t))**2)*max(0,1-t*2.5)*1.8
    im=render((ring+spokes*.65+core)*f);return sparks(im,52,52,i,0)
for name,frames in [('muzzle',[muzzle(i) for i in range(12)]),('bolt',[bolt(i) for i in range(12)]),('hostile',[bolt(i,True) for i in range(12)]),('shield_open',[shield(i,12,'open') for i in range(12)]),('shield_live',[shield(i,24,'live') for i in range(24)]),('shield_close',[shield(i,12,'close') for i in range(12)]),('impact',[impact(i) for i in range(12)])]:
    atlas(name,frames)
