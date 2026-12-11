"""Rain and Remembrance: original composition, Signal in the Rain arrangement; electronic atmospheres and distant signals.
Original synthesized PCM patches, not recordings, ripped samples, or hardware emulation.
Reuses exact v7 harmony, lead pitches, and onset timing. Python + numpy + scipy.
"""
from pathlib import Path
import ast, wave
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.ndimage import map_coordinates

ROOT=Path(__file__).resolve().parents[1]
SR=32000; D=112; N=SR*D
rng=np.random.default_rng(428)
source=ast.parse((ROOT/'source/make_score_and_combat_v7.py').read_text())
score={}
for node in source.body:
    if isinstance(node,ast.Assign) and isinstance(node.targets[0],ast.Name):
        name=node.targets[0].id
        if name in ('chords','melody'): score[name]=ast.literal_eval(node.value)
chords,melody=score['chords'],score['melody']
assert len(chords)==len(melody)==28

def hz(m): return 440*2**((m-69)/12)
def sec(d,rate=SR): return np.arange(round(d*rate))/rate
def low(x,cut,rate=SR): return sosfilt(butter(2,cut,fs=rate,output='sos'),x,axis=0)
def band(x,lo,hi,rate=SR): return sosfilt(butter(2,[lo,hi],btype='bandpass',fs=rate,output='sos'),x)
def pcm(x,bits=16):
    top=2**(bits-1)-1
    return np.round(np.clip(x,-1,1)*top)/top

# Sample instruments are deliberately bandwidth-limited and transposed from discrete roots.
def piano_bank(root):
    rate=18000; x=sec(9,rate); f=hz(root); v=np.zeros_like(x)
    for k,a in [(1,1),(2,.36),(3,.19),(4,.09),(5,.045),(7,.02)]:
        for det in (-.0022,.0014):
            v+=a*.5*np.sin(2*np.pi*f*k*(1+.0005*k*k+det)*x+.14*k)*np.exp(-x*(.39+.27*k))
    v*=1-np.exp(-x*180)
    v+=.105*band(rng.standard_normal(len(x)),650,5300,rate)*np.exp(-x*64)*(1-np.exp(-x*400))
    v=low(v,6000,rate); return pcm(v*.78/max(1,np.max(np.abs(v))),16),rate,hz(root)
pianos={m:piano_bank(m) for m in (48,60,72)}

def loop_bank(root,rate,kind):
    # Every bank is exactly one second of periodic content, avoiding a discontinuous loop seam.
    x=sec(1,rate); f=round(hz(root))
    if kind=='strings':
        a=np.zeros_like(x)
        for offset,w in [(-1,.25),(0,.5),(1,.25)]:
            for k in range(1,13):
                a+=w*np.sin(2*np.pi*(f+offset)*k*x+.19*k)/(k**1.32)
        a=low(np.tile(a,3),3700,rate)[rate:2*rate]
    else:
        a=np.sin(2*np.pi*f*x)+.25*np.sin(2*np.pi*3*f*x)+.08*np.sin(2*np.pi*5*f*x)
        a=low(np.tile(a,3),1700,rate)[rate:2*rate]
    return pcm(a/max(1,np.max(np.abs(a)))*.88,16),rate,f

strings=loop_bank(45,16000,'strings')
bass=loop_bank(36,12000,'bass')
rate=20000;x=sec(5,rate);f=hz(72)
glass=pcm(low((.57*np.sin(2*np.pi*f*x+.57*np.exp(-x*3)*np.sin(2*np.pi*f*2*x))+
                .19*np.sin(2*np.pi*f*2*x)*np.exp(-x*1.6)+
                .07*np.sin(2*np.pi*f*3.01*x)*np.exp(-x*4))*np.exp(-x*1.6)*(1-np.exp(-x*180)),5300,rate),16),rate,f

def play(bank,m,length,loop=False,vib=0,phase=0):
    data,rate,root=bank; x=sec(length)
    pos=x*(hz(m)/root)*rate
    if vib: pos+=rate*hz(m)/root*vib*np.sin(2*np.pi*4.6*x+phase)/(2*np.pi*4.6)
    # Anti-alias before high transpositions; cubic interpolation avoids PCM stepping.
    ratio=hz(m)/root
    cutoff=min(rate*.43,SR*.43/ratio)
    if cutoff<rate*.42:
        if loop: data=low(np.tile(data,3),cutoff,rate)[len(data):2*len(data)]
        else: data=low(data,cutoff,rate)
    if loop:
        return map_coordinates(data,[pos%len(data)],order=3,mode='grid-wrap')
    return map_coordinates(data,[pos],order=3,mode='constant',cval=0)

def envelope(x,attack,release):
    return (.5-.5*np.cos(np.pi*np.minimum(x/attack,1)))*(.5-.5*np.cos(np.pi*np.minimum(np.maximum(0,x[-1]-x)/release,1)))
def piano(m,length,amp):
    bank=pianos[min(pianos,key=lambda k:abs(k-m))]
    x=sec(length); return amp*play(bank,m,length)*envelope(x,.008,.23)
def pad(m,length,amp,phase=0):
    x=sec(length); e=envelope(x,1.5,2.25)**1.4
    return amp*play(strings,m,length,True,.002,phase)*e*(.86+.14*np.sin(2*np.pi*x/4+phase))
mix=np.zeros((N,2),np.float32)
def add(at,y,pan=0):
    ix=(round(at*SR)+np.arange(len(y)))%N
    mix[ix,0]+=y*np.sqrt((1-pan)*.5);mix[ix,1]+=y*np.sqrt((1+pan)*.5)
for bar,ch in enumerate(chords):
    at=bar*4; intensity=.63 if bar<4 else (1 if bar<16 else (1.28 if bar<24 else .58))
    # Keep the same chord voicings, melody and phrase timing as the accepted original.
    for j,m in enumerate(ch):
        add(at-.95,pad(m,6,.049*intensity*(1.15 if j==0 else 1),bar*.6+j),(-1)**j*(.18+j*.08))
    add(at+.03,piano(ch[0]+12,4.8,.10*intensity),-.23)
    if 4<=bar<24:
        for k in range(3):
            add(at+.85+k*.94,piano(ch[2+k%3]+12,3.8,.047*intensity),.35*(-1)**k)
    for j,(beat,m) in enumerate(melody[bar]):
        add(at+beat,piano(m,6,.18*intensity*(.85 if j else 1)),.18*(-1)**j)
    # Very quiet crystal echo answers; chord tones only, not a replacement melody.
    if 4<=bar<24:
        notes=[(3.56,ch[3]+24)] if bar%2==1 else [(1.97,ch[2]+24)]
        if 16<=bar<24 and bar%2==0: notes.append((3.52,ch[4]+24))
        for b,m in notes:
            x=sec(2.9); add(at+b,play(glass,m,2.9)*envelope(x,.008,.35)*.024*intensity,.58*(-1)**bar)
    if 8<=bar<24:
        x=sec(.64)
        kick=(.052*np.sin(2*np.pi*(61*x-19*x*x))+.028*band(rng.standard_normal(len(x)),45,180))*np.exp(-x*7)*(1-np.exp(-x*80))
        add(at+.03,kick*envelope(x,.005,.10),0)
        x=sec(3.4)
        add(at+.09,play(bass,ch[0],3.4,True)*envelope(x,.21,.88)*.029*intensity,0)
    if 16<=bar<24:
        add(at+.25,pad(ch[3]+12,5,.043,bar),-.52)

# New electronic atmosphere: evolving, wide, sampled-style synth pads rather
# than loud chip bleeps. Every sustained pitch is part of the original harmony.
# The new layer uses its own stereo ambience bus, keeping the existing lead clear.
amb=np.zeros_like(mix)
def ambient_add(at,y,pan=0):
    ix=(round(at*SR)+np.arange(len(y)))%N
    amb[ix,0]+=y*np.sqrt((1-pan)*.5);amb[ix,1]+=y*np.sqrt((1+pan)*.5)

def analog_pad(m,length,phase):
    x=sec(length); f=hz(m)
    drift=.11*np.sin(2*np.pi*.17*x+phase)+.06*np.sin(2*np.pi*.31*x+.3+phase)
    z=np.zeros_like(x)
    # Slowly rotating harmonics: a soft pulse/saw hybrid and analog chorus.
    for j,det in enumerate((-.0045,0,.0053)):
        ph=2*np.pi*f*(1+det)*x+drift+.7*j+phase
        for k in range(1,8):
            a=(.43+.22*np.sin(.65*k+2*np.pi*.098*x+phase))/(k**1.32)
            z+=a*np.sin(k*ph+.3*k)/3
    z=low(z,2600)
    return z*envelope(x,2.2,3.0)*(.82+.18*np.sin(2*np.pi*.21*x+phase))

def ether(m,length,phase):
    # FM haze: slowly widening sidebands; soft, glasslike synthetic choir.
    x=sec(length); f=hz(m)
    phi=2*np.pi*f*x+phase
    index=.62+.44*np.sin(2*np.pi*.12*x+phase)
    z=.64*np.sin(phi+index*np.sin(2*phi+.28*np.sin(x*1.1)))
    z+=.19*np.sin(2*phi+.38*np.sin(2*np.pi*.24*x+phase))
    z+=.12*np.sin(phi*1.0026+.6)
    return low(z,3100)*envelope(x,2.6,2.8)*(.78+.22*np.sin(2*np.pi*.18*x+phase))

def signal(m,length,sweep,phase=0):
    # Short radio-like tone with a small pitch glide, gentle stepped amplitude,
    # and finite fade. No harsh hard gates, random impulses or crackle.
    x=sec(length); f=hz(m)
    phi=2*np.pi*(f*x+sweep*(x-.20*(1-np.exp(-5*x))))
    z=.72*np.sin(phi+.53*np.exp(-x*2.2)*np.sin(phi*2+phase))
    z+=.18*np.sin(2*phi+.3)*np.exp(-x*3)
    z*=.72+.28*np.cos(2*np.pi*5.7*x+phase)
    return low(z,4400)*envelope(x,.055,.46)*np.exp(-x*.85)

for bar,ch in enumerate(chords):
    at=bar*4
    intensity=.7 if bar<4 else 1 if bar<16 else 1.24 if bar<24 else .65
    # Synth pulse and swells open gently; two wide voices leave space for the piano.
    for j,m in enumerate([ch[1],ch[2]+12,ch[3]+12]):
        ambient_add(at-1.05,analog_pad(m,7.8,bar*.9+j*1.6)*(.045 if j==0 else .044)*intensity,(-1)**j*(.47+.09*j))
    ambient_add(at-1.0,ether(ch[4]+12,7.5,bar*.74)*.034*intensity,.48*(-1)**bar)
    if bar%2==0:
        x=sec(7.8)
        f=hz(ch[0])
        z=np.sin(2*np.pi*f*x+.17*np.sin(2*np.pi*.27*x))+.16*np.sin(2*np.pi*f*2*x+.4)
        ambient_add(at-.75,z*envelope(x,1.9,2.4)*.033*intensity,0)
    # Quiet tonal transmissions: small pairs of digital pings answering the
    # melody, alternately on either side of the player. Sparse by design.
    if bar in [1,4,7,11,14,17,19,22,25,27]:
        side=(-1)**bar*.68
        for j,(offset,note) in enumerate([(2.98,ch[3]+24),(3.38,ch[2]+24)]):
            ambient_add(at+offset,signal(note,1.25,-6 if j else 11,j*1.1)*(.034 if j==0 else .023)*intensity,side*(1 if j==0 else -.68))
    # Breathlike filtered electronic sweeps, slow and distant, never a jump scare.
    if bar in [2,8,13,16,20,24]:
        x=sec(4.4); f=hz(ch[4]+12)
        phase=2*np.pi*(f*x+13*x*x/4.4)
        z=.62*np.sin(phase+.5*np.sin(phase*.5))+.22*np.sin(phase*1.5+.3*np.sin(x*2.2))
        z=low(z,2100)*envelope(x,1.25,1.7)
        ambient_add(at+.1,z*.032*intensity,.55*(-1)**bar)

# Dark stereo echo: short early reflections, audible repeating notes, and a
# diffuse long tail. Filtering pre-roll avoids a reset at the score loop.
def circular_low(x,cut):
    pre=4096
    return low(np.concatenate([x[-pre:],x],axis=0),cut)[pre:]
dry=mix.copy()
mix=dry*.88
# Brightness falls on each echo, like a console delay feedback filter.
tap=circular_low(dry,4800)
for k in range(17):
    tap=circular_low(tap,max(1250,4400-k*190))
    delay=.312*(k+1)
    mix+=np.roll(tap[:,::-1] if k%2==0 else tap,round(delay*SR),axis=0)*(.31*.77**k)
# Off-grid reflections smear the quieter repeats without obscuring the tune.
fog=circular_low(dry,2750)
for k,d in enumerate([.083,.171,.239,.419,.681,.947,1.29,1.83,2.47,3.21,4.13,5.17,6.31,7.11]):
    fog=circular_low(fog,max(850,2800-k*120))
    mix+=np.roll(fog[:,::-1] if k%2 else fog,round(d*SR),axis=0)*(.11*np.exp(-k*.14))
# Own spacious, long digital echo for the electronic bed.
mix+=amb*.85
a=circular_low(amb,4500)
for k,d in enumerate([.241,.491,.736,1.223,1.717,2.31,3.24,4.18,5.43,6.5]):
    a=circular_low(a,max(1000,3900-k*240))
    mix+=np.roll(a[:,::-1] if k%2==0 else a,round(d*SR),axis=0)*(.23*.78**k)
print('New electronic dry bus RMS:',float(np.sqrt(np.mean(amb**2))))
# Preserve headroom for lossy preview compression and retain roomy dynamics.
mix=circular_low(mix,8100)
mix=np.tanh(mix*1.05);mix*=.76/np.max(np.abs(mix))
with wave.open(str(ROOT/'assets/shore_music.wav'),'wb') as w:
    w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes(np.round(mix*32767).astype('<i2').tobytes())
print('Duration:',len(mix)/SR,'peak:',np.max(np.abs(mix)),'RMS:',np.sqrt(np.mean(mix**2)),
      'seam step:',np.max(np.abs(mix[0]-mix[-1])))
print('Section RMS:',[round(float(np.sqrt(np.mean(mix[a*SR:b*SR]**2))),4) for a,b in [(0,16),(16,64),(64,96),(96,112)]])
