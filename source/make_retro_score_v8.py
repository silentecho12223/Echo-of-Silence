"""Rain and Remembrance: original composition, late cartridge / early CD arrangement.
Original synthesized PCM patches, not recordings, ripped samples, or hardware emulation.
Reuses exact v7 harmony, lead pitches, and onset timing. Python + numpy + scipy.
"""
from pathlib import Path
import ast, wave
import numpy as np
from scipy.signal import butter, sosfilt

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
def pcm(x,bits=12):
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
    return pcm(low(v*.75,7200,rate),12),rate,hz(root)
pianos={m:piano_bank(m) for m in (48,60,72)}

def loop_bank(root,rate,kind):
    # Every bank is exactly one second of periodic content, avoiding a discontinuous loop seam.
    x=sec(1,rate); f=round(hz(root))
    if kind=='strings':
        a=np.zeros_like(x)
        for offset,w in [(-1,.25),(0,.5),(1,.25)]:
            for k in range(1,13):
                a+=w*np.sin(2*np.pi*(f+offset)*k*x+.19*k)/(k**1.32)
        a=low(a,4400,rate); a[:30]=a[-30:]*np.linspace(1,0,30)+a[:30]*np.linspace(0,1,30)
    else:
        a=np.sin(2*np.pi*f*x)+.25*np.sin(2*np.pi*3*f*x)+.08*np.sin(2*np.pi*5*f*x)
        a=low(a,1700,rate)
    return pcm(a/max(1,np.max(np.abs(a)))*.88,12),rate,f

strings=loop_bank(45,16000,'strings')
bass=loop_bank(36,12000,'bass')
rate=20000;x=sec(5,rate);f=hz(72)
glass=pcm(low((.57*np.sin(2*np.pi*f*x+.57*np.exp(-x*3)*np.sin(2*np.pi*f*2*x))+
                .19*np.sin(2*np.pi*f*2*x)*np.exp(-x*1.6)+
                .07*np.sin(2*np.pi*f*3.01*x)*np.exp(-x*4))*np.exp(-x*1.6)*(1-np.exp(-x*180)),7400,rate),12),rate,f

def play(bank,m,length,loop=False,vib=0,phase=0):
    data,rate,root=bank; x=sec(length)
    pos=x*(hz(m)/root)*rate
    if vib: pos+=rate*hz(m)/root*vib*np.sin(2*np.pi*4.6*x+phase)/(2*np.pi*4.6)
    if loop:
        pos%=len(data); return np.interp(pos,np.arange(len(data)+1),np.r_[data,data[0]])
    return np.interp(pos,np.arange(len(data)),data,left=0,right=0)
def envelope(x,attack,release):
    return np.minimum(x/attack,1)*np.minimum(np.maximum(0,x[-1]-x)/release,1)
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
        add(at+.03,kick,0)
        x=sec(3.4)
        add(at+.09,play(bass,ch[0],3.4,True)*envelope(x,.21,.88)*.029*intensity,0)
    if 16<=bar<24:
        add(at+.25,pad(ch[3]+12,5,.043,bar),-.52)

# Console-like discrete stereo echo, with repeats becoming duller and quieter.
dry=mix.copy(); tap=low(dry,5800)
for k,d in enumerate([.138,.285,.443,.714,1.09,1.56,2.31,3.08,4.02]):
    tap=low(tap,5500-k*400)
    mix+=np.roll(tap[:,::-1] if k%2==0 else tap,round(d*SR),axis=0)*(.20*np.exp(-k*.24))
# Soft saturation and a gentle output bandwidth cap: retain warm low-end and clear attacks.
mix=low(mix,10500)
mix=np.tanh(mix*1.25);mix*=.80/np.max(np.abs(mix))
with wave.open(str(ROOT/'assets/shore_music.wav'),'wb') as w:
    w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes(np.round(mix*32767).astype('<i2').tobytes())
print('Duration:',len(mix)/SR,'peak:',np.max(np.abs(mix)),'RMS:',np.sqrt(np.mean(mix**2)),
      'seam step:',np.max(np.abs(mix[0]-mix[-1])))
print('Section RMS:',[round(float(np.sqrt(np.mean(mix[a*SR:b*SR]**2))),4) for a,b in [(0,16),(16,64),(64,96),(96,112)]])
