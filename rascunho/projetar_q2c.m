q2_dados;
load('rascunho/q2c_dados_op.mat','x1s','x2s','qs','ws','is','A','B','Cw','Cp');
s = tf('s');
nome = 'logs/q2c.txt';
if isfile(nome), delete(nome); end
diary(nome);
cw('format short g','Gwi = ss(A,B,Cw,0);','Gpi = ss(A,B,Cp,0);', ...
    'zw = 100','sdw = -15','Pw = Gwi*(s+zw)/s;', ...
    'fase_w = rad2deg(angle(evalfr(Pw,sdw)))','[Kpw,polos_w] = rlocfind(Pw,sdw)', ...
    'Kiw = Kpw*zw','C_W = Kpw*(s+zw)/s;', ...
    'Tw = feedback(C_W*Gwi,1);','dominantes_w = pole(Tw)', ...
    ['Canais = ss(A,B,[Cw;Cp],[0;0]); ' ...
     'Tduas = feedback(series(C_W,Canais),1,1,1);'], ...
    'Gpw = minreal(Tduas(2,1));', ...
    'wteste = [0.01 0.1 1 10];', ...
    'rw = freqresp(C_W,wteste);', ...
    'resp_ind = rw.*freqresp(Gpi,wteste)./(1+rw.*freqresp(Gwi,wteste));', ...
    ['erro_FT = max([max(abs(resp_ind-freqresp(Gpw,wteste)),[],''all'') ' ...
     'abs(dcgain(Gpw)-dcgain(Gpi)/dcgain(Gwi))])'], ...
    'zeta_p = 0.85','wnp = 0.22','sdp = wnp*(-zeta_p+1i*sqrt(1-zeta_p^2))', ...
    'alvo = -sdp/evalfr(Gpw,sdp)', 'kpalvo = imag(alvo)/imag(sdp)', ...
    'kialvo = real(alvo)-kpalvo*real(sdp)', 'zp = kialvo/kpalvo', ...
    'Pp = Gpw*(s+zp)/s;', 'fase_p = rad2deg(angle(evalfr(Pp,sdp)))', ...
    '[Kpp,polos_p] = rlocfind(Pp,sdp)', 'Kip = Kpp*zp', ...
    'C_P = Kpp*(s+zp)/s;', 'Tp = feedback(C_P*Gpw,1);', ...
    'ess_linear = abs(1-dcgain(Tp))', 'info_linear = stepinfo(Tp,''SettlingTimeThreshold'',0.02)');
diary off;
assert(Kpw>0 && Kpp>0 && zp>0 && all(real(polos_w)<0) && all(real(polos_p)<0) ...
    && min(abs(polos_w-sdw))<1e-5 && min(abs(polos_p-sdp))<1e-5 && erro_FT<1e-6, ...
    'Q2c: ponto dos LGRs ou conferencia da FT incorretos.');
fig = figure('Visible','off','Color','w','Position',[50 50 980 430]);
tiledlayout(1,2,'Padding','compact','TileSpacing','compact');
nexttile;
hw = tracar_lgr(Pw,sort([0 Kpw logspace(-5,2,1200)]),[0.06 0.35 0.68]);
hold on;
hp = tracar_lgr(Pp,sort([0 Kpp logspace(-4,2,1400)]),[0.84 0.29 0.08]);
plot(sdw,0,'x','Color',[0.06 0.35 0.68],'MarkerSize',12,'LineWidth',2);
text(sdw-11,5,sprintf('K_{p,\\omega} = %.4g',Kpw));
title('LGRs sobrepostos'); xlim([-40 4]); ylim([-13 13]);
legend([hw(1) hp(1)],'Velocidade','Pressao','Location','southwest');
nexttile;
tracar_lgr(Pw,sort([0 Kpw logspace(-5,2,1200)]),[0.64 0.75 0.87]);
hold on;
tracar_lgr(Pp,sort([0 Kpp logspace(-4,2,1400)]),[0.84 0.29 0.08]);
plot(real(sdp)*[1 1],imag(sdp)*[1 -1],'rx','MarkerSize',11,'LineWidth',2);
text(real(sdp)-0.32,imag(sdp)+0.08,sprintf('K_{p,p} = %.4g',Kpp));
xlim([-0.62 0.06]); ylim([-0.33 0.33]); title('Detalhe do LGR de pressao');
salvar_fig('figs/q2c_lgr.png',fig); close(fig);

mdl = 'q2c_bomba';
montar_q2c(mdl,[x1s x2s qs ws],[Kpp Kip ws],[Kpw Kiw is]);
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
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
local = sim(in);
scope_print(mdl,'Scope_ry','figs/q2c_scope_real_ry.png');
scope_print(mdl,'Scope_u','figs/q2c_scope_real_u.png');
print_modelo(mdl,'figs/q2c_simulink.png');
print_modelo(sub,'figs/q2c_planta.png');
scope_reserva(local.y.Time,local.r.Data,local.y.Data,local.u.Data,'figs/q2c', ...
    'Pressao no chuveiro (mca)','Corrente da bomba (A)');
diary(nome);
cw('p_inicial_local = local.y.Data(1)', ...
    'info_local = stepinfo(local.y.Data-11.5,local.y.Time,0.5,''SettlingTimeThreshold'',0.02)', ...
    'p_fim_local = local.y.Data(end)', 'erro_fim_local = abs(12-p_fim_local)', ...
    'corrente_pico_local = max(local.u.Data)', 'q_final_local_Lmin = 60000*local.qc.Data(end)', ...
    'nivel_min_local = min(local.x1.Data)');
diary off;
assert(erro_fim_local<0.02 && min(local.qc.Data)>0,'Q2c: rastreamento local fora do esperado.');
disp('Simulando 24 horas com os pulsos de consumo.');
out = sim(mdl);
pulsos = mod(out.y.Time,7200)>=3600 & mod(out.y.Time,7200)<4200;
trecho_estavel = mod(out.y.Time,7200)>=3900 & mod(out.y.Time,7200)<4200;
diary(nome);
cw('p_min_pulso = min(out.p_no.Data(pulsos))', ...
    'p_estavel_faixa = [min(out.p_no.Data(trecho_estavel)) max(out.p_no.Data(trecho_estavel))]', ...
    'lim_x1_pulsos = [min(out.x1.Data) max(out.x1.Data)]', ...
    'lim_x2_pulsos = [min(out.x2.Data) max(out.x2.Data)]', ...
    'corrente_pico_pulsos = max(out.u.Data)', 'pico_omega = max(out.omega.Data)');
diary off;
save('rascunho/q2c_resultados.mat','out','local');
fig = figure('Visible','off','Color','w','Position',[60 60 950 660]);
tiledlayout(4,1,'Padding','compact','TileSpacing','compact');
th = out.y.Time/3600;
nexttile; plot(th,out.x1.Data,th,out.x2.Data,'LineWidth',1.3); grid on; xlim([0 24]);
ylabel('Nivel (m)'); title('Q2c - Pressurizacao com consumo intermitente'); legend('Caixa 1','Caixa 2','Location','best');
nexttile; plot(th,out.y.Data,th,12*ones(size(th)),'--','LineWidth',1.25); grid on; xlim([0 24]);
ylabel('Pressao (mca)'); legend('Equivalente no chuveiro','Referencia','Location','best');
nexttile; plot(th,60000*out.qt.Data,th,60000*out.qc.Data,'LineWidth',1.2); grid on; xlim([0 24]);
ylabel('Vazao (L/min)'); legend('Torneira','Chuveiro','Location','best');
nexttile; plot(th,out.u.Data,'LineWidth',1.2); grid on; xlim([0 24]); ylabel('Corrente (A)'); xlabel('Tempo (h)');
salvar_fig('figs/q2c_pulsos.png',fig); close(fig);
close_system(mdl,0);
