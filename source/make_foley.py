import numpy as np, wave, pathlib
from scipy.signal import butter,sosfilt
root=pathlib.Path(__file__).resolve().parents[1]/'assets'
sr=44100
r=np.random.default_rng(741)
def noise(n,lo,hi):
    return sosfilt(butter(2,[lo,hi],fs=sr,btype='bandpass',output='sos'),r.normal(0,1,n))
def save(name,a):
    a=np.asarray(a);a=a/(max(1,np.max(abs(a))/.82))
    if a.ndim==1:a=np.column_stack([a,a])
    with wave.open(str(root/(name+'.wav')),'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(sr);w.writeframes((a*32767).astype('<i2').tobytes())
def t(d):return np.arange(round(d*sr))/sr
x=t(.29);env=np.minimum(x/.009,1)*np.exp(-x*15)
# Strain of compressed armor actuators + wet foot push.
a=(.22*np.sin(2*np.pi*(105*x+180*x*x))+.25*noise(len(x),140,2200))*env
a+=.12*noise(len(x),1800,8000)*np.exp(-x*38)
save('jump_foley',a)
for name,heavy in [('land_soft',False),('land_heavy',True)]:
    x=t(.42 if heavy else .28);f=55 if heavy else 89
    a=(.55 if heavy else .33)*np.sin(2*np.pi*(f*x-24*x*x))*np.exp(-x*19)
    a+=(.34 if heavy else .19)*noise(len(x),75,850)*np.exp(-x*25)
    a+=.30*noise(len(x),1200,9000)*np.exp(-x*24)
    a+=.12*noise(len(x),500,4200)*np.exp(-np.maximum(0,x-.067)*30)*(x>.067)
    save(name,a)
x=t(.27);a=(.20*np.sin(2*np.pi*(190*x+1200*x*x))+.13*noise(len(x),600,5000))*np.sin(np.pi*x/.27)**1.5
save('shield_open',a)
x=t(.20);a=(.15*np.sin(2*np.pi*(380*x-700*x*x))+.14*noise(len(x),480,3500))*np.sin(np.pi*x/.2)
save('shield_close',a)
# Continuous stereo rain with overlapping low wind and many tiny droplets. Seamless loop.
x=t(12);n=len(x);out=[]
for stereo in range(2):
    a=.28*noise(n,130,2300)+.13*noise(n,1700,10000)
    a*=.75+.13*np.sin(2*np.pi*x/6+stereo*.5)+.10*np.sin(2*np.pi*x/4)
    a+=.08*noise(n,45,350)
    for _ in range(700):
        at=r.integers(0,n);length=r.integers(110,800);tt=np.arange(length)/sr
        ix=(at+np.arange(length))%n
        a[ix]+=.06*noise(length,800,9500)*np.exp(-tt*170)*r.uniform(.4,1.3)
    # Blend loop endpoint with starting segment smoothly
    cross=2205;a[-cross:]=a[-cross:]*np.linspace(1,0,cross)+a[:cross]*np.linspace(0,1,cross)
    out.append(a)
save('rain_deep',np.array(out).T)
