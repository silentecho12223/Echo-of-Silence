"""Original Sentinel gait, using existing approved armor as rigid articulated pieces.
Forward kinematics for body, inverse kinematics for each two-bone leg.
No morph/optical flow. Every frame generated at the approved 400x320 raster.
"""
from pathlib import Path
import math,json
from PIL import Image,ImageDraw,ImageEnhance
import numpy as np
R=Path(__file__).resolve().parents[1]
S=R/'source/run_keyframes'
D=R/'assets/combat_v12'
N=32
W,H=400,320
REF=Image.open(S/'run_fire_0.png').convert('RGBA')
def cut(im,poly):
 m=Image.new('L',im.size);ImageDraw.Draw(m).polygon(poly,fill=255)
 out=im.copy();out.putalpha(Image.fromarray(np.minimum(np.array(m),np.array(im.getchannel('A')))))
 return out
# Joint centers measured in the original sprite.
hip=(190.,199.);knee=(237.,233.);ankle=(249.,298.)
thigh=cut(REF,[(172,186),(199,188),(220,206),(248,222),(250,238),(240,246),(224,242),(209,227),(177,218),(170,204)])
shin=cut(REF,[(221,224),(245,220),(252,237),(249,247),(260,281),(269,294),(258,304),(239,305),(230,290),(229,270),(218,246)])
boot=cut(REF,[(234,288),(258,287),(268,296),(284,301),(294,308),(293,317),(229,317),(231,300)])
def transform(piece,origin,source_end,target,target_end):
 sx,sy=source_end[0]-origin[0],source_end[1]-origin[1]
 tx,ty=target_end[0]-target[0],target_end[1]-target[1]
 ang=math.atan2(ty,tx)-math.atan2(sy,sx)
 c,s=math.cos(ang),math.sin(ang)
 # inverse rotation about source and destination pivot
 ox=origin[0]-c*target[0]-s*target[1]
 oy=origin[1]+s*target[0]-c*target[1]
 return piece.transform((W,H),Image.Transform.AFFINE,(c,s,ox,-s,c,oy),Image.Resampling.NEAREST)
def tint(im,amount):
 arr=np.array(im);arr[:,:,:3]=(arr[:,:,:3].astype(float)*amount).astype('uint8')
 return Image.fromarray(arr)
def pos_foot(phase,stride,stance,high):
 # World displacement per gait cycle is 76 logical units / 304 source px.
 # Contact interval = 36%, so each sole travels 109 source px.
 t=phase%1.
 if t<stance:
  return np.array([203+stride*(stance/2-t),298.]),0,True
 u=(t-stance)/(1-stance)
 # Smooth motion with linear matching velocity at touchdown/toe-off.
 # Hermite swing starts/ends moving backwards, like a real foot plant.
 a=-stride*stance/2;b=-a;v=-stride*(1-stance)
 x=(2*u**3-3*u*u+1)*a+(u**3-2*u*u+u)*v+(-2*u**3+3*u*u)*b+(u**3-u*u)*v
 lift=high*math.sin(math.pi*u)**1.3
 return np.array([203+x,298-lift]),(0.42 if high>40 else .20)*math.sin(2*math.pi*u),False
def knee_for(h,a):
 # circle-circle intersection: forward-facing solution
 d=a-h;l=np.linalg.norm(d);unit=d/max(l,.001)
 L1=np.linalg.norm(np.array(knee)-hip);L2=np.linalg.norm(np.array(ankle)-knee)
 l=min(l,L1+L2-.5)
 along=(L1*L1-L2*L2+l*l)/(2*l)
 perp=np.array([unit[1],-unit[0]])
 return h+unit*along+perp*math.sqrt(max(0,L1*L1-along*along))
def leg(out,h,a,angle,shade):
 k=knee_for(h,a)
 # upper thigh is drawn above shin to hide the joint seam
 for piece,o,e,t,te in [(boot,ankle,(ankle[0]+30,ankle[1]),a,a+np.array([math.cos(angle),math.sin(angle)])*30),(shin,knee,ankle,k,a),(thigh,hip,knee,h,k)]:
  sprite=transform(piece,o,e,t,te)
  out.alpha_composite(tint(sprite,shade) if shade!=1 else sprite)
def body(name):
 im=Image.open(S/(name+'_0.png')).convert('RGBA')
 # Preserve all cape, helmet, chest/cannon and shield, remove both original legs.
 a=np.array(im)
 yy,xx=np.indices(a.shape[:2])
 # thigh begins around hip. Keep cape left of hip only where cape geometry exists,
 # and keep the carried shield's original silhouette to the right.
 keep=(yy<190)|((xx<145)&(yy<239))|((xx<169)&(yy<218))|((xx>247)&(yy<227))
 # lower torso overlap at waist, avoid remnants of original thigh
 keep|=((xx>=171)&(xx<204)&(yy<198))
 if name=='run':
  keep&=~((xx>=155)&(xx<=194)&(yy>=163)&(yy<239))
 a[:,:,3]*=keep
 return Image.fromarray(a)
ARM=cut(Image.open(S/'run_0.png').convert('RGBA'),[(159,159),(179,153),(190,164),(196,193),(198,223),(188,235),(168,236),(157,224),(153,181)])
all_meta={}
for moving,dist,stance,high,drop in [('run',76,.36,59,0),('walk',52,.54,29,34)]:
 meta=[]
 for i in range(N):
  phase=i/N
  bob=(4.8 if moving=='run' else 2.2)*math.cos(4*math.pi*(phase-.12))
  h=np.array([190.,196.+bob])
  feet=[pos_foot(phase,dist*4,stance,high),pos_foot(phase+.5,dist*4,stance,high)]
  for name in ('run','run_fire'):
   out=Image.new('RGBA',(W,H))
   leg(out,h+[-3,0],feet[1][0],feet[1][1],.66)
   leg(out,h,feet[0][0],feet[0][1],1.)
   torso=body(name)
   # The cape droops at low speed; only its free fabric is displaced.
   arr=np.array(torso); warped=arr.copy()
   for x in range(160):
    fraction=1-x/160
    offset=round(drop*fraction**1.5+6.2*fraction*math.sin(2*math.pi*phase-x*.035))
    warped[:,x]=np.roll(arr[:,x],offset,axis=0)
   torso=Image.fromarray(warped)
   # Upright low-speed run; sustained cannon stays horizontal.
   lean=((-0.10 if moving=='walk' else 0.) + .022*math.sin(4*math.pi*phase)) if name=='run' else 0.
   pivot=np.array([190.,199.]);dest=h
   torso=transform(torso,pivot,pivot+[0,-50],dest,dest+[math.sin(lean)*50,-math.cos(lean)*50])
   out.alpha_composite(torso)
   if name=='run':
    angle=.25*math.sin(2*math.pi*phase)+lean
    arm_pivot=np.array([172.,165.]);r=arm_pivot-pivot
    c,s=math.cos(lean),math.sin(lean)
    arm_dest=dest+np.array([c*r[0]-s*r[1],s*r[0]+c*r[1]])
    out.alpha_composite(transform(ARM,arm_pivot,arm_pivot+[0,40],arm_dest,arm_dest+[-math.sin(angle)*40,math.cos(angle)*40]))
   # Keep all soles above the authored support plane.
   arr=np.array(out);arr[317:,:,3]=0
   Image.fromarray(arr).save(D/f'{moving+name[3:]}_{i}.png')
  meta.append({'phase':phase,'hip':h.tolist(),'foot_a':feet[0][0].tolist(),'foot_b':feet[1][0].tolist(),'contact_a':feet[0][2],'contact_b':feet[1][2]})
 all_meta[moving]={'distance_logical':dist,'stance':stance,'frames':meta}
(R/'source/gait_v16.json').write_text(json.dumps(all_meta,indent=2))
