import trimesh, numpy as np, warnings, glob, os; warnings.filterwarnings('ignore')
from shapely.geometry import Polygon
def secs(m, x):
    s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    if s is None: return []
    out=[]
    # build polygons in YZ directly
    import shapely.ops
    from shapely.geometry import LineString
    lines=[LineString(e[:,1:3]) for e in s.discrete]
    polys=list(shapely.ops.polygonize(shapely.ops.unary_union(lines)))
    return polys
files=sorted(glob.glob('*.3mf'))
for f in files:
    if f=='model.3mf': continue
    m=trimesh.load(f,force='mesh'); b=m.bounds
    res={}
    for x in np.linspace(b[0,0]+0.05,b[1,0]-0.05,25):
        polys=secs(m,x)
        # holes = polygons fully contained in another polygon's exterior with no material -> polygonize returns faces; detect small faces enclosed
        for p in polys:
            for q in polys:
                if p is q: continue
        # simpler: use trimesh Path2D polygons_full interiors
        s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
        if s is None: continue
        P,T=s.to_2D(to_2D=np.array([[0,1,0,0],[0,0,1,0],[1,0,0,-x],[0,0,0,1]]))
        for pf in P.polygons_full:
            for it in pf.interiors:
                h=Polygon(it)
                if h.area<5: continue
                minx,miny,maxx,maxy=h.bounds
                key=(round((minx+maxx)/2),round((miny+maxy)/2))
                res.setdefault(key,[]).append((round(x,2),round(maxx-minx,2),round(maxy-miny,2),round(h.area,1),len(it.coords)))
    print('==',f, np.round(b[:,0],2))
    for k,v in res.items():
        ws=[a[1] for a in v]; hs=[a[2] for a in v]
        print('  hole center(Y,Z)=',k,'n=',len(v),'W(Y) %.2f-%.2f  H(Z) %.2f-%.2f'%(min(ws),max(ws),min(hs),max(hs)),'sample',v[len(v)//2])
