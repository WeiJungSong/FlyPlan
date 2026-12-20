import trimesh, numpy as np, warnings, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt; warnings.filterwarnings('ignore')
m=trimesh.load('model.3mf',force='mesh')
fig,axs=plt.subplots(1,2,figsize=(18,9))
for z,c in [(0,'k'),(-8,'b'),(12,'r')]:
    s=m.section(plane_origin=[0,0,z],plane_normal=[0,0,1])
    if s is None: continue
    for e in s.discrete: axs[0].plot(e[:,0],e[:,1],c+'-',lw=0.6)
axs[0].set_xlim(-130,130); axs[0].set_ylim(340,0); axs[0].set_aspect('equal'); axs[0].grid(True,lw=0.3); axs[0].set_title('plan sections z=0 k, z=-8 b, z=12 r'); axs[0].set_xticks(range(-130,131,10)); axs[0].set_yticks(range(0,341,10))
for x,c in [(-61.5,'k'),(-17.5,'b'),(0,'r'),(-112.7,'g')]:
    s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    for e in s.discrete: axs[1].plot(e[:,1],e[:,2],c+'-',lw=0.6)
axs[1].set_aspect('equal'); axs[1].grid(True,lw=0.3); axs[1].set_title('YZ: x=-61.5 k(R2 mid rib), -17.5 b(motor rib), 0 r, -112.7 g(R1)'); axs[1].set_xlim(0,340); axs[1].set_xticks(range(0,341,20))
plt.tight_layout(); plt.savefig('../bay.png',dpi=70)
