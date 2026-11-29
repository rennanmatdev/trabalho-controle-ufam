import numpy as np, sympy as sp
from scipy.integrate import solve_ivp
rho,g = 1000.0, 9.81
p1,p2 = 1681/11222, 1319/4284
# ---------------- Q4 ----------------
print("=== Q4 portao pivotante robo ===")
Mp = 40 + p1*p2/(p1+p2); a=3.0; N=40; rw=0.075
Jg = Mp*a**2/3; k = rw/(a*N); Jref = Jg*k**2
Ra,La,Ki,Kb,Jm,Bm = 2,0.25e-3,9,0.25,0.025,1.2
Jeq = Jm+Jref
print(f"Mp={Mp:.6f} Jg={Jg:.6f} k=rw/(aN)={k:.6e} Jref={Jref:.6e} Jeq={Jeq:.8f}")
s=sp.symbols('s'); Va,I,W=sp.symbols('Va I W')
sol=sp.solve([sp.Eq((La*s+Ra)*I, Va-Kb*W), sp.Eq((Jeq*s+Bm)*W, Ki*I)],[I,W],dict=True)[0]
G=sp.simplify(sol[W]/Va); num,den=sp.fraction(sp.together(G)); den=sp.Poly(sp.expand(den),s); num=sp.Poly(sp.expand(num),s)
c=[float(x) for x in den.all_coeffs()]; n0=float(num.all_coeffs()[-1])
c=[x/c[0] for x in c]; n0=n0/float(den.all_coeffs()[0])
print("w_m/Va = %.6g / (s^2 + %.6g s + %.6g)"%(n0,c[1],c[2]), " polos:", np.roots(c), " ganho DC:", n0/c[2], "rad/s/V")
wm_ref = 25*N*2*np.pi/60; print(f"w_m ref = {wm_ref:.6f} rad/s ; Va regime = {wm_ref/(n0/c[2]):.4f} V ; Va nominal(1540rpm) = {1540*2*np.pi/60/(n0/c[2]):.4f} V")
v = rw*25*2*np.pi/60; print(f"vel ponta = {v:.6f} m/s ; theta_dot = {v/a:.6f} rad/s ; tempo 90 graus = {(np.pi/2)/(v/a):.3f} s ; arco 90 graus = {a*np.pi/2:.4f} m")
# ---------------- Q2 ----------------
print("\n=== Q2 ===")
A1=np.pi*0.4525**2; H1=1/A1; A2=np.pi*0.0905**2; H2=3.8+62/250; h1=3.8
Qb=43/60000
R1=75*25.55 + 39*0.85*75 + 39*1.2*75      # mca/(m3/min)
R2=50*(86/15) + 12*0.85*50 + 13*1.2*50
Rt,Rc=275,180
print(f"A1={A1:.6f} H1={H1:.6f} A2={A2:.6f} H2={H2:.4f} Qb={Qb:.6e} m3/s")
print(f"R1tot={R1:.4f} R2tot={R2:.4f} mca/(m3/min) ; R1h={R1*60:.2f} R2h={R2*60:.2f} m/(m3/s)")
for lab,ut,uc in [("so torneira",1,0),("so chuveiro",0,1),("ambos",1,1)]:
    Pn = H2/(1+R2*(ut/Rt+uc/Rc)); print(f"  caixa2 cheia, {lab}: P_no={Pn:.4f} mca, q_t={ut*Pn/Rt*1000:.3f} L/min, q_ch={uc*Pn/Rc*1000:.3f} L/min")
for x1 in [0.25*H1, 0.9*H1]:
    print(f"  q12 gravidade x1={x1:.3f}: {max(0,h1+x1-H2)/(R1*60)*60000:.4f} L/min")
print(f"  enchimento caixa1 25%->90% com Qb: {0.65*1000/43:.2f} min")
# simulacao (a) para escalas de tempo: torneira 10 min a cada 2 h
def fa(t,x,st):
    x1,x2=x
    q12 = max(0,h1+x1-H2)/(R1*60) if x2<H2 else 0.0
    ut = 1.0 if (t%7200)<600 else 0.0
    Pn = x2/(1+R2*(ut/Rt)); qt = ut*Pn/Rt/60
    if x1<0.25*H1: st[0]=1
    if x1>0.9*H1: st[0]=0
    dx1=(Qb*st[0]-q12)/A1; dx2=(q12-qt)/A2
    if x2<=0 and dx2<0: dx2=0
    if x2>=H2 and dx2>0: dx2=0
    return [dx1,dx2]
st=[1]; r=solve_ivp(fa,[0,24*3600],[0.2*H1,H2],args=(st,),max_step=20)
print(f"  sim(a) 24h: x1 final={r.y[0,-1]:.4f} m ({100*r.y[0,-1]/H1:.1f}%), x2 min={r.y[1].min():.4f}, x2 final={r.y[1,-1]:.4f} m")
# (b) equilibrio caixa fechada
pa=101325/(rho*g); n=1.2
for x1 in [0.25*H1,0.9*H1]:
    f=lambda x2: (h1+x1-H2) - pa*((H2/(H2-x2))**n-1)
    from scipy.optimize import brentq
    x2e=brentq(f,0,H2*0.99); pg=pa*((H2/(H2-x2e))**n-1)
    print(f"  (b) x1={x1:.3f}: x2_eq={x2e:.4f} m ({x2e*A2*1000:.2f} L), p_g={pg:.4f} mca, P_no chuveiro={ (x2e+pg)/(1+R2/Rc):.4f} mca")
# (c) ponto de operacao: chuveiro a 12 mca, bomba no cano 1
print("  (c) Lh_tot (head) =", 2e6/(rho*g)*25.55, "s^2/m^2")
qch=12/Rc/60; Htank=12+R2*12/Rc
print(f"  (c) q*={qch:.6e} m3/s ({qch*60000:.2f} L/min), carga no tanque x2+p_g={Htank:.3f} mca")
x2s = None
f=lambda x2: x2 + pa*((H2/(H2-x2))**n-1) - Htank
x2s=brentq(f,0,H2*0.999); pgs=Htank-x2s
x1s=0.5*H1
Hb=pgs-(h1+x1s-H2)+R1*60*qch
print(f"  (c) x2*={x2s:.4f} p_g*={pgs:.3f} ; x1 (adotado 50%)={x1s:.4f} ; Hb*={Hb:.3f} mca")
for lab,conv in [("Pb em mca",1.0),("Pb em Pa",1/(rho*g))]:
    w=np.sqrt((Hb/conv + 1e9*qch**2)/0.8) if lab=="Pb em Pa" else np.sqrt((Hb+1e9*qch**2)/0.8)
    if lab=="Pb em Pa": w=np.sqrt((Hb*rho*g+1e9*qch**2)/0.8)
    T=rho*g*Hb*qch/(0.72*w); i=(T+0.0012*w)/0.25
    print(f"  (c) {lab}: w*={w:.3f} rad/s ({w*60/2/np.pi:.1f} rpm), T_hid={T:.4f} N.m, i*={i:.3f} A")
