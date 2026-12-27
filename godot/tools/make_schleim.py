# Stinkbomben-Schleim: satter, nass glänzender Fleck mit Wulst und Blasen (Umriss aus dem vorhandenen Bild)
from PIL import Image; import numpy as np
def gauss(a,s):
    k=np.arange(-int(3*s)-1,int(3*s)+2); w=np.exp(-k*k/(2*s*s)); w/=w.sum()
    a=np.apply_along_axis(lambda v:np.convolve(v,w,'same'),0,a); return np.apply_along_axis(lambda v:np.convolve(v,w,'same'),1,a)
def abstand(m,n=40):
    d=np.zeros(m.shape); c=m.copy()
    for i in range(n):
        d+=c; p=np.pad(c,1); c=c&p[2:,1:-1]&p[:-2,1:-1]&p[1:-1,2:]&p[1:-1,:-2]
    return d
rng=np.random.default_rng(3)
for i in range(3):
    f=f'textures/stain{i}.png'; a=np.array(Image.open(f).convert('RGBA')).astype(float)/255
    al=a[...,3]; m=gauss((al>.4).astype(float),2.0); d=gauss(abstand(al>.4),1.5); dick=1-np.exp(-d/9)
    n=gauss(rng.normal(size=al.shape),6); n/=abs(n).max(); n2=gauss(rng.normal(size=al.shape),2); n2/=abs(n2).max()
    wulst=np.exp(-((d-5)/3.2)**2)
    c=np.array([.20,.33,.055])*(1+.35*n[...,None]+.15*n2[...,None]); c=c*(0.72+.28*dick[...,None])+np.array([.24,.30,.10])*wulst[...,None]*.55
    yy,xx=np.mgrid[:256,:256]
    for k in range(26):
        y,x=rng.integers(20,236,2)
        if d[y,x]<8: continue
        r=rng.uniform(2.5,6.5); q=np.hypot(yy-y,xx-x)/r
        c+=(np.exp(-((q-1)/.22)**2)*.13)[...,None]*np.array([.8,1,.4]); c+=np.exp(-(((yy-y+r*.35)**2+(xx-x+r*.35)**2)/(r*.28)**2))[...,None]*.42
    out=np.dstack([np.clip(c,0,1),np.clip(m*(.90+.08*dick),0,.97)]); Image.fromarray((out*255).astype('uint8')).save(f)
    orm=np.dstack([np.ones_like(al),.12+.1*(n2>.3),np.zeros_like(al),out[...,3]]); Image.fromarray((orm*255).astype('uint8')).save(f'textures/stain{i}_orm.png')
