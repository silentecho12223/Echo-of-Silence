"""Original 112-second composition and multi-layer mechanical/energy foley.
All samples synthesized; no third-party audio. 32 kHz stereo.
"""
from pathlib import Path
import numpy as np, wave
from scipy.signal import butter,sosfilt
R=Path(__file__).resolve().parents[1]/'assets'
SR=32000
rng=np.random.default_rng(29416)
def t(sec):return np.arange(round(SR*sec))/SR
def hz(m):return 440*2**((m-69)/12)
def noise(x,lo,hi):return sosfilt(butter(2,[lo,hi],btype='bandpass',fs=SR,output='sos'),rng.standard_normal(len(x)))
def write(name,a,norm=None):
    a=np.asarray(a);a=np.column_stack([a,a]) if a.ndim==1 else a
    if norm:a*=norm/max(1e-8,np.abs(a).max())
    a=np.clip(a,-.99,.99)
    with wave.open(str(R/(name+'.wav')),'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((a*32767).astype('<i2').tobytes())
    print(name,round(len(a)/SR,3),'s peak',round(np.abs(a).max(),3),'RMS',round(np.sqrt(np.mean(a*a)),3))
# 28 measures, 4 sec each, 60 BPM. Four movements; the melody returns with different harmony.
D=112; N=SR*D; mix=np.zeros((N,2),np.float32)
def add(at,a,p=0):
    ix=(round(at*SR)+np.arange(len(a)))%N
    mix[ix,0]+=a*np.sqrt((1-p)*.5);mix[ix,1]+=a*np.sqrt((1+p)*.5)
def piano(m,length,amp):
    x=t(length);f=hz(m)
    a=np.zeros(len(x))
    for j,rel in [(1,1),(2,.39),(3,.19),(4,.095),(5,.045),(7,.015)]:
        for det in [-.0017,.0008]:
            a+=rel*.5*np.sin(2*np.pi*f*j*(1+.00032*j*j+det)*x+(.1*j))*np.exp(-x*(.44+.20*j))
    a*=1-np.exp(-x*145)
    a+=.07*noise(x,850,5500)*np.exp(-x*68)
    return amp*a
def strings(m,length,amp,phase=0):
    x=t(length); f=hz(m)
    e=np.minimum(x/1.9,1)*np.minimum((length-x)/2.4,1)
    y=np.zeros(len(x))
    for k in range(1,6):
        for det in [-.003,.0023]:
            y+=np.sin(2*np.pi*f*k*(1+det)*x+.13*k*np.sin(2*np.pi*(4.5+det*30)*x+phase))/(k*k)*.5
    y*=e**1.5*(.86+.14*np.sin(2*np.pi*x/4+phase))
    return y*amp
# D minor, Bb(add9), suspended F, C/E, Gm, and a quiet D(add9) reprise.
chords=[
[38,45,50,53,57],[34,41,46,50,53],[41,48,53,57,60],[36,43,48,52,55],
[38,45,50,53,57],[34,41,46,50,60],[41,48,53,57,60],[36,43,48,52,55],
[43,50,55,58,62],[38,45,50,53,57],[34,41,46,50,53],[36,43,48,55,60],
[43,50,55,58,62],[38,45,50,53,57],[34,41,46,50,57],[36,43,48,52,55],
[41,48,53,57,60],[36,43,48,52,55],[38,45,50,53,57],[34,41,46,50,60],
[41,48,53,57,65],[36,43,48,52,55],[38,45,50,53,60],[34,41,46,50,57],
[38,45,50,53,57],[34,41,46,50,53],[36,43,48,52,55],[38,45,50,57,64]]
melody={
0:[(2,62)],1:[(.5,65),(2.8,69)],2:[(1.6,67)],3:[(2,64)],
4:[(.5,62),(2.5,65)],5:[(1,69),(3,72)],6:[(1.2,69),(2.9,67)],7:[(1,64)],
8:[(.25,65),(2,67)],9:[(.75,69),(2.75,65)],10:[(0,62),(2,65)],11:[(1.3,64),(3,60)],
12:[(.35,62),(2.2,70)],13:[(1,69),(3,65)],14:[(.25,65),(2.5,67)],15:[(1.4,64)],
16:[(.4,69),(1.9,72),(3.1,74)],17:[(.75,72),(2.4,67)],18:[(.2,69),(2.3,65)],19:[(1,67),(2.8,70)],
20:[(.2,69),(1.8,72),(3.2,77)],21:[(.6,76),(2.4,72)],22:[(.3,69),(2.4,65)],23:[(1.4,67)],
24:[(1,62),(3,65)],25:[(.75,69),(2.7,67)],26:[(1.5,64)],27:[(2.5,62)]}
for bar,ch in enumerate(chords):
    at=bar*4; intensity=.63 if bar<4 else (1 if bar<16 else (1.28 if bar<24 else .58))
    for j,m in enumerate(ch):
        add(at-.95,strings(m,6.0,.038*intensity*(1.15 if j==0 else 1),bar*.6+j),(-1)**j*(.18+j*.08))
    # Warm low note and sparse offbeat piano arpeggio, increasingly developed.
    add(at+.03,piano(ch[0]+12,4.8,.085*intensity),-.23)
    if 4<=bar<24:
        for k in range(3):
            add(at+.85+k*.94,piano(ch[2+k%3]+12,3.8,.043*intensity),.35*(-1)**k)
    for j,(beat,m) in enumerate(melody[bar]):
        add(at+beat,piano(m,6,.15*intensity*(.85 if j else 1)),.18*(-1)**j)
    if 8<=bar<24:
        x=t(.55);v=(.065*np.sin(2*np.pi*(56*x-14*x*x))+.04*noise(x,45,170))*np.exp(-x*8)*(1-np.exp(-x*70))
        add(at+.03,v,0)
    if 16<=bar<24:
        add(at+.25,strings(ch[3]+12,5,.034,bar),-.52)
# Spatial reflections circularly wrap to the opening, no abrupt restart.
dry=mix.copy()
for k,d in enumerate([.14,.31,.53,.82,1.19,1.67,2.36,3.13,4.02]):
    mix+=np.roll(dry[:,::-1] if k%2==0 else dry,round(d*SR),axis=0)*(.15*np.exp(-k*.24))
write('shore_music',mix,.80)
# Cannon: mechanical lock, sharp explosive pressure, heavy low body, ionized hiss and distant reflection.
x=t(.46)
a=.55*np.sin(2*np.pi*(118*x-116*x*x))*np.exp(-x*21)*(1-np.exp(-x*180))
a+=.27*np.sin(2*np.pi*(205*x-205*x*x))*np.exp(-x*32)
a+=.94*noise(x,260,6100)*np.exp(-x*39)
a+=.20*noise(x,2300,11500)*np.exp(-x*14)*(1-np.exp(-x*110))
a+=.26*noise(x,65,520)*np.exp(-x*10)
a+=.22*np.sin(2*np.pi*(930*x-740*x*x))*np.exp(-x*16)*(1-np.exp(-x*45))
a*=np.minimum(x/.0013,1)
b=np.zeros_like(a);b[round(.083*SR):]=a[:-round(.083*SR)]*.14
write('shot',np.column_stack([a+b,np.roll(b,410)+a*.95]),.86)
# Shield: locking clack, swelling field and soft resonance, not a bleeper.
for name,opening in [('shield_open',True),('shield_close',False)]:
    x=t(.39 if opening else .32);p=x/x[-1]
    env=(np.sin(np.pi*p)**1.1)
    f=165*x+(340 if opening else -170)*x*x
    a=(.19*np.sin(2*np.pi*f)+.07*np.sin(2*np.pi*f*2.02)+.38*noise(x,90,2400))*env
    a+=.42*noise(x,600,6500)*np.exp(-x*65)*np.minimum(x/.002,1)
    write(name,np.column_stack([a,a*.92+noise(x,90,1200)*env*.065]),.64)
x=t(.35);env=np.exp(-x*19)*(1-np.exp(-x*210))
a=(.53*noise(x,160,7200)+.35*np.sin(2*np.pi*(172*x-126*x*x))+.19*np.sin(2*np.pi*(568*x-420*x*x)))*env
write('shield_sfx',np.column_stack([a,a*.87]),.80)
x=t(4);a=np.sin(2*np.pi*82*x)*.075+np.sin(2*np.pi*123*x+.4*np.sin(2*np.pi*x/2))*.031
a+=.021*np.sin(2*np.pi*246*x+.35*np.sin(2*np.pi*x))*np.sin(2*np.pi*x/4)**2
write('shield_hum',np.column_stack([a,a*.91]),.23)
