% Codigo de verificacao da Q4. Execute a partir da raiz do repositorio.
% Uso: run('codigo_verificacao/Q4.m')
% Requer MATLAB R2024a, Control System Toolbox, Simulink e os modelos em simulink/.
% Este arquivo preserva os calculos usados no relatorio e mostra os resultados no Command Window.
% Os modelos .slx sao carregados e simulados; este arquivo nao os salva.
projeto_raiz = fileparts(fileparts(mfilename('fullpath')));
cd(projeto_raiz);

%% q4a
% Modelo do motor, redutor, pneu e portao.
addpath('simulink');
a = 3;
rw = 0.075;
N = 40;
mat = [22250362 22251336 22252624 22250359];
D = mod(mat,100);
C = mod(mat,1000);
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
JL = sum(C)/(80*sum(D));
Mp = 40 + p(1)*p(2)/(p(1)+p(2));
Ra = 2;
La = 0.25e-3;
Ki_m = 9;
Kb = 0.25;
Jm = 0.025;
Bm = 1.2;
k = rw/(a*N);
Jporta = Mp*a^2/3;
Jref = Jporta*k^2;
Jeq = Jm+Jref;
s = tf('s');
Gm = Ki_m/((Ra+La*s)*(Jeq*s+Bm)+Ki_m*Kb);
Am = [-Ra/La -Kb/La; Ki_m/Jeq -Bm/Jeq];
Bm_in = [1/La;0];
Cm = [0 1];
wref = 25*N*2*pi/60;
Vreg = wref/dcgain(Gm);
format long g
opcao = 1+mod(181,5)
Mp
k
Jporta
Jref
Jeq
pp = sort(pole(Gm))
g0 = dcgain(Gm)
dif_inercias = [Jref-5.279673e-5 Jeq-0.02505280]
dif_polos = pp-[-7954.565;-93.334]
dif_ganho = g0-1.935484
[num_g,den_g] = tfdata(Gm,'v')
Gp_ss = tf(ss(Am,Bm_in,Cm,0));
delta_f = max(abs(freqresp(Gp_ss,[0 1 10 1000])./freqresp(Gm,[0 1 10 1000])-1),[],'all')
wref
Vreg
v_ponta = a*k*wref
tempo_90 = (pi/2)/(k*wref)
arco = a*pi/2

%% q4b
% PI de velocidade e simulacao da malha fechada.
format short g
rpm_coroa = 25
wref
z = 10
pd = -4
P = Gm*(s+z)/s;
fase = rad2deg(angle(evalfr(P,pd)))
[Kp,polos] = rlocfind(P,pd)
min(abs(polos-pd))
Ki = Kp*z
PI = Kp*(s+z)/s;
T = feedback(PI*Gm,1);
ess = abs(1-dcgain(T))
stepinfo(wref*T,'SettlingTimeThreshold',0.02)
out = sim('q4b_vel');
info_b = stepinfo(out.y.Data,out.y.Time,wref,'SettlingTimeThreshold',0.02)
rpm_coroa_final = out.y.Data(end)*60/(2*pi*N)
Va_max = max(abs(out.u.Data))

%% q4c
% Fim de curso: ciclo nominal de abertura e fechamento.
mdl = 'q4c_fimcurso'; load_system(mdl);
in = Simulink.SimulationInput(mdl);
in = in.setBlockParameter([mdl '/Fim aberto'],'OnSwitchValue',num2str(pi/2,17));
in = in.setBlockParameter([mdl '/Fim aberto'],'OffSwitchValue',num2str(pi/2-1e-5,17));
in = in.setBlockParameter([mdl '/Fim fechado'],'OnSwitchValue','0');
in = in.setBlockParameter([mdl '/Fim fechado'],'OffSwitchValue','-1e-5');
no_batente = sim(in);
theta_c = no_batente.y.Data;
t_c = no_batente.y.Time;
extremos_nominais_graus = rad2deg([min(theta_c) max(theta_c)])
arco_nominal = [min(no_batente.arco_ponta.Data) max(no_batente.arco_ponta.Data)]
off = find(abs(diff(no_batente.u.Data)) > Vreg/2)+1;
instantes_comutacao_nominal = t_c(off)

%% q4d
% Avanco residual e antecipacao dos sensores.
x_reg = -(Am\(Bm_in*Vreg))
tempo_freio = (0:1e-5:0.3)';
motor_freio = ss(Am,[0;0],Cm,0);
wf = initial(motor_freio,x_reg,tempo_freio);
delta_theta = -k*Cm*(Am\x_reg)
delta_sim = k*trapz(tempo_freio,wf)
delta_m = a*delta_theta
theta_abre = pi/2-delta_theta
theta_fecha = delta_theta
sensores_graus = rad2deg([theta_abre theta_fecha])
ajustado = sim('q4c_fimcurso');
theta_d = ajustado.y.Data;
t_d = ajustado.y.Time;
theta_pos_abertura = theta_d(find(t_d<30,1,'last'))
theta_pos_fechamento = theta_d(end)
erros_terminais_graus = rad2deg([theta_pos_abertura-pi/2 theta_pos_fechamento])
arco_ajustado = [min(ajustado.arco_ponta.Data) max(ajustado.arco_ponta.Data)]
pico_tensao = max(abs(ajustado.u.Data))
