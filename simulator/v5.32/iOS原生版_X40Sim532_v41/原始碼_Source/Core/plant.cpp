#include "plant.hpp"
#include <cstring>
#include <algorithm>
namespace x40 {
static inline double ss01(double t) { t = clampd(t, 0, 1); return t*t*(3-2*t); }
void quat_dcm(const double q[4], double C[3][3]) { double a=q[0],b=q[1],c=q[2],d=q[3]; C[0][0]=a*a+b*b-c*c-d*d;C[0][1]=2*(b*c-a*d);C[0][2]=2*(b*d+a*c);C[1][0]=2*(b*c+a*d);C[1][1]=a*a-b*b+c*c-d*d;C[1][2]=2*(c*d-a*b);C[2][0]=2*(b*d-a*c);C[2][1]=2*(c*d+a*b);C[2][2]=a*a-b*b-c*c+d*d; }
void dcm_euler(double C[3][3], double &f, double &t, double &y) { f = atan2(C[2][1], C[2][2]); t = -asin(clampd(C[2][0], -1, 1)); y = atan2(C[1][0], C[0][0]); }
void euler_quat(double f, double t, double y, double q[4]) { double cr=cos(f/2),sr=sin(f/2),cp=cos(t/2),sp=sin(t/2),cy=cos(y/2),sy=sin(y/2); q[0]=cr*cp*cy+sr*sp*sy;q[1]=sr*cp*cy-cr*sp*sy;q[2]=cr*sp*cy+sr*cp*sy;q[3]=cr*cp*sy-sr*sp*cy; }

/* vb: velocity of the CG relative to the air; pg: rolling gust; surface deflections in deg (elevon TE down +, rudder TE left +);
 * h: wing height above ground (< 0: free air); dt > 0 advances the dynamic-stall states */
void Plant::aero(double dt, const double vb[3], const double w[3], double pg, const Input &u, double h, double F[3], double M[3], AeroOut &o) {
    const Aircraft &A = *ac; const int NW = A.nw, NT = A.nt;
    double V = sqrt(vb[0]*vb[0]+vb[1]*vb[1]+vb[2]*vb[2]); if (V < 1.0) V = 1.0; const double Vr = V;
    double al = atan2(vb[2], vb[0]), be = asin(clampd(vb[1]/V, -1, 1)), ca = cos(al), sa = sin(al), q = 0.5*rho*V*V;
    double a[64], an[64], u_i[64], v_i[64], xh[64], xq[64], yy[64];
    double p = w[0]-pg, qr = w[1], r = w[2], cx = A.cgx*1e-3, cy = A.cgy, cz = A.cgz*1e-3;
    for (int i = 0; i < NW; i++) { xh[i] = (A.Gle[i]-0.5*A.Gc[i]*1e3-cy)*1e-3; xq[i] = (A.Gle[i]-0.25*A.Gc[i]*1e3-cy)*1e-3; yy[i] = A.Gy[i]*1e-3-cx;
        double ux = vb[0]-r*yy[i], wz = vb[2]+p*yy[i]-qr*xh[i]; a[i] = wz/Vr; an[i] = atan2(wz, ux); u_i[i] = ux; v_i[i] = vb[1]+r*xh[i]; }
    double xf = A.finX-cy*1e-3, zf = -(A.finZ-cz), cc = cos(A.finCant*D2R); double bl = 1-A.blank*ss01((al*R2D-14)/18.0);
    for (int k = 0; k < A.nf; k++) { double s = k ? 1 : -1, y = s*A.finY-cx, v = vb[1]+r*xf-p*zf; a[NW+k] = v*cc/Vr*bl; u_i[NW+k] = vb[0]-r*y; }
    auto efl = [&](double d) { double x = fabs(d); return x <= A.dlin ? d : (d > 0 ? 1 : -1)*(A.dlin+A.khi*(x-A.dlin)); };
    double dLe = efl(u.dL), dRe = efl(u.dR), de = 0.5*(dLe+dRe)*A.eta_e, da = 0.5*(dLe-dRe)*A.eta_a; dLe = de+da; dRe = de-da;
    double dL2 = efl(u.dL2), dR2 = efl(u.dR2), de2 = 0.5*(dL2+dR2)*A.eta_e, da2 = 0.5*(dL2-dR2)*A.eta_a; dL2 = de2+da2; dR2 = de2-da2; da = A.rollW*da+(1-A.rollW)*da2;
    double kge = 1, uu = clampd(vb[0]/V, 0, 1); uu *= uu; if (h >= 0) kge = 1+0.62*exp(-3.4*h/0.6);
    double Fx=0,Fy=0,Fz=0,Mx=0,My=0,Mz=0,CLs=0,gm=0,gL=0,gR=0,ns=0; const double qh = qr/Vr, dr = u.dr, clm = A.clmax*clmax_k, cd0 = A.CD0+CD0_add, asy = A.asym+asym_add;
    for (int i = 0; i < NT; i++) {
        const double *Kn = &A.Kcn[i*NT], *Km = &A.Kcm[i*NT]; double cn = 0, cm = 0; for (int j = 0; j < NW; j++) { cn += Kn[j]*a[j]; cm += Km[j]*a[j]; }
        cn *= A.kCLa*kge; cm *= A.kCLa*kge; for (int j = NW; j < NT; j++) { cn += Kn[j]*a[j]; cm += Km[j]*a[j]; }
        double cfl = A.KLcn[i]*dLe+A.KRcn[i]*dRe+A.KL2cn[i]*dL2+A.KR2cn[i]*dR2, fb = i >= NW ? bl : 1;
        cn += (A.K0cn[i]+cfl+A.Krcn[i]*dr*A.eta_r*fb)*uu+A.Kqcn[i]*qh*A.kCmq; cm += (A.K0cm[i]+A.KLcm[i]*dLe+A.KRcm[i]*dRe+A.KL2cm[i]*dL2+A.KR2cm[i]*dR2+A.Krcm[i]*dr*A.eta_r*fb)*uu+A.Kqcm[i]*qh*A.kCmq;
        if (i < NW) {
            double sg = yy[i] > 0 ? 1 : -1, lf = clampd((u_i[i]+sg*v_i[i]*tan(A.Gsw[i]))/Vr, -1, 2.5); cn *= std::max(lf, 0.0); cm *= std::max(lf, 0.0);
            double own = (A.Gel[i]*(sg > 0 ? dRe : dLe)+A.Gel2[i]*(sg > 0 ? dR2 : dL2))*0.055*uu;      // section dcl of the local flap
            double cmx = clm+A.clmo*ss01((fabs(A.Gy[i])*1e-3-0.26)/0.10)-0.10*ss01((0.30-A.Gc[i])/0.15)+(sg > 0 ? -1 : 1)*asy*0.05, cmn = 0.85, hi = cmx+0.65*own, lo = -cmn+0.65*own;
            double s = cn > 0 ? cn/std::max(hi, 0.25) : cn/std::min(lo, -0.25), g0 = ss01((s-0.90)/0.50); g0 = std::max(g0, ss01((fabs(an[i])*R2D-22)/12)); if (u_i[i] < 0) g0 = 1;
            if (dt > 0) { double T_ = A.TF*A.Gc[i]/std::max(V, 4.0); gs[i] += clampd(dt/T_, 0, 1)*(g0-gs[i]); } double g = gs[i];
            double at = an[i]+A.Gtw[i]*D2R, aa = fabs(at)*R2D, cfp = 1.25*sin(at)+0.25*own*cos(at), cna = clampd(cn, -1.6, 1.6), xcp = aa <= 90 ? 0.40+0.10*aa/90 : 0.5+0.25*(aa-90)/90, qi = (u_i[i]*u_i[i]+a[i]*a[i]*Vr*Vr)/(Vr*Vr);
            double cl = (1-g)*cna, cN = g*cfp*qi, cd = cd0+(1-g)*A.kInd*cna*cna*0.80, qS = q*A.GS[i];
            if (fabs(A.Gy[i]) > 280 && broken_wing[sg > 0] > 0) qS *= 1-broken_wing[sg > 0];
            double fx = qS*(cl*sa-cd*ca), fz = qS*(-cl*ca-cN-cd*sa), mc = qS*A.Gc[i]*((1-g)*cm-g*cfp*qi*(xcp-0.25));
            if (dt > 0) { sfx[i] = fx; sfz[i] = fz; smc[i] = mc; }
            Fx += fx; Fz += fz; Mx += yy[i]*fz; My += -xq[i]*fz+mc; Mz += -yy[i]*fx; CLs += cl*A.GS[i];
            if (g > gm) gm = g; if (sg > 0) gR += g*2/NW; else gL += g*2/NW; ns += g*A.GS[i]/A.Sref;
        } else {
            double s = i == NW ? -1 : 1, cmx = 0.92, sr = fabs(cn)/cmx, g0 = ss01((sr-0.90)/0.6); g0 = std::max(g0, ss01((fabs(be)*R2D-24)/14)); if (fabs(al) > 1.3) g0 = 1;
            if (dt > 0) { double T_ = A.TF*A.finC/std::max(V, 4.0); gs[i] += clampd(dt/T_, 0, 1)*(g0-gs[i]); } double g = gs[i];
            double vn = a[i], cf = -1.15*vn*fabs(vn); if (fabs(vn) < 0.5) cf = -1.15*sin(atan2(vn*V, fabs(u_i[i])))*bl;
            double qS = q*A.finS, c1 = (1-g)*clampd(cn, -1.4, 1.4), y = s*A.finY-cx, fy = qS*(c1+g*cf), fxd = -qS*(0.012+0.35*c1*c1);
            Fy += fy*cc; Fx += fxd; double arm = (1-g)*cm*qS+g*cf*qS*(xf-0.02); Mz += arm*cc-y*fxd; Mx += -zf*fy*cc;
        }
    }
    double att = 1-ns; if (att < 0) att = 0; if (fabs(al) > 40*D2R) att = 0; double ph = p*A.b/(2*Vr), rh = r*A.b/(2*Vr), ad = al*R2D, sbe = sin(be), sbs = 0.35*tanh(sbe/0.35);
    { double qSb = q*A.Sref*A.b*att, ap = clampd(ad, A.RA.front(), A.RA.back());
      auto R = [&](const char *k) { return itp(A.RA, A.R.at(k), ap); }; auto DB = [&](const char *k) { auto it = A.DB.find(k); return it == A.DB.end() ? 0.0 : itp(A.RA, it->second, ap); };
      Mx += qSb*(R("Clb")*sbs+(A.kClb-1)*DB("Clb")*sbs+R("Clp")*ph+(A.kClp-1)*DB("Clp")*ph+R("Clr")*rh);
      Mz += qSb*(R("Cnb")*sbs+(A.kCnb-1)*DB("Cnb")*sbs+R("Cnp")*ph+R("Cnr")*rh+(A.kCnr-1)*DB("Cnr")*rh+(R("Cnda")*A.kCnda+A.dCnda)*da);
      Fy += q*A.Sref*att*(R("CYb")*sbs);
      My += q*A.Sref*A.c*(att*(R("Cm")+A.dCm0+dCm_add+A.dNP*1e-3/A.c*CLs/A.Sref));
      double dL_ = q*A.Sref*att*R("CL"); Fx += dL_*sa; Fz -= dL_*ca; double dD = q*A.Sref*R("CD")*att; Fx -= dD*ca; Fz -= dD*sa; }
    Fy += -q*0.045*1.1*sbe*fabs(sbe);                                                               // thick centre body in cross flow
    F[0]=Fx;F[1]=Fy;F[2]=Fz;M[0]=Mx;M[1]=My;M[2]=Mz;
    o.alpha=ad;o.beta=be*R2D;o.V=V;o.CL=(Fx*sa-Fz*ca)/(q*A.Sref);o.CD=(-Fx*ca-Fz*sa)/(q*A.Sref);o.CY=Fy/(q*A.Sref);o.Cl=Mx/(q*A.Sref*A.b);o.Cm=My/(q*A.Sref*A.c);o.Cn=Mz/(q*A.Sref*A.b);o.gmax=gm;o.gL=gL;o.gR=gR;o.nstall=ns;
}
/* static + forward-flight thrust of both propellers at the reference throttle, N, by state of charge */
double Plant::Ttab(double V) const { const Aircraft &A = *ac; const int n = (int)A.T10.size(); const double Vm = (n-1)*A.Tv; double x = clampd(V, 0, Vm)/A.Tv; int i = (int)x; if (i > n-2) i = n-2; double f = x-i, a = A.T10[i]+(A.T10[i+1]-A.T10[i])*f, b = A.T05[i]+(A.T05[i+1]-A.T05[i])*f, c = A.T02[i]+(A.T02[i+1]-A.T02[i])*f; if (V > Vm) { a -= 0.51*(V-Vm); b -= 0.49*(V-Vm); c -= 0.47*(V-Vm); } double s = soc; return s >= 0.5 ? b+(a-b)*clampd((s-0.5)/0.5, 0, 1) : c+(b-c)*clampd((s-0.25)/0.25, 0, 1); }
double Plant::thrust1(double d, double Vax) const { if (d < -0.03) { double s = pow(-d/ac->thr_ref, ac->thr_k); return -0.5*ac->kT*ac->kRev*s*s*Ttab(0); } if (d <= 0.03) return 0; double s = pow(d/ac->thr_ref, ac->thr_k); return 0.5*ac->kT*s*s*Ttab(std::max(Vax, 0.0)/s); }

void Plant::deriv(const State &s, const Input &u, double dt, State &d, double *nz, double acc[3]) {
    const Aircraft &A = *ac; double C[3][3]; quat_dcm(s.q, C); static const GroundFn flat; const GroundFn &gf = gnd ? *gnd : flat; Ground g0 = gf.at(s.x[0], s.x[1]); double h = -s.x[2]-g0.h;
    double wn = u.windN, we = u.windE; if (shear) { double k = log(std::max(h, 0.15)/z0)/log(10.0/z0); k = clampd(k, 0.1, 1.6); wn *= k; we *= k; } double wd = u.windD;
    double wbv[3]; for (int i = 0; i < 3; i++) wbv[i] = C[0][i]*wn+C[1][i]*we+C[2][i]*wd;
    double va[3] = {s.vb[0]-wbv[0]-u.gb[0], s.vb[1]-wbv[1]-u.gb[1], s.vb[2]-wbv[2]-u.gb[2]}, F[3], M[3]; aero(dt, va, s.w, u.pg, u, h < 3 ? h : -1, F, M, ao);
    Tsum = 0; double q = 0.5*rho*ao.V*ao.V; const double cgx = A.cgx, cgy = A.cgy, cgz = A.cgz;
    for (int k = 0; k < 2; k++) { const Motor &m = A.motors[k]; double t = m.tilt*D2R, ax = cos(t), az = sin(t); double r[3] = {(m.y-cgy)/1000, m.x/1000-cgx/1000, -(m.z-cgz)/1000};
        double vh0 = va[0]+s.w[1]*r[2]-s.w[2]*r[1], vh2 = va[2]+s.w[0]*r[1]-s.w[1]*r[0], T_ = thrust1(s.thr[k], vh0*ax+vh2*az)*kT_mot[k]; if (fabs(s.thr[k]) <= 0.03) T_ = -0.5*A.windmill*q*A.Sref; T[k] = T_; Tsum += T_;
        double fx = T_*ax, fz = T_*az; F[0] += fx; F[2] += fz; M[0] += r[1]*fz; M[1] += r[2]*fx-r[0]*fz; M[2] += -r[1]*fx; M[0] += m.spin*A.kQ*(A.kRev > 0 ? T_ : std::max(T_, 0.0)); }
    const int nc = (int)std::min<size_t>(A.contacts.size(), 24); if (dt > 0) for (auto &q : wF) for (double &f : q) f = 0;
    if (contact && h < 1.2) for (int i = 0; i < nc; i++) { const Contact &c = A.contacts[i]; cpF[i] = 0; if (c.kind <= 1 && !gear_ok[c.kind == 0 ? 0 : (c.x > 0 ? 2 : 1)]) continue;
        double cz_ = c.kind == 0 ? A.wheel_z-A.gear_base*tan(A.att_static*D2R) : c.z; double r[3] = {(c.y-cgy)/1000, (c.x-cgx)/1000, -(cz_-cgz)/1000};
        double zc = s.x[2]+C[2][0]*r[0]+C[2][1]*r[1]+C[2][2]*r[2], px = s.x[0]+C[0][0]*r[0]+C[0][1]*r[1]+C[0][2]*r[2], py = s.x[1]+C[1][0]*r[0]+C[1][1]*r[1]+C[1][2]*r[2]; Ground g = gf.at(px, py);
        double pen = zc+g.h-(c.kind <= 1 ? g.rough*(sin(px*2.1+c.x)+0.6*sin(px*5.3+1+c.x*0.7))*0.5 : 0); if (pen <= 0) { anc[i] = 0; continue; } cp_mat[i] = g.mat;
        double v[3] = {s.vb[0]+s.w[1]*r[2]-s.w[2]*r[1], s.vb[1]+s.w[2]*r[0]-s.w[0]*r[2], s.vb[2]+s.w[0]*r[1]-s.w[1]*r[0]}, ve[3]; for (int j = 0; j < 3; j++) ve[j] = C[j][0]*v[0]+C[j][1]*v[1]+C[j][2]*v[2];
        double nn = 1/sqrt(1+g.nN*g.nN+g.nE*g.nE), vn = (ve[2]+g.nN*ve[0]+g.nE*ve[1])*nn;                 // speed into the ground along its normal
        double N;
        if (A.k_wire > 0 && c.kind <= 1) { double f = 1+(c.kind == 0 ? A.h_nose : A.h_main)*tanh(vn/0.1); if (c.kind == 0) N = gear_load(A, pen, true)*f+c.c*vn; else { int sd = c.x > 0; double set = wset[sd]; N = gear_load_set(A, pen, f, c.c*vn, set)*f+c.c*vn; if (dt > 0) wset[sd] = set; } }
        else { double x1 = c.f1 > 0 ? c.f1/c.k : 1e9; N = (pen <= x1 ? c.k*pen : c.f1+.4*c.k*(pen-x1))+c.c*vn; }      /* printed shell: elastic up to the first crack, softer after it */
        if (g.water) N = 260*pen+12*vn; if (N < 0) N = 0; if (N > 400) N = 400; cpF[i] = N;
        double psi = atan2(C[1][0], C[0][0]); if (c.kind == 0) psi += u.steer*D2R; double cx = cos(psi), sx = sin(psi), vl = ve[0]*cx+ve[1]*sx, vt = -ve[0]*sx+ve[1]*cx, Fl, Ft;
        if (c.kind == 0 && A.k_steer > 0 && vl > 0.3 && !g.water) {       // v5.28: the wheel turns towards the direction of travel until the elastic rod (k_steer, at most t_steer) carries the side force times its trail
            double xs = N <= A.f_strut ? N/A.k_leg : std::min((N-A.f_strut)/A.k_strut, A.s_strut)+N/A.k_leg, zt = 49.2-1000*xs, tr = .001*(202-230+sqrt(std::max(3716.0-zt*zt, 0.0))), s0 = atan2(vt, std::max(vl, 0.6)), as = fabs(s0), lo = 0, hi = as; for (int j = 0; j < 18; j++) { double e = .5*(lo+hi); if (std::min(A.k_steer*e, A.t_steer) < N*A.mu_lat*tanh((as-e)/0.12)*tr) lo = e; else hi = e; }
            double e = std::min(.5*(lo+hi), 0.8); if (s0 < 0) e = -e; if (dt > 0) steer_e = e; psi += e; cx = cos(psi); sx = sin(psi); vl = ve[0]*cx+ve[1]*sx; vt = -ve[0]*sx+ve[1]*cx; }
        if (g.water) { double vv = sqrt(vl*vl+vt*vt); Fl = -std::min(6.0*vv, 60.0)*vl/(vv+.1); Ft = -std::min(6.0*vv, 60.0)*vt/(vv+.1); }
        else if (c.kind <= 1) { double mr = g.mu_roll >= 0 ? g.mu_roll : A.mu_roll; Fl = -mr*N*tanh(vl/0.2); double sl = atan2(vt, std::max(fabs(vl), 0.6)); Ft = -N*A.mu_lat*tanh(sl/0.12); if (stick) { double w = 1-fabs(vl)/1.2, lim = N*A.mu_lat, k = 2500; if (w <= 0) anc[i] = 0; else { if (dt > 0) anc[i] = clampd(anc[i]+vt*dt, -lim/k, lim/k); Ft = Ft*(1-w)+w*clampd(-k*anc[i]-30*vt, -lim, lim); } } }
        else { double vv = sqrt(vl*vl+vt*vt)+1e-3, m = 0.45*N*tanh(vv/0.2)/vv; Fl = -m*vl; Ft = -m*vt; }
        double fe[3] = {Fl*cx-Ft*sx-N*g.nN*nn, Fl*sx+Ft*cx-N*g.nE*nn, -N*nn}, fb[3]; for (int j = 0; j < 3; j++) fb[j] = C[0][j]*fe[0]+C[1][j]*fe[1]+C[2][j]*fe[2];
        if (dt > 0 && c.kind <= 1) for (int j = 0; j < 3; j++) wF[c.kind == 0 ? 0 : c.x > 0 ? 2 : 1][j] += fb[j];
        for (int j = 0; j < 3; j++) F[j] += fb[j]; M[0] += r[1]*fb[2]-r[2]*fb[1]; M[1] += r[2]*fb[0]-r[0]*fb[2]; M[2] += r[0]*fb[1]-r[1]*fb[0]; }
    else for (int i = 0; i < nc; i++) cpF[i] = 0;
    double m = A.m, Ix = A.Ixx, Iy = A.Iyy, Iz = A.Izz, Ixz = A.Ixz, p = s.w[0], qq = s.w[1], r = s.w[2];
    d.vb[0] = F[0]/m+C[2][0]*G0+r*s.vb[1]-qq*s.vb[2]; d.vb[1] = F[1]/m+C[2][1]*G0+p*s.vb[2]-r*s.vb[0]; d.vb[2] = F[2]/m+C[2][2]*G0+qq*s.vb[0]-p*s.vb[1];
    double L = M[0]+(Iy-Iz)*qq*r+Ixz*p*qq, Mm = M[1]+(Iz-Ix)*p*r-Ixz*(p*p-r*r), N = M[2]+(Ix-Iy)*p*qq-Ixz*qq*r, det = Ix*Iz-Ixz*Ixz;
    d.w[0] = (Iz*L+Ixz*N)/det; d.w[1] = Mm/Iy; d.w[2] = (Ixz*L+Ix*N)/det;
    for (int i = 0; i < 3; i++) d.x[i] = C[i][0]*s.vb[0]+C[i][1]*s.vb[1]+C[i][2]*s.vb[2];
    double a = s.q[0], b = s.q[1], c = s.q[2], e = s.q[3]; d.q[0] = 0.5*(-b*p-c*qq-e*r); d.q[1] = 0.5*(a*p+c*r-e*qq); d.q[2] = 0.5*(a*qq-b*r+e*p); d.q[3] = 0.5*(a*r+b*qq-c*p);
    for (int k = 0; k < 2; k++) d.thr[k] = (u.thc[k]-s.thr[k])/A.mot_tau;
    if (nz) *nz = -F[2]/(m*G0); if (acc) for (int i = 0; i < 3; i++) acc[i] = F[i]/m;
}
}
