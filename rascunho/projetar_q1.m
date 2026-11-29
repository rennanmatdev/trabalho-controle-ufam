q1_dados;
abrir_log('q1a');
cw('format short g','zeta_e = 0.9', '[~,d] = tfdata(P0,''v'')', ...
    'A2 = d(2)/d(1)', 'B0 = d(3)/d(1)', 'C0 = d(4)/d(1)', ...
    'Bc = Kin*J/d(1)', 'Cc = Kin*Bm/d(1)', ...
    'r_e = @(sig) A2-2*sig;', ...
    'ganho_e = @(sig) ((sig/zeta_e)^2 + 2*sig*r_e(sig) - B0)/Bc;', ...
    'cond_e = @(sig) (sig/zeta_e)^2*r_e(sig)-C0-Cc*ganho_e(sig);', ...
    'sig_e = fzero(cond_e,[0.35*A2 0.5*A2])', ...
    'pd_e = sig_e*(-1+1i*sqrt(1-zeta_e^2)/zeta_e)', ...
    'fase_e = rad2deg(angle(evalfr(Pkc,pd_e)))', ...
    '[Kc,polos_e] = rlocfind(Pkc,pd_e)', 'min(abs(polos_e-pd_e))', ...
    'Gint = KT*Kin/(D0+Kc*Kin*(Bm+s*J));', '[num_int,den_int] = tfdata(Gint,''v'')');
diary off;
assert(Kc>0 && min(abs(polos_e-pd_e))<1e-7,'Ponto da malha eletrica fora do LGR.');
abrir_log('q1b');
cw('zeta = 0.707','wn = 15', 'pd = wn*(-zeta+1i*sqrt(1-zeta^2))', ...
    'q = -pd/evalfr(Gint,pd)', 'Kp_alvo = imag(q)/imag(pd)', ...
    'Ki_alvo = real(q)-Kp_alvo*real(pd)', 'z = Ki_alvo/Kp_alvo', ...
    'Ppi = ((s+z)/s)*Gint;', 'fase_pi = rad2deg(angle(evalfr(Ppi,pd)))', ...
    '[Kp,polos_PI] = rlocfind(Ppi,pd)', 'min(abs(polos_PI-pd))', ...
    'Ki = Kp*z','C1 = Kp*(s+z)/s;', 'T = feedback(C1*Gint,1);', ...
    'erro_analitico = abs(1-dcgain(T))');
diary off;
assert(z>0 && Kp>0 && min(abs(polos_PI-pd))<1e-7 && erro_analitico<1e-10, ...
    'Q1b: conferir ponto, ganhos ou erro analitico.');
abrir_log('q1c');
cw('F = z/(s+z);','TF = minreal(F*T);', 'zero(T)', 'zero(TF)', ...
    'med_sem = stepinfo(T,''SettlingTimeThreshold'',0.02)', ...
    'med_com = stepinfo(TF,''SettlingTimeThreshold'',0.02)');
diary off;
assert(med_com.Overshoot < med_sem.Overshoot,'Q1c: pre-filtro nao reduziu o sobressinal.');

fig = figure('Visible','off','Color','w');
h1 = tracar_lgr(Pkc,sort([0 Kc logspace(-5,-0.5,1400)]),[0.05 0.3 0.65]);
hold on;
h2 = tracar_lgr(Ppi,sort([0 Kp logspace(-5,0,1900)]),[0.8 0.28 0.06]);
h3 = plot(real(pd_e)*[1 1],imag(pd_e)*[1 -1],'x','Color',[0.08 0.24 0.50],'MarkerSize',12,'LineWidth',2);
h4 = plot(real(pd)*[1 1],imag(pd)*[1 -1],'x','Color',[0.75 0.13 0.05],'MarkerSize',12,'LineWidth',2);
text(real(pd_e)+12,imag(pd_e)+12,sprintf('K_c = %.5g',Kc));
text(real(pd)+10,imag(pd)+9,sprintf('K_p = %.5g',Kp));
plot([0 -270],[0 270*sqrt(1-zeta_e^2)/zeta_e],'k:',[0 -270],[0 -270*sqrt(1-zeta_e^2)/zeta_e],'k:','HandleVisibility','off');
plot([0 -140],[0 140*sqrt(1-zeta^2)/zeta],'k:',[0 -140],[0 -140*sqrt(1-zeta^2)/zeta],'k:','HandleVisibility','off');
legend([h1(1) h2(1) h3 h4],{'Malha de corrente','Malha de velocidade','Ponto de K_c','Ponto de K_p'},'Location','southwest');
xlim([-270 40]); ylim([-145 145]); title('Q1 - LGR das malhas de corrente e velocidade');
salvar_fig('figs/q1_lgr.png',fig); close(fig);

mdl = 'q1_pmsm';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
tf_bloco(mdl,'Prefiltro',F,[120 72 190 108]);
tf_bloco(mdl,'PI de velocidade',C1,[345 142 425 178]);
tf_bloco(mdl,'Inversor',G3,[552 142 620 178]);
tf_bloco(mdl,'Eletrica G1',G1,[755 142 820 178]);
tf_bloco(mdl,'Mecanica G2',G2,[960 142 1035 178]);
bloques = {
    'simulink/Sources/Step','Referencia',[35 142 66 178],'Time','0';
    'simulink/Sources/Constant','Ativar prefiltro',[122 193 184 219],'Value','1';
    'simulink/Signal Routing/Switch','Selecao',[225 130 265 190],'Threshold','0.5';
    'simulink/Math Operations/Sum','Erro de w',[294 146 320 174],'Inputs','+-';
    'simulink/Math Operations/Sum','Erro de corrente',[480 146 506 174],'Inputs','+-';
    'simulink/Math Operations/Sum','Tensao liquida',[683 146 710 174],'Inputs','+-';
    'simulink/Math Operations/Gain','Torque KT',[866 142 908 178],'Gain',num2str(KT,16);
    'simulink/Math Operations/Gain','Realimentacao Kc',[610 232 667 267],'Gain',num2str(Kc,16);
    'simulink/Math Operations/Gain','Forca eletromotriz Kb',[814 308 881 343],'Gain',num2str(Kb,16)
};
for k = 1:size(bloques,1)
    add_block(bloques{k,1},[mdl '/' bloques{k,2}],'Position',bloques{k,3},bloques{k,4},bloques{k,5});
end
set_param([mdl '/Referencia'],'After','100');
for bloco = {'Realimentacao Kc','Forca eletromotriz Kb'}
    set_param([mdl '/' bloco{1}],'Orientation','left');
end
conexoes = {
    'Referencia/1','Prefiltro/1'; 'Prefiltro/1','Selecao/1'; 'Ativar prefiltro/1','Selecao/2';
    'Referencia/1','Selecao/3'; 'Selecao/1','Erro de w/1';
    'Erro de w/1','PI de velocidade/1'; 'PI de velocidade/1','Erro de corrente/1';
    'Erro de corrente/1','Inversor/1'; 'Inversor/1','Tensao liquida/1';
    'Tensao liquida/1','Eletrica G1/1'; 'Eletrica G1/1','Torque KT/1';
    'Torque KT/1','Mecanica G2/1'; 'Mecanica G2/1','Erro de w/2';
    'Eletrica G1/1','Realimentacao Kc/1'; 'Realimentacao Kc/1','Erro de corrente/2';
    'Mecanica G2/1','Forca eletromotriz Kb/1'; 'Forca eletromotriz Kb/1','Tensao liquida/2'
};
for k = 1:size(conexoes,1)
    add_line(mdl,conexoes{k,1},conexoes{k,2},'autorouting','on');
end
ligar_sinais(mdl,'Referencia/1','Mecanica G2/1','PI de velocidade/1');
extras = {'iq','Eletrica G1/1',[1055 240 1145 270]; 'vq','Inversor/1',[540 55 620 85]};
for k = 1:size(extras,1)
    reg = ['Registro_' extras{k,1}];
    add_block('simulink/Sinks/To Workspace',[mdl '/' reg], ...
        'Position',extras{k,3},'VariableName',extras{k,1},'SaveFormat','Timeseries');
    add_line(mdl,extras{k,2},[reg '/1'],'autorouting','on');
end
handles = find_system(mdl,'SearchDepth',1,'FindAll','on','Type','block');
pos = get_param(handles,'Position');
locais = {'Mux_ry',[1150 145 1160 215];'Scope_ry',[1198 160 1245 200]; ...
    'Scope_u',[455 54 502 90];'Registro_u',[348 54 433 85]; ...
    'Registro_r',[25 50 100 80];'Registro_y',[1085 53 1173 83]};
Simulink.BlockDiagram.arrangeSystem(mdl);
for k = 1:numel(handles), set_param(handles(k),'Position',pos{k}); end
for k = 1:size(locais,1), set_param([mdl '/' locais{k,1}],'Position',locais{k,2}); end
Simulink.BlockDiagram.routeLine(find_system(mdl,'SearchDepth',1,'FindAll','on','Type','line'));
set_param(mdl,'StopTime','1.5','MaxStep','0.0005','RelTol','1e-8','AbsTol','1e-10', ...
    'ReturnWorkspaceOutputs','on');
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
com = sim(mdl);
scope_print(mdl,'Scope_ry','figs/q1_scope_real_ry.png');
scope_print(mdl,'Scope_u','figs/q1_scope_real_u.png');
print_modelo(mdl,'figs/q1_simulink.png');
in = Simulink.SimulationInput(mdl);
sem = sim(in.setBlockParameter([mdl '/Ativar prefiltro'],'Value','0'));
sem_kc = sim(in.setBlockParameter([mdl '/Realimentacao Kc'],'Gain','0'));
scope_reserva(com.y.Time,com.r.Data,com.y.Data,com.u.Data,'figs/q1','Velocidade (rad/s)','i_{qs,r} (A)');
fig = figure('Visible','off','Color','w');
plot(com.y.Time,com.y.Data,'LineWidth',1.7); hold on;
plot(sem.y.Time,sem.y.Data,'LineWidth',1.7);
plot(sem_kc.y.Time,sem_kc.y.Data,'LineWidth',1.7);
yline(100,'k--'); grid on;
xlabel('Tempo (s)'); ylabel('Velocidade (rad/s)');
legend('K_c e pre-filtro','K_c sem pre-filtro','Pre-filtro com K_c = 0','Referencia','Location','southeast');
title('Q1 - Efeito da realimentacao de corrente e do pre-filtro');
salvar_fig('figs/q1_comparacao.png',fig); close(fig);
abrir_log('q1d');
cw('sim_com = stepinfo(com.y.Data,com.y.Time,100,''SettlingTimeThreshold'',0.02)', ...
    'sim_sem = stepinfo(sem.y.Data,sem.y.Time,100,''SettlingTimeThreshold'',0.02)', ...
    'sim_sem_kc = stepinfo(sem_kc.y.Data,sem_kc.y.Time,100,''SettlingTimeThreshold'',0.02)', ...
    'pico_u = [max(abs(com.u.Data)) max(abs(sem.u.Data)) max(abs(sem_kc.u.Data))]', ...
    'pico_iq = [max(abs(com.iq.Data)) max(abs(sem.iq.Data)) max(abs(sem_kc.iq.Data))]', ...
    'pico_vq = [max(abs(com.vq.Data)) max(abs(sem.vq.Data)) max(abs(sem_kc.vq.Data))]', ...
    'erro_ao_fim = abs(100-[com.y.Data(end) sem.y.Data(end) sem_kc.y.Data(end)])');
diary off;
assert(sim_com.Overshoot<sim_sem.Overshoot && erro_ao_fim(1)<1e-3,'Q1: simulacao fora do esperado.');
close_system(mdl,0);

function abrir_log(item)
nome = ['logs/' item '.txt'];
if isfile(nome), delete(nome); end
diary(nome);
end

function tf_bloco(mdl,nome,G,pos)
[num,den] = tfdata(G,'v');
add_block('simulink/Continuous/Transfer Fcn',[mdl '/' nome], ...
    'Position',pos,'Numerator',mat2str(num,17),'Denominator',mat2str(den,17));
end
