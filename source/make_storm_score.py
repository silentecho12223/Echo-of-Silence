"""Original, deterministic circular stereo composition and distant thunder.
No external recordings or themes; everything synthesized here."""
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt
import wave
root=Path(__file__).resolve().parents[1]/'assets'
sr=32000; duration=64; n=sr*duration; t=np.arange(n)/sr
rng=np.random.default_rng(5021)
def freq(m): return 440*2**((m-69)/12)
def write(name, data):
    data=np.asarray(data); peak=np.max(abs(data))
    if peak>.91:data*=.91/peak
    with wave.open(str(root/(name+'.wav')),'wb') as f:
        f.setnchannels(2);f.setsampwidth(2);f.setframerate(sr);f.writeframes((data*32767).astype('<i2').tobytes())
    print(name,'duration',len(data)/sr,'peak',np.max(abs(data)),'rms',np.sqrt(np.mean(data**2)))
out=np.zeros((n,2),np.float64)
def add(at,v,pan=0):
    ix=(int(at*sr)+np.arange(len(v)))%n
    out[ix,0]+=v*np.sqrt((1-pan)/2)
    out[ix,1]+=v*np.sqrt((1+pan)/2)
# Slow harmonic breathing: each texture is periodic across the entire loop.
for j,m in enumerate([38,45,50,53,57,60,64]):
    f=round(freq(m)*duration)/duration
    movement=.5+.5*np.sin(2*np.pi*t/duration+(j*.91))
    slow=.74+.26*np.sin(2*np.pi*t/(duration/2)+j*.7)
    pad=(np.sin(2*np.pi*f*t+.24*np.sin(2*np.pi*t/16+j))+.19*np.sin(2*np.pi*(2*f)*t+.8*j)+.08*np.sin(2*np.pi*3*f*t))
    for c in range(2):
        out[:,c]+=pad*movement*slow*(.041 if j<3 else .021)*(1+.15*(-1)**c*np.sin(j))
# Original sparse broken motif: isolated struck strings and delayed residual harmonics.
notes=[(3.5,62,.28), (7.75,65,.24), (14,69,.17), (19,64,.25),
       (28,62,.24),(33,57,.19),(42,60,.21),(48.5,64,.19),(55,67,.24)]
for i,(at,m,amp) in enumerate(notes):
    x=np.arange(sr*8)/sr;f=freq(m)
    env=(1-np.exp(-x*105))*np.exp(-x*.72)
    v=amp*env*(np.sin(2*np.pi*f*x)+.31*np.sin(2*np.pi*f*2.006*x)*np.exp(-x*.72)+.11*np.sin(2*np.pi*f*3.013*x)*np.exp(-x*1.1))
    add(at,v,(-1)**i*.27)
# Diffuse stereo reverb using multiple circular taps.
dry=out.copy()
for k,delay in enumerate([.13,.29,.47,.83,1.29,1.93,2.79,4.1]):
    out+=np.roll(dry[:,::-1] if k%2==0 else dry,int(delay*sr),axis=0)*(.19*np.exp(-k*.24))
write('shore_music',out*.74)
x=np.arange(sr*7)/sr
noise=rng.normal(0,1,len(x))
rumble=sosfilt(butter(2,[28,190],fs=sr,btype='bandpass',output='sos'),noise)
rumble/=max(.01,np.max(abs(rumble)))
env=(1-np.exp(-x*2.8))*np.exp(-x*.8)
v=(.68*rumble+.10*np.sin(2*np.pi*(39*x-1.4*x*x)))*env
write('storm_thunder',np.column_stack([v,np.roll(v,int(.037*sr))]))
