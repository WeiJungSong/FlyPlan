import trimesh, numpy as np, warnings, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt; warnings.filterwarnings('ignore')
m=trimesh.load('model.3mf',force='mesh')
xs=[0,40,90,140,200,300,421,594,601]
fig,axs=plt.subplots(len(xs),1,figsize=(12,3*len(xs)))
for ax,x in zip(axs,xs):
    s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    if s is None: ax.set_title(f'x={x} none'); continue
    for e in s.discrete: ax.plot(e[:,1],e[:,2],'k-',lw=0.6)
    ax.set_aspect('equal'); ax.set_title(f'x={x}'); ax.set_xlim(0,570); ax.grid(True,lw=0.3)
plt.tight_layout(); plt.savefig('../sec_x.png',dpi=80)
# top view
fig=plt.figure(figsize=(14,7)); 
for z in [0.0]:
    s=m.section(plane_origin=[0,0,z],plane_normal=[0,0,1])
    for e in s.discrete: plt.plot(e[:,0],e[:,1],'k-',lw=0.5)
plt.gca().set_aspect('equal'); plt.grid(True,lw=0.3); plt.title('z=0 plan section'); plt.gca().invert_yaxis()
plt.savefig('../plan_z0.png',dpi=80)
