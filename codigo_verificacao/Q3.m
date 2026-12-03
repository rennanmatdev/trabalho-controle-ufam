% Codigo de verificacao da Q3. Execute a partir da raiz do repositorio.
% Uso: run('codigo_verificacao/Q3.m')
% Requer MATLAB R2024a, Control System Toolbox, Simulink e os modelos em simulink/.
% Este arquivo preserva os calculos usados no relatorio e mostra os resultados no Command Window.
% Os modelos .slx sao carregados e simulados; este arquivo nao os salva.
projeto_raiz = fileparts(fileparts(mfilename('fullpath')));
cd(projeto_raiz);

%% q3_modelo
% Planta dada: polos, zero, ganho DC e espaco de estados.
addpath('simulink');
mat = [22250362 22251336 22252624 22250359];
D = mod(mat,100);
C = mod(mat,1000);
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
JL = sum(C)/(80*sum(D));
p1 = p(1); p2 = p(2); p3 = p(3); p4 = p(4);
a = (p1+p3)/p2;
s = tf('s');
G = 50*(s+p1)/((s+p4/8)*(s^2+a*s+p1));
[num,den] = tfdata(G,'v');
s = tf('s');
G = 50*(s+p1)/((s+p4/8)*(s^2+((p1+p3)/p2)*s+p1))
[num,den] = tfdata(G,'v')
pG = cplxpair(pole(G))
zG = zero(G)
g0 = dcgain(G)
refs = [-0.953203-2.894598i; -0.953203+2.894598i; -0.760593; -9.287293; 65.7382]
delta = [pG; zG; g0] - refs
[A,B,Cm,Dm] = tf2ss(num,den)
[num2,den2] = ss2tf(A,B,Cm,Dm)
max(abs(num2 - [zeros(1,numel(den)-numel(num)) num]))
max(abs(den2 - den))

%% q3a
% Compensacao de fase e desempenho com zeta igual a 0,5.
format short g
polo = pole(G)
sigma_todos = roots([8 -4*den(2) 2*p1*den(2) den(4)-p1*den(3)])
sigma = sort(real(sigma_todos(abs(imag(sigma_todos)) < 1e-9 & real(sigma_todos)>0)))
ganho_puro = (2*den(2)*sigma - den(3))/50
terceiro_polo = -den(2)+2*sigma
ganhos_admissiveis = ganho_puro(ganho_puro>=0 & terceiro_polo<0)
zeta = 0.5
wn = 10
pd = wn*(-zeta+1i*sqrt(1-zeta^2))
fase_falta = mod(rad2deg(angle(-1/evalfr(G,pd))),360)
z = 10.75
ang_p = rad2deg(angle(pd+z))-fase_falta/2
h = -real(pd)+imag(pd)/tand(ang_p)
Cforma = ((s+z)/(s+h))^2;
P = Cforma*G;
fase = rad2deg(angle(evalfr(P,pd)))
[K,polos] = rlocfind(P,pd)
min(abs(polos-pd))
zeta_obtido = -real(pd)/abs(pd)
C3 = K*Cforma;
polos_sem_cancelar = pole(feedback(C3*G,1))
Kp = dcgain(C3*G)
ess_percentual = 100/(1+Kp)
T3 = feedback(K*P,1);
stepinfo(T3,'SettlingTimeThreshold',0.02)
out = sim('q3a');
ts = out.y.Time; rr = out.r.Data; yy = out.y.Data; uu = out.u.Data;
stepinfo(yy,ts,dcgain(T3),'SettlingTimeThreshold',0.02)
max(abs(uu))
erro_sim_percentual = 100*abs(rr(end)-yy(end))

%% q3b
% Controle integral por estados e observador de estados.
format short g
[A,B,Cm,Dm] = tf2ss(num,den)
nctr = rank(ctrb(A,B))
nobs = rank(obsv(A,Cm))
Aa = [A zeros(3,1); -Cm 0]
Ba = [B;0]
nctr_a = rank(ctrb(Aa,Ba))
zeta = 0.707
wn = 3
pd = wn*(-zeta+1i*sqrt(1-zeta^2))
p_desejados = [pd conj(pd) -5 -6]
K = place(Aa,Ba,p_desejados)
Kx = K(1:3)
Ki = -K(4)
Acl = Aa-Ba*K;
polos_controlador = eig(Acl)
T = ss(Acl,[0;0;0;1],[Cm 0],0);
ess = abs(1-dcgain(T))
p_obs = [-6.5 -7.5 -8.5]
L = place(A',Cm',p_obs)'
polos_observador = eig(A-L*Cm)
x0_planta = [0;0;0.001]
x0_real = x0_planta
y_inicial = Cm*x0_planta
x0_observador = zeros(3,1)
out = sim('q3b_obs'); t = out.y.Time;
y_real = out.y_real.Data; u_real = out.u_real.Data;
y_obs = out.y.Data; u_obs = out.u.Data;
norma_e = vecnorm(out.erro_estado.Data,2,2);
medidas_real = stepinfo(y_real,t,1,'SettlingTimeThreshold',0.02)
medidas_obs = stepinfo(y_obs,t,1,'SettlingTimeThreshold',0.02)
pico_u = [max(abs(u_real)) max(abs(u_obs))]
erro_final = abs([1-y_real(end) 1-y_obs(end)])
norma_inicio_e_fim = norma_e([1 end])
diferenca_max_saidas = max(abs(y_real-y_obs))
