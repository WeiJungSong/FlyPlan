import trimesh, numpy as np, warnings; warnings.filterwarnings('ignore')
from shapely.geometry import Polygon
m=trimesh.load('model.3mf',force='mesh')
for x in [90,140,200,300,380,470,550]:
    s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    P,_=s.to_2D(to_2D=np.array([[0,1,0,0],[0,0,1,0],[1,0,0,-x],[0,0,0,1]]))
    for pf in P.polygons_full:
        b=pf.bounds
        print(x,'poly Y[%.2f,%.2f] Z[%.2f,%.2f] W=%.3f H=%.3f area=%.2f holes=%d'%(b[0],b[2],b[1],b[3],b[2]-b[0],b[3]-b[1],pf.area,len(pf.interiors)))
        for it in pf.interiors:
            h=Polygon(it); hb=h.bounds; print('    inner W=%.3f H=%.3f'%(hb[2]-hb[0],hb[3]-hb[1]))
r=trimesh.load('rib-3-l.3mf',force='mesh'); x=422.5
s=r.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
P,_=s.to_2D(to_2D=np.array([[0,1,0,0],[0,0,1,0],[1,0,0,-x],[0,0,0,1]]))
for pf in P.polygons_full:
  for it in pf.interiors: print('rib3L hole coords',np.round(np.array(it.coords),3).tolist())
