import trimesh, numpy as np, warnings, glob; warnings.filterwarnings('ignore')
from shapely.geometry import Polygon
tot=0; rows=[]
for f in sorted(glob.glob('*.3mf')):
    if f=='model.3mf': continue
    m=trimesh.load(f,force='mesh'); v=abs(m.volume)/1000; tot+=v; rows.append((f,round(v,2),round(m.area/100,1)))
for r in rows: print(r)
print('SUM printed parts volume cm3 =',round(tot,2))
# rib web thickness: section rib-3-l with plane y=380 (normal Y)
for f,y in [('rib-3-l.3mf',380),('rib-5-l.3mf',300),('r2-mid-rib.3mf',200),('l1-mid-rib.3mf',200),('motor-rib-1.3mf',200)]:
    m=trimesh.load(f,force='mesh')
    s=m.section(plane_origin=[0,y,0],plane_normal=[0,1,0])
    P,_=s.to_2D(to_2D=np.array([[1,0,0,0],[0,0,1,0],[0,1,0,-y],[0,0,0,1]]))
    print(f,'y=',y,[ (np.round(p.bounds,2).tolist(), round(p.area,2)) for p in P.polygons_full])
# spar
mm=trimesh.load('model.3mf',force='mesh')
for y in [104,300,420,445,460]:
    s=mm.section(plane_origin=[0,y,0],plane_normal=[0,1,0])
    P,_=s.to_2D(to_2D=np.array([[1,0,0,0],[0,0,1,0],[0,1,0,-y],[0,0,0,1]]))
    print('model y',y,sorted([round(p.bounds[0],1) for p in P.polygons_full])[:3], sorted([round(p.bounds[2],1) for p in P.polygons_full])[-3:])
