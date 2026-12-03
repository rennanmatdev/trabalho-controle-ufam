% Codigo de verificacao da Q1. Execute a partir da raiz do repositorio.
% Uso: run('codigo_verificacao/Q1.m')
% Requer MATLAB R2024a, Control System Toolbox, Simulink e os modelos em simulink/.
% Este arquivo preserva os calculos usados no relatorio e mostra os resultados no Command Window.
% Os modelos .slx sao carregados e simulados; este arquivo nao os salva.
projeto_raiz = fileparts(fileparts(mfilename('fullpath')));
cd(projeto_raiz);

%% q1_modelo
% Parametros do motor e conferencia independente da funcao de transferencia.
addpath('simulink');
Rs = 1.2;
Lq = 8.4e-3;
Kb = 0.05;
KT = 1.89;
Bm = 0.02;
mat = [22250362 22251336 22252624 22250359];
D = mod(mat,100);
C = mod(mat,1000);
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
JL = sum(C)/(80*sum(D));
J = 0.008 + JL;
Kin = 13;
Tin = 0.004;
s = tf('s');
D0 = (Rs+s*Lq)*(Bm+s*J)*(1+s*Tin) + Kb*KT*(1+s*Tin);
P0 = KT*Kin / D0;
Pkc = Kin*(Bm+s*J)/D0;
G1 = 1/(Rs+s*Lq);
G2 = 1/(Bm+s*J);
G3 = Kin/(1+s*Tin);
Lcorr = G3*feedback(G1,Kb*KT*G2);
format long g
[~,den0] = tfdata(P0,'v')
polos_abertos = sort(pole(P0))
z_kc = zero(Pkc)
ref_den = [4.169462983e-6 1.638675315e-3 1.495513923e-1 0.1185]
dif_den = den0-ref_den
dif_polos = polos_abertos-[-250;-142.219;-0.79936]
dif_zero = z_kc-(-0.161172)
Kteste = 0.1;
Hd = minreal(KT*G2*feedback(Lcorr,Kteste));
Ha = KT*Kin/(D0+Kteste*Kin*(Bm+s*J));
wteste = [0 1 10 100 1000];
err_freq = max(abs(freqresp(Hd,wteste)-freqresp(Ha,wteste)),[],'all')
erro_rel_lgr = max(abs(freqresp(Lcorr,wteste)./freqresp(Pkc,wteste)-1),[],'all')

%% q1a
% Lugar das raizes e ganho da malha interna de corrente.
format short g
zeta_e = 0.9
[~,d] = tfdata(P0,'v')
A2 = d(2)/d(1)
B0 = d(3)/d(1)
C0 = d(4)/d(1)
Bc = Kin*J/d(1)
Cc = Kin*Bm/d(1)
r_e = @(sig) A2-2*sig;
ganho_e = @(sig) ((sig/zeta_e)^2 + 2*sig*r_e(sig) - B0)/Bc;
cond_e = @(sig) (sig/zeta_e)^2*r_e(sig)-C0-Cc*ganho_e(sig);
sig_e = fzero(cond_e,[0.35*A2 0.5*A2])
pd_e = sig_e*(-1+1i*sqrt(1-zeta_e^2)/zeta_e)
fase_e = rad2deg(angle(evalfr(Pkc,pd_e)))
[Kc,polos_e] = rlocfind(Pkc,pd_e)
min(abs(polos_e-pd_e))
Gint = KT*Kin/(D0+Kc*Kin*(Bm+s*J));
[num_int,den_int] = tfdata(Gint,'v')

%% q1b
% Projeto do PI de velocidade para os polos desejados.
zeta = 0.707
wn = 15
pd = wn*(-zeta+1i*sqrt(1-zeta^2))
q = -pd/evalfr(Gint,pd)
Kp_alvo = imag(q)/imag(pd)
Ki_alvo = real(q)-Kp_alvo*real(pd)
z = Ki_alvo/Kp_alvo
Ppi = ((s+z)/s)*Gint;
fase_pi = rad2deg(angle(evalfr(Ppi,pd)))
[Kp,polos_PI] = rlocfind(Ppi,pd)
min(abs(polos_PI-pd))
Ki = Kp*z
C1 = Kp*(s+z)/s;
T = feedback(C1*Gint,1);
erro_analitico = abs(1-dcgain(T))

%% q1c
% Comparacao da resposta com e sem pre-filtro.
F = z/(s+z);
TF = minreal(F*T);
zero(T)
zero(TF)
med_sem = stepinfo(T,'SettlingTimeThreshold',0.02)
med_com = stepinfo(TF,'SettlingTimeThreshold',0.02)

%% q1d
% Simulacao do modelo q1_pmsm e metricas de desempenho.
mdl = 'q1_pmsm'; load_system(mdl);
com = sim(mdl);
in = Simulink.SimulationInput(mdl);
sem = sim(in.setBlockParameter([mdl '/Ativar prefiltro'],'Value','0'));
sem_kc = sim(in.setBlockParameter([mdl '/Realimentacao Kc'],'Gain','0'));
sim_com = stepinfo(com.y.Data,com.y.Time,100,'SettlingTimeThreshold',0.02)
sim_sem = stepinfo(sem.y.Data,sem.y.Time,100,'SettlingTimeThreshold',0.02)
sim_sem_kc = stepinfo(sem_kc.y.Data,sem_kc.y.Time,100,'SettlingTimeThreshold',0.02)
pico_u = [max(abs(com.u.Data)) max(abs(sem.u.Data)) max(abs(sem_kc.u.Data))]
pico_iq = [max(abs(com.iq.Data)) max(abs(sem.iq.Data)) max(abs(sem_kc.iq.Data))]
pico_vq = [max(abs(com.vq.Data)) max(abs(sem.vq.Data)) max(abs(sem_kc.vq.Data))]
erro_ao_fim = abs(100-[com.y.Data(end) sem.y.Data(end) sem_kc.y.Data(end)])
