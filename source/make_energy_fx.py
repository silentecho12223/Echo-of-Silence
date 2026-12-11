"""Original pixel-art energy animation atlases, generated at native 1.5x resolution.
Every frame is deliberately rasterized into sharp, unfiltered pixels."""
from pathlib import Path
from math import sin, cos, pi, sqrt, floor
import random
from PIL import Image, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets'/'vfx'; OUT.mkdir(parents=True,exist_ok=True)
D=1.5
CYAN=(93,220,241); WHITE=(220,252,255); BLUE=(37,124,207); DEEP=(20,65,122)
AMBER=(247,173,85); PALE=(255,242,190)
def rgba(c,a): return (*c,max(0,min(255,round(a))))
def pt(x,y): return (round(x),round(y))
def line(d,points,c,a=255,w=1): d.line([pt(*p) for p in points],fill=rgba(c,a),width=w)
def polygon(d,points,c,a=255): d.polygon([pt(*p) for p in points],fill=rgba(c,a))
def dot(d,x,y,c,a=255,r=1):
    x,y=pt(x,y);d.rectangle((x,y,x+r-1,y+r-1),fill=rgba(c,a))
def atlas(name,frames):
    w,h=frames[0].size;cols=6;rows=(len(frames)+cols-1)//cols
    sheet=Image.new('RGBA',(w*cols,h*rows))
    for i,im in enumerate(frames):sheet.paste(im,((i%cols)*w,(i//cols)*h))
    sheet.save(OUT/f'{name}.png')
def muzzle(i,n=12):
    # Origin (18,30). Expanding spearlike corona, fractured shell, fading embers.
    im=Image.new('RGBA',(96,60));d=ImageDraw.Draw(im); x,y=18,30;t=i/(n-1)
    rng=random.Random(828)
    if t<.62:
        e=sin(pi*min(1,(t+.18)/.82)); length=12+38*e;width=3+10*e
        poly=[(x-4,y),(x+5,y-width*.6),(x+length*.45,y-width),(x+length*.62,y-width*.35),(x+length,y),(x+length*.66,y+width*.3),(x+length*.35,y+width),(x+3,y+width*.45)]
        polygon(d,poly,DEEP,100*(1-t))
        polygon(d,[(x-2,y),(x+5,y-width*.45),(x+length*.46,y-width*.72),(x+length,y),(x+length*.46,y+width*.57),(x+5,y+width*.35)],BLUE,210*(1-t))
        polygon(d,[(x-2,y),(x+8,y-width*.29),(x+length*.55,y-width*.28),(x+length*.83,y),(x+length*.5,y+width*.32),(x+6,y+width*.27)],CYAN,245*(1-t*.9))
        polygon(d,[(x-1,y),(x+7,y-2),(x+length*.6,y),(x+7,y+2)],WHITE,255*(1-t))
    # An expanding pressure collar and bifurcating sparks.
    a=220*(1-t)**1.7
    xx=x+6+24*t; rr=4+18*t
    for sign in (-1,1):
        line(d,[(xx-5,y+sign*rr*.22),(xx-2,y+sign*rr*.72),(xx+5,y+sign*rr),(xx+9,y+sign*rr*.9)],BLUE,a,3)
        line(d,[(xx-3,y+sign*rr*.45),(xx+4,y+sign*rr),(xx+8,y+sign*rr*.9)],CYAN,a,1)
    for j in range(14):
        ang=rng.uniform(-1.22,1.22);distance=rng.uniform(13,57)*t+5
        xx=x+cos(ang)*distance;yy=y+sin(ang)*distance*.68
        if (j+i)%4!=0:line(d,[(xx-4*cos(ang),yy-4*sin(ang)),(xx,yy)],WHITE if j%4==0 else CYAN,a,1+(j%5==0))
    return im
def bolt(i,hostile=False,n=12):
    # Anchor is leading tip (66,19). An animated, twisted plasma wake.
    im=Image.new('RGBA',(78,38));d=ImageDraw.Draw(im)
    x,y=65,19; phase=i/n*2*pi
    c=AMBER if hostile else CYAN; p=PALE if hostile else WHITE; b=(157,69,36) if hostile else BLUE; deep=(99,44,31) if hostile else DEEP
    length=34+5*sin(phase*2); w=4+1.2*sin(phase)
    polygon(d,[(x-length-12,y),(x-length*.7,y-5),(x-11,y-w-3),(x+5,y),(x-11,y+w+3),(x-length*.7,y+5)],deep,108)
    polygon(d,[(x-length,y),(x-20,y-w),(x-5,y-w),(x+3,y),(x-7,y+w),(x-23,y+w)],b,230)
    for k in range(0,36,2):
        q=k/36; yy=sin(q*9-phase)*3.9*(1-q*.65)
        dot(d,x-8-k,y+yy,c,220*(1-q*.75),2)
        dot(d,x-8-k,y-yy,p,155*(1-q),1)
    polygon(d,[(x-22,y),(x-9,y-2),(x-1,y-2),(x+2,y),(x-2,y+2),(x-9,y+2)],p,255)
    for k in range(7):
        q=(k/7+i/n)%1; yy=(1 if k%2 else -1)*(4+q*6)
        dot(d,x-10-q*44,y+yy,c,170*(1-q),1+(k%3==0))
    return im
def shield(i,n,mode):
    # Anchor (24,52) at emitter. Curved physical-looking energy sheet. 
    im=Image.new('RGBA',(84,104));d=ImageDraw.Draw(im);ox,oy=24,52;t=i/max(1,n-1)
    f=1 if mode=='live' else (1-(1-t)**2.5 if mode=='open' else (1-t)**1.35)
    # For full closure last frame is entirely clear.
    if f<.015:return im
    phase=i/n*2*pi
    spread=1.17*f;rx=13+16*f;ry=15+32*f
    def pos(a,offset=0): return (ox+(rx+offset)*cos(a),oy+(ry+offset)*sin(a))
    angles=[-spread+2*spread*j/48 for j in range(49)]
    outer=[pos(a) for a in angles];inner=[pos(a,-10*f) for a in angles[::-1]]
    # Slightly transparent solid membrane with layered contours.
    polygon(d,outer+inner,DEEP,round(75*f))
    polygon(d,[pos(a,-2) for a in angles]+[pos(a,-7*f) for a in angles[::-1]],BLUE,round(50*f))
    line(d,outer,DEEP,round(135*f),5)
    line(d,[pos(a,-3) for a in angles],BLUE,round(125*f),2)
    # Flowing segmented cells, ripples weaving from the emitter out to the rim.
    for j in range(10):
        a0=-spread+2*spread*j/10;a1=-spread+2*spread*(j+1)/10;am=(a0+a1)/2
        p=0.5+0.5*sin(phase*2-j*.86)
        a=40+95*p
        polygon(d,[pos(a0,-8*f),pos(am,-3),pos(a1,-8*f)],CYAN,a*f*.6)
        line(d,[pos(a0,-7*f),pos(am,-3),pos(a1,-7*f)],CYAN,a*f,1)
    for j in range(48):
        a0=angles[j];a1=angles[j+1]
        flow=0.5+0.5*sin(phase*3+j*.31)
        alpha=(130+105*flow)*f
        line(d,[pos(a0),pos(a1)],CYAN,alpha,2)
        if flow>.76:line(d,[pos(a0,1),pos(a1,1)],WHITE,alpha,1)
        if j%6==0:line(d,[pos(a0,-4),pos(a0,1)],WHITE,150*f,1)
    # Two bright, counter-running energy knots.
    for q in (0,1):
        a=(-spread+2*spread*((i/n+q*.5)%1)) if mode=='live' else (-spread if q==0 else spread)
        x,y=pos(a,1)
        dot(d,x-1,y-1,CYAN,210*f,3);dot(d,x,y,WHITE,240*f,1)
        line(d,[pos(a,-8*f),pos(a,-3),pos(a,1)],WHITE,180*f,1)
    # Emitter charge blossom joins the physical shield to the moving field.
    size=1+3*(.5+.5*sin(phase*2))*f
    polygon(d,[(ox-size,oy),(ox,oy-size),(ox+size,oy),(ox,oy+size)],CYAN,210*f)
    dot(d,ox,oy,WHITE,230*f,2)
    # On collapse, sparks disperse briefly beyond rim before extinguishing.
    if mode=='close':
        for k in range(9):
            a=-1.15+2.3*k/8
            x,y=pos(a,3+13*t)
            dot(d,x,y,CYAN,170*sin(pi*t),1+(k%3==0))
    return im
def impact(i,n=12):
    im=Image.new('RGBA',(78,78));d=ImageDraw.Draw(im);x=y=39;t=i/(n-1)
    r=4+30*t; a=255*(1-t)**1.5
    for j in range(12):
        angle=j*2*pi/12
        line(d,[(x+cos(angle)*r*.62,y+sin(angle)*r*.62),(x+cos(angle)*r,y+sin(angle)*r)],CYAN,a,2 if j%3==0 else 1)
        dot(d,x+cos(angle+.13)*r*1.17,y+sin(angle+.13)*r*1.17,WHITE,a,1)
    for j in range(10):
        a0=j*2*pi/10;a1=a0+.42
        line(d,[(x+cos(a0)*r*.8,y+sin(a0)*r*.8),(x+cos(a1)*r*.8,y+sin(a1)*r*.8)],BLUE,a*.8,2)
    if t<.45:
        q=(1-t/.45)*11
        polygon(d,[(x-q,y),(x,y-q),(x+q,y),(x,y+q)],CYAN,200*(1-t))
        polygon(d,[(x-q*.5,y),(x,y-q*.5),(x+q*.5,y),(x,y+q*.5)],WHITE,255*(1-t))
    return im
for name,fs in [('muzzle',[muzzle(i) for i in range(12)]),('bolt',[bolt(i) for i in range(12)]),('hostile',[bolt(i,True) for i in range(12)]),('shield_open',[shield(i,12,'open') for i in range(12)]),('shield_live',[shield(i,24,'live') for i in range(24)]),('shield_close',[shield(i,12,'close') for i in range(12)]),('impact',[impact(i) for i in range(12)])]: atlas(name,fs)
