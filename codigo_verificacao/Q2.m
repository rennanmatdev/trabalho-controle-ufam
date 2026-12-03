% Codigo de verificacao da Q2. Execute a partir da raiz do repositorio.
% Uso: run('codigo_verificacao/Q2.m')
% Requer MATLAB R2024a, Control System Toolbox, Simulink e os modelos em simulink/.
% Este arquivo preserva os calculos usados no relatorio e mostra os resultados no Command Window.
% Os modelos .slx sao carregados e simulados; este arquivo nao os salva.
projeto_raiz = fileparts(fileparts(mfilename('fullpath')));
cd(projeto_raiz);

%% q2a
% Caixas abertas: geometria, resistencias, limites e simulacao de 24 h.
addpath('simulink');
rho = 1000;
g = 9.81;
pa = 101325/(rho*g);
npol = 1.2;
A1 = pi*(0.4525)^2;
A2 = pi*(0.0905)^2;
H1 = 1/A1;
H2 = 4.048;
h1 = 3.8;
Qb = 43/60000;
R1h = 474750;
R2h = 94600;
Rt = 16500;
Rc = 10800;
Pg = @(x2) pa*((H2./(H2-x2)).^npol-1);
Pn = @(H,ut,uc) H./(1+R2h*(ut/Rt+uc/Rc));
Lh = 2e6*25.55/(rho*g);
Jb = 0.008;
Bb = 0.0012;
Kt = 0.25;
eta = 0.72;
a0 = 0.8;
a2 = 1e9;
format short g
A1
A2
H1
H2
R1h
R2h
Qb
p_torneira = Pn(H2,1,0)
p_chuveiro = Pn(H2,0,1)
p_ambos = Pn(H2,1,1)
qt_max = 60000*p_torneira/Rt
q12_lim = 60000*max(0,h1+[0.25 0.9]*H1-H2)/R1h
tempo_reposicao_min = (0.9-0.25)*H1*A1/Qb/60
mdl = 'q2a_boia'; load_system(mdl);
in = Simulink.SimulationInput(mdl);
ref = sim(in.setBlockParameter([mdl '/Comando chuveiro'],'Amplitude','0'));
x1_final_ref = ref.y.Data(end)
x2_min_ref = min(ref.x2.Data)
dif_24h = [x1_final_ref-1.115 x2_min_ref-2.54]
exato_24h = [1.11824729156581 2.55131331616487]
dif_com_cheque = [x1_final_ref x2_min_ref]-exato_24h
saida_aberta = sim(mdl); out = saida_aberta;
x1_faixa = [min(out.y.Data) max(out.y.Data)]
x2_faixa = [min(out.x2.Data) max(out.x2.Data)]
pressao_ch_max = max(out.p_ch_teste.Data)
vazoes_max_Lmin = 60000*[max(out.q12.Data) max(out.qt.Data) max(out.qc.Data) max(out.u.Data)]

%% q2a_verificacao_24h
% Conferencia independente da dinamica aberta por intervalos.
format long g
lambda = 1/(A1*R1h)
x1i = 0.2*H1;
hzero = H2-h1;
h_eq = hzero+R1h*Qb;
t_desliga = -log((h_eq-0.9*H1)/(h_eq-x1i))/lambda
t_liga_seguinte = t_desliga-log((0.25*H1-hzero)/(0.9*H1-hzero))/lambda
t0 = 0:7200:79200;
bordas = sort([t0 t0+600 t_desliga 86400]);
estado = [x1i;H2;1];
extremos = estado;
M = @(ub,ut) [-1/(A1*R1h) 0 (Qb*ub+hzero/R1h)/A1; 1/(A2*R1h) -ut/(A2*(R2h+Rt)) -hzero/(A2*R1h); 0 0 0];
for i = 1:numel(bordas)-1, tmid=mean(bordas(i:i+1)); estado=expm(M(tmid<t_desliga,mod(tmid,7200)<600)*diff(bordas(i:i+1)))*estado; extremos(:,end+1)=estado; end
x1_final_exato = estado(1)
x2_min_exato = min(extremos(2,:))
x1_min_exato = min(extremos(1,:))

%% q2b
% Caixa hermetica e pressao do ar pela lei politropica.
format short g
pa
npol
x1eq = [0.25 0.90]*H1
pg_eq = h1+x1eq-H2
x2eq = arrayfun(@(p) fzero(@(h) Pg(h)-p,[0 0.99*H2]),pg_eq)
xe_explicito = H2*(1-(1+pg_eq/pa).^(-1/npol))
delta = x2eq-xe_explicito
volumes_L = 1000*A2*x2eq
p_este = Pn(x2eq+pg_eq,0,1)
mdl = 'q2b_fechada'; saida_fechada = sim(mdl); out = saida_fechada;
x1_faixa = [min(out.y.Data) max(out.y.Data)]
x2_faixa = [min(out.x2.Data) max(out.x2.Data)]
pressao_ch_max = max(out.p_ch_teste.Data)
pg_max = Pg(max(out.x2.Data))
vazoes_max_Lmin = 60000*[max(out.q12.Data) max(out.qt.Data) max(out.qc.Data) max(out.u.Data)]

%% q2a_boia
% Tempos de comutacao da boia na caixa aberta.
format long g
limiares = [0.25 0.90]*H1
mdl = 'q2a_boia';
zoom = sim(mdl,'StopTime','2000');
t_zoom = zoom.u.Time;
boia_zoom = zoom.u.Data>0;
desliga_zoom_s = t_zoom(find(diff(boia_zoom)<0,1)+1)
ciclo = sim(mdl,'StopTime','691200');
t_boia = ciclo.u.Time;
boia = ciclo.u.Data>0;
t_desliga_s = t_boia(find(diff(boia)<0,1)+1)
t_religa_s = t_boia(find(diff(boia)>0,1)+1)
lambda = 1/(A1*R1h); hzero = H2-h1;
t_abastecimento_s = -log((Qb*R1h-0.90*H1+hzero)/(Qb*R1h-0.20*H1+hzero))/lambda;
t_liga_seguinte = t_abastecimento_s-log((0.25*H1-hzero)/(0.9*H1-hzero))/lambda
diferenca_percentual = 100*(t_religa_s-t_liga_seguinte)/t_liga_seguinte
nivel_nas_comutacoes = ciclo.y.Data([find(diff(boia)<0,1) find(diff(boia)>0,1)]+1)

%% q2b_boia
% Estimativa e simulacao da religacao da caixa fechada.
format long g
limiares = [0.25 0.90]*H1
mdl = 'q2b_fechada';
zoom = sim(mdl,'StopTime','2000');
t_zoom = zoom.u.Time;
boia_zoom = zoom.u.Data>0;
desliga_zoom_s = t_zoom(find(diff(boia_zoom)<0,1)+1)
estado = [zoom.y.Data(end);zoom.x2.Data(end)]; t_atual=t_zoom(end);
retencao = @(v) max(0,h1+v(1)-H2-Pg(v(2)))/R1h;
balanco = @(v,ut) [-retencao(v)/A1; (retencao(v)-ut*Pn(v(2)+Pg(v(2)),ut,0)/Rt)/A2];
opcoes = odeset('RelTol',1e-8,'AbsTol',1e-10);
while estado(1)>limiares(1) && t_atual<365*86400, inicio=7200*floor(t_atual/7200); ut=mod(t_atual,7200)<600; fim=inicio+600*ut+7200*(1-ut); sol=ode45(@(t,x) balanco(x,ut),[t_atual fim],estado,opcoes); estado=sol.y(:,end); if estado(1)<=limiares(1), t_atual=fzero(@(t) deval(sol,t,1)-limiares(1),[t_atual fim]); estado=deval(sol,t_atual); else, t_atual=fim; end; end
estimativa_religa_s = t_atual
estimativa_religa_dias = t_atual/86400
nivel_estimado_religa = estado(1)
segunda = sim(mdl,'StopTime','2288632');
t_segunda = segunda.u.Time;
boia_segunda = segunda.u.Data>0;
t_religa_fechada_s = t_segunda(find(diff(boia_segunda)>0,1)+1)

%% q2c_modelo
% Ponto de operacao, equacoes de estado e linearizacao da bomba.
format long g
x1s = 0.5*H1
pref = 12
Mq = 1 + R2h/Rc
qs = pref/Rc
Hts = pref*Mq
x2s = fzero(@(x) x+Pg(x)-Hts,[0 0.99*H2])
pgs = Pg(x2s)
Hbs = pgs - (h1+x1s-H2) + R1h*qs
ws = sqrt((Hbs+a2*qs^2)/a0)
Ts = rho*g*Hbs*qs/(eta*ws)
is = (Ts+Bb*ws)/Kt
Lh
q_poco_relativo = qs/Qb
pgp = npol*(pa+pgs)/(H2-x2s)
Tq = rho*g*(Hbs-2*a2*qs^2)/(eta*ws)
Tw = rho*g*qs*(2*a0-Hbs/ws^2)/eta
A = [-(1+pgp)/(A2*(R2h+Rc)) 1/A2 0; -pgp/Lh -(R1h+2*a2*qs)/Lh 2*a0*ws/Lh; 0 -Tq/Jb -(Bb+Tw)/Jb]
B = [0;0;Kt/Jb]
Cw = [0 0 1]
Cp = [(1+pgp)/Mq 0 0]
polos_planta = eig(A)
s = tf('s');
H = @(x) a0*x(3)^2-a2*x(2)^2;
f = @(x,i) [(x(2)-(x(1)+Pg(x(1)))/(R2h+Rc))/A2; (h1+x1s-H2+H(x)-Pg(x(1))-R1h*x(2))/Lh; (Kt*i-Bb*x(3)-rho*g*H(x)*x(2)/(eta*x(3)))/Jb];
xs = [x2s;qs;ws];
residuo_operacao = f(xs,is)
passos = [1e-6 1e-9 1e-5];
E = diag(passos);
Afd = [(f(xs+E(:,1),is)-f(xs-E(:,1),is))/(2*passos(1)), (f(xs+E(:,2),is)-f(xs-E(:,2),is))/(2*passos(2)), (f(xs+E(:,3),is)-f(xs-E(:,3),is))/(2*passos(3))];
Bfd = (f(xs,is+1e-4)-f(xs,is-1e-4))/(2e-4);
erro_lin = [norm(A-Afd,inf)/norm(A,inf) norm(B-Bfd,inf)/norm(B,inf)]

%% q2c
% PIs em cascata, validacao local e simulacao nao linear de 24 h.
format short g
Gwi = ss(A,B,Cw,0);
Gpi = ss(A,B,Cp,0);
zw = 100
sdw = -15
Pw = Gwi*(s+zw)/s;
fase_w = rad2deg(angle(evalfr(Pw,sdw)))
[Kpw,polos_w] = rlocfind(Pw,sdw)
Kiw = Kpw*zw
C_W = Kpw*(s+zw)/s;
Tw = feedback(C_W*Gwi,1);
dominantes_w = pole(Tw)
Canais = ss(A,B,[Cw;Cp],[0;0]); Tduas = feedback(series(C_W,Canais),1,1,1);
Gpw = minreal(Tduas(2,1));
wteste = [0.01 0.1 1 10];
rw = freqresp(C_W,wteste);
resp_ind = rw.*freqresp(Gpi,wteste)./(1+rw.*freqresp(Gwi,wteste));
erro_FT = max([max(abs(resp_ind-freqresp(Gpw,wteste)),[],'all') abs(dcgain(Gpw)-dcgain(Gpi)/dcgain(Gwi))])
zeta_p = 0.85
wnp = 0.22
sdp = wnp*(-zeta_p+1i*sqrt(1-zeta_p^2))
alvo = -sdp/evalfr(Gpw,sdp)
kpalvo = imag(alvo)/imag(sdp)
kialvo = real(alvo)-kpalvo*real(sdp)
zp = kialvo/kpalvo
Pp = Gpw*(s+zp)/s;
fase_p = rad2deg(angle(evalfr(Pp,sdp)))
[Kpp,polos_p] = rlocfind(Pp,sdp)
Kip = Kpp*zp
C_P = Kpp*(s+zp)/s;
Tp = feedback(C_P*Gpw,1);
ess_linear = abs(1-dcgain(Tp))
info_linear = stepinfo(Tp,'SettlingTimeThreshold',0.02)
mdl = 'q2c_bomba'; load_system(mdl);
in = Simulink.SimulationInput(mdl);
in = in.setModelParameter('StopTime','150','MaxStep','0.15');
in = in.setBlockParameter([mdl '/Comando torneira'],'Amplitude','0');
in = in.setBlockParameter([mdl '/Comando chuveiro'],'PhaseDelay','0');
in = in.setBlockParameter([mdl '/Comando chuveiro'],'PulseWidth','99');
in = in.setBlockParameter([mdl '/Referencia'],'Before','11.5');
ql = 11.5/Rc;
x2l = fzero(@(x) x+Pg(x)-11.5*(1+R2h/Rc),[0 0.99*H2]);
hl = Pg(x2l)-(h1+x1s-H2)+R1h*ql;
wl = sqrt((hl+a2*ql^2)/a0);
il = (rho*g*hl*ql/(eta*wl)+Bb*wl)/Kt;
sub = [mdl '/Planta hidropneumatica'];
in = in.setBlockParameter([sub '/Nivel caixa 2'],'InitialCondition',num2str(x2l,17));
in = in.setBlockParameter([sub '/Vazao no cano 1'],'InitialCondition',num2str(ql,17));
in = in.setBlockParameter([sub '/Rotacao da bomba'],'InitialCondition',num2str(wl,17));
in = in.setBlockParameter([mdl '/PI de pressao/Integral'],'InitialCondition',num2str(wl-ws,17));
in = in.setBlockParameter([mdl '/PI de velocidade/Integral'],'InitialCondition',num2str(il-is,17));
local = sim(in);
p_inicial_local = local.y.Data(1)
info_local = stepinfo(local.y.Data-11.5,local.y.Time,0.5,'SettlingTimeThreshold',0.02)
p_fim_local = local.y.Data(end)
erro_fim_local = abs(12-p_fim_local)
corrente_pico_local = max(local.u.Data)
q_final_local_Lmin = 60000*local.qc.Data(end)
nivel_min_local = min(local.x1.Data)
saida_pressurizada = sim(mdl); out = saida_pressurizada;
pulsos = mod(out.y.Time,7200)>=3600 & mod(out.y.Time,7200)<4200;
trecho_estavel = mod(out.y.Time,7200)>=3900 & mod(out.y.Time,7200)<4200;
p_min_pulso = min(out.p_no.Data(pulsos))
p_estavel_faixa = [min(out.p_no.Data(trecho_estavel)) max(out.p_no.Data(trecho_estavel))]
lim_x1_pulsos = [min(out.x1.Data) max(out.x1.Data)]
lim_x2_pulsos = [min(out.x2.Data) max(out.x2.Data)]
corrente_pico_pulsos = max(out.u.Data)
pico_omega = max(out.omega.Data)
tempo = out.habilitada.Time;
libera = out.habilitada.Data;
bloqueios = find(diff(libera)<0)+1;
quantidade_bloqueios = numel(bloqueios)
tempo_bloqueado_s = sum(diff(tempo).*(libera(1:end-1)==0))
menor_nivel_m = min(out.x1.Data)
pressao_min_chuveiro_mca = min(out.y.Data(pulsos))
volume_chuveiro_L = 1000*out.volume.Data(end)
i_max_bloqueada = max(abs(out.u.Data(libera==0)))
omega_ref_max_bloqueada = max(abs(out.omega_ref.Data(libera==0)))

%% q2d
% Comparacao das tres configuracoes no chuveiro.
format short g
a = saida_aberta; b = saida_fechada; c = saida_pressurizada;
tA = a.y.Time; tB = b.y.Time; tC = c.y.Time;
teste_a = mod(tA,7200)>3601 & mod(tA,7200)<4199;
teste_b = mod(tB,7200)>3601 & mod(tB,7200)<4199;
teste_c = mod(tC,7200)>3601 & mod(tC,7200)<4199;
estavel_c = mod(tC,7200)>3900 & mod(tC,7200)<4199;
p_ch_max = [max(a.p_ch_teste.Data(teste_a)) max(b.p_ch_teste.Data(teste_b)) max(c.y.Data(teste_c))]
p_ch_min_c = min(c.y.Data(teste_c))
p_ch_faixa_regime = [min(c.y.Data(estavel_c)) max(c.y.Data(estavel_c))]
q_ch_pico = 60000*[max(a.qc.Data) max(b.qc.Data) max(c.qc.Data)]
q_t_pico = 60000*[max(a.qt.Data) max(b.qt.Data) max(c.qt.Data)]
vol_ch_L = 1000*[trapz(tA,a.qc.Data) trapz(tB,b.qc.Data) c.volume.Data(end)]
q_ch_faixa_regime = 60000*[min(c.qc.Data(estavel_c)) max(c.qc.Data(estavel_c))]

%% q2_blocos
% Conferencia das realizacoes antigas e atuais dos modelos em blocos.
rmpath('simulink');
antigo_dir = fullfile('simulink','comparacao','antes'); novo_dir = fullfile('simulink','comparacao','depois');
format long g
casos = {'q2a_boia','q2b_fechada'};
for k=1:2, mdl=casos{k}; nomes={fullfile(antigo_dir,[mdl '.slx']),fullfile('simulink',[mdl '.slx'])}; resultados=cell(1,2); for i=1:2, if bdIsLoaded(mdl), close_system(mdl,0); end; load_system(nomes{i}); in=Simulink.SimulationInput(mdl); registros=find_system(mdl,'SearchDepth',1,'BlockType','ToWorkspace'); for j=1:numel(registros), in=in.setBlockParameter(registros{j},'SampleTime','1'); end; resultados{i}=sim(in); end; antigo_out=resultados{1}; novo_out=resultados{2}; erros{k}=[max(abs(antigo_out.y.Data-novo_out.y.Data)) max(abs(antigo_out.x2.Data-novo_out.x2.Data)) max(abs(antigo_out.q12.Data-novo_out.q12.Data)) max(abs(antigo_out.p_no.Data-novo_out.p_no.Data))]; assert(isequal(antigo_out.y.Time,novo_out.y.Time) && all(erros{k}<1e-6)); end
erro_caixas_abertas = erros{1}
erro_caixa_hermetica = erros{2}
amostras = numel(novo_out.y.Time)
if bdIsLoaded('q2c_bomba'), close_system('q2c_bomba',0); end;
mdl = 'q2c_bomba';
load_system(fullfile(antigo_dir,[mdl '.slx']));
in = Simulink.SimulationInput(mdl);
in = in.setModelParameter('StopTime','150','MaxStep','0.15');
in = in.setBlockParameter([mdl '/Comando torneira'],'Amplitude','0');
in = in.setBlockParameter([mdl '/Comando chuveiro'],'PhaseDelay','0');
in = in.setBlockParameter([mdl '/Comando chuveiro'],'PulseWidth','99');
in = in.setBlockParameter([mdl '/Referencia'],'Before','11.5');
ql = 11.5/Rc;
x2l = fzero(@(x) x+Pg(x)-11.5*(1+R2h/Rc),[0 0.99*H2]);
hl = Pg(x2l)-(h1+x1s-H2)+R1h*ql;
wl = sqrt((hl+a2*ql^2)/a0);
il = (rho*g*hl*ql/(eta*wl)+Bb*wl)/Kt;
sub = [mdl '/Planta hidropneumatica'];
in = in.setBlockParameter([sub '/Nivel caixa 2'],'InitialCondition',num2str(x2l,17));
in = in.setBlockParameter([sub '/Vazao no cano 1'],'InitialCondition',num2str(ql,17));
in = in.setBlockParameter([sub '/Rotacao da bomba'],'InitialCondition',num2str(wl,17));
in = in.setBlockParameter([mdl '/PI de pressao/Integral'],'InitialCondition',num2str(wl-ws,17));
in = in.setBlockParameter([mdl '/PI de velocidade/Integral'],'InitialCondition',num2str(il-is,17));
antigo_local = sim(in);
close_system(mdl,0);
load_system(fullfile(novo_dir,[mdl '.slx']));
novo_local = sim(in);
degrau_antigo = stepinfo(antigo_local.y.Data-11.5,antigo_local.y.Time,0.5,'SettlingTimeThreshold',0.02)
degrau_novo = stepinfo(novo_local.y.Data-11.5,novo_local.y.Time,0.5,'SettlingTimeThreshold',0.02)
dif_picos_A = max(novo_local.u.Data)-max(antigo_local.u.Data)
close_system(mdl,0);

%% q2_volume
% Conferencia do volume integrado e da vazao do chuveiro.
format long g
nomes = {fullfile(antigo_dir,[mdl '.slx']),fullfile(novo_dir,[mdl '.slx'])};
for i=1:2, load_system(nomes{i}); if i==1, add_block('simulink/Continuous/Integrator',[mdl '/Volume do chuveiro']); add_block('simulink/Sinks/To Workspace',[mdl '/Registro_volume'],'VariableName','volume','SaveFormat','Timeseries'); add_line(mdl,'Planta hidropneumatica/7','Volume do chuveiro/1'); add_line(mdl,'Volume do chuveiro/1','Registro_volume/1'); end; in=Simulink.SimulationInput(mdl); registros=find_system(mdl,'SearchDepth',1,'BlockType','ToWorkspace'); for j=1:numel(registros), in=in.setBlockParameter(registros{j},'SampleTime','1'); end; resultados{i}=sim(in); close_system(mdl,0); end
a = resultados{1}; b = resultados{2}; pulsos = mod(a.y.Time,7200)>=3600 & mod(a.y.Time,7200)<4200;
grade_igual = isequal(a.qc.Time,b.qc.Time)
amostras = numel(a.qc.Time)
max_dif_qc_m3s = max(abs(a.qc.Data-b.qc.Data))
volume_integrado_L = 1000*[a.volume.Data(end) b.volume.Data(end)]
volume_trapezios_L = 1000*[trapz(a.qc.Time,a.qc.Data) trapz(b.qc.Time,b.qc.Data)]
met_24h = [min(a.x1.Data) min(a.p_no.Data(pulsos)) max(a.u.Data) volume_integrado_L(1); min(b.x1.Data) min(b.p_no.Data(pulsos)) max(b.u.Data) volume_integrado_L(2)]
desvios = diff(met_24h)
addpath('simulink');
