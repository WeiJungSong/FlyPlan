import trimesh, numpy as np, warnings; warnings.filterwarnings('ignore')
m=trimesh.load('model.3mf',force='mesh')
for i,b in enumerate(m.split(only_watertight=False)):
    print(i, np.round(b.bounds,1).tolist(), round(abs(b.volume)/1000,2), len(b.faces))
r=trimesh.load('rib-3-l.3mf',force='mesh')
print('rib3 bounds',r.bounds, 'area',r.area)
for x in np.linspace(r.bounds[0,0]+0.1,r.bounds[1,0]-0.1,7):
    s=r.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    if s is None: print(x,'none'); continue
    p,_=s.to_2D() if hasattr(s,'to_2D') else s.to_planar()
    print(round(x,2), 'polys',len(p.polygons_full), [ (round(pp.area,1), len(pp.interiors)) for pp in p.polygons_full][:5])
