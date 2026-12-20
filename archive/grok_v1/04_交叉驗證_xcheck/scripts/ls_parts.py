import trimesh, glob, os, numpy as np
for d in sorted(glob.glob('x/*')):
    f=os.path.basename(d)+'.3mf'
    s=trimesh.load(f, file_type='3mf', force='scene')
    for name,g in s.geometry.items():
        pass
    m=s.dump(concatenate=True) if hasattr(s,'dump') else s
    b=m.bounds; ext=b[1]-b[0]
    print(f"{os.path.basename(d):22s} geoms={len(s.geometry)} faces={len(m.faces)} ext={np.round(ext,2)} min={np.round(b[0],1)} vol={m.volume/1000:.2f}cm3 wt={m.is_watertight} bodies={len(m.split(only_watertight=False))}")
