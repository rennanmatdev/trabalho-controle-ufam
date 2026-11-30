q4_dados;
abrir_log('q4b');
cw('format short g','rpm_coroa = 25', 'wref', 'z = 10', 'pd = -4', ...
    'P = Gm*(s+z)/s;', 'fase = rad2deg(angle(evalfr(P,pd)))', ...
    '[Kp,polos] = rlocfind(P,pd)', 'min(abs(polos-pd))', ...
    'Ki = Kp*z', 'PI = Kp*(s+z)/s;', 'T = feedback(PI*Gm,1);', ...
    'ess = abs(1-dcgain(T))', 'stepinfo(wref*T,''SettlingTimeThreshold'',0.02)');
diary off;
assert(ess<1e-9 && min(abs(polos-pd))<1e-8,'Q4b: verificar ponto do LGR.');
fig = figure('Visible','off','Color','w');
tracar_lgr(P,sort([0 Kp logspace(-5,0.7,1500)]),[0.05 0.3 0.65]);
plot(pd,0,'rx','MarkerSize',12,'LineWidth',2);
text(pd-1.4,1.45,sprintf('K = %.6f',Kp));
title('Q4b - LGR do PI de velocidade (detalhe do polo dominante)');
xlim([-13 2]); ylim([-5 5]);
salvar_fig('figs/q4b_lgr.png',fig); close(fig);

mdl = 'q4b_vel';
novo(mdl);
add_block('simulink/Sources/Step',[mdl '/Referencia do motor'],'Time','0', ...
    'After',num2str(wref,17),'Position',[30 104 65 136]);
add_block('simulink/Math Operations/Sum',[mdl '/Erro'],'Inputs','+-','Position',[123 108 149 134]);
bloco_tf(mdl,'PI de velocidade',PI,[195 102 280 138]);
bloco_tf(mdl,'Motor DC',Gm,[345 102 419 138]);
ligar(mdl,{'Referencia do motor/1','Erro/1';'Erro/1','PI de velocidade/1'; ...
    'PI de velocidade/1','Motor DC/1';'Motor DC/1','Erro/2'});
ligar_sinais(mdl,'Referencia do motor/1','Motor DC/1','PI de velocidade/1');
locais = {'Registro_r',[26 25 106 55]; 'Registro_u',[217 26 300 55]; 'Scope_u',[333 23 381 63]; ...
    'Registro_y',[474 26 553 55]; 'Mux_ry',[488 103 498 154]; 'Scope_ry',[544 105 591 149]};
arrumar(mdl,locais);
preparar(mdl,'4','0.005');
out = sim(mdl);
evidencias(mdl,'q4b',out,'Velocidade do motor (rad/s)','Tensao (V)');
abrir_log_append('q4b');
cw('info_b = stepinfo(out.y.Data,out.y.Time,wref,''SettlingTimeThreshold'',0.02)', ...
    'rpm_coroa_final = out.y.Data(end)*60/(2*pi*N)', 'Va_max = max(abs(out.u.Data))');
diary off;
assert(info_b.SettlingTime <= 4,'Q4b: acomodacao maior que 4 s.');
close_system(mdl,0);

% Desligamento de Va a partir do regime, integrando o decaimento em malha aberta.
abrir_log('q4d');
cw('x_reg = -(Am\(Bm_in*Vreg))', 'tempo_freio = (0:1e-5:0.3)'';', ...
    'motor_freio = ss(Am,[0;0],Cm,0);', ...
    'wf = initial(motor_freio,x_reg,tempo_freio);', ...
    'delta_theta = -k*Cm*(Am\x_reg)', 'delta_sim = k*trapz(tempo_freio,wf)', ...
    'delta_m = a*delta_theta', 'theta_abre = pi/2-delta_theta', ...
    'theta_fecha = delta_theta', 'sensores_graus = rad2deg([theta_abre theta_fecha])');
diary off;
assert(abs(delta_sim-delta_theta)<1e-8,'Frenagem analitica e simulada divergiram.');

mdl = 'q4c_fimcurso';
novo(mdl);
add_block('simulink/Sources/Step',[mdl '/Comando de abertura'],'Time','30', ...
    'Before','1','After','0','Position',[34 103 74 137]);
add_block('simulink/Math Operations/Gain',[mdl '/Referencia angular'], ...
    'Gain','pi/2','Position',[132 35 190 70]);
add_block('simulink/Signal Routing/Switch',[mdl '/Sentido'], ...
    'Threshold','0.5','Position',[420 89 458 151]);
criar_rele(mdl,'Fim aberto',theta_abre,[215 195 260 228]);
criar_rele(mdl,'Fim fechado',-theta_fecha,[215 305 260 338]);
add_block('simulink/Math Operations/Gain',[mdl '/Abrir'], ...
    'Gain',num2str(Vreg,17),'Position',[311 195 369 228]);
add_block('simulink/Math Operations/Gain',[mdl '/Fechar'], ...
    'Gain',num2str(-Vreg,17),'Position',[311 305 369 338]);
add_block('simulink/Math Operations/Gain',[mdl '/Inverter angulo'], ...
    'Gain','-1','Position',[115 304 167 340]);
bloco_tf(mdl,'Motor DC',Gm,[520 103 594 137]);
add_block('simulink/Math Operations/Gain',[mdl '/Relacao pneu e pivô'], ...
    'Gain',num2str(k,17),'Position',[651 102 714 138]);
add_block('simulink/Continuous/Integrator',[mdl '/Angulo do portao'], ...
    'Position',[766 102 805 138]);
add_block('simulink/Math Operations/Gain',[mdl '/Arco na ponta'], ...
    'Gain',num2str(a,17),'Position',[872 242 923 278]);
add_block('simulink/Sinks/To Workspace',[mdl '/Registro_arco'], ...
    'Position',[972 244 1054 276],'VariableName','arco_ponta','SaveFormat','Timeseries');
add_block('simulink/Sinks/To Workspace',[mdl '/Registro_w'], ...
    'Position',[556 50 625 80],'VariableName','w_motor','SaveFormat','Timeseries');
ligar(mdl,{'Comando de abertura/1','Referencia angular/1'; 'Comando de abertura/1','Sentido/2'; ...
    'Fim aberto/1','Abrir/1'; 'Fim fechado/1','Fechar/1'; 'Abrir/1','Sentido/1'; 'Fechar/1','Sentido/3'; ...
    'Sentido/1','Motor DC/1'; 'Motor DC/1','Relacao pneu e pivô/1'; 'Motor DC/1','Registro_w/1'; ...
    'Relacao pneu e pivô/1','Angulo do portao/1'; 'Angulo do portao/1','Fim aberto/1'; ...
    'Angulo do portao/1','Inverter angulo/1'; 'Inverter angulo/1','Fim fechado/1'; ...
    'Angulo do portao/1','Arco na ponta/1'; 'Arco na ponta/1','Registro_arco/1'});
ligar_sinais(mdl,'Referencia angular/1','Angulo do portao/1','Sentido/1');
locais = {'Registro_r',[251 34 335 66]; 'Registro_u',[434 194 514 227]; 'Scope_u',[427 14 476 60]; ...
    'Registro_y',[856 48 937 81]; 'Mux_ry',[868 104 878 165]; 'Scope_ry',[966 108 1021 154]};
arrumar(mdl,locais);
preparar(mdl,'60','0.025');
ajustado = sim(mdl);
evidencias(mdl,'q4c',ajustado,'Angulo do portao (rad)','Tensao (V)');
in = Simulink.SimulationInput(mdl);
in = in.setBlockParameter([mdl '/Fim aberto'],'OnSwitchValue',num2str(pi/2,17));
in = in.setBlockParameter([mdl '/Fim aberto'],'OffSwitchValue',num2str(pi/2-1e-5,17));
in = in.setBlockParameter([mdl '/Fim fechado'],'OnSwitchValue','0');
in = in.setBlockParameter([mdl '/Fim fechado'],'OffSwitchValue','-1e-5');
no_batente = sim(in);
abrir_log('q4c');
cw('theta_c = no_batente.y.Data;', 't_c = no_batente.y.Time;', ...
    'extremos_nominais_graus = rad2deg([min(theta_c) max(theta_c)])', ...
    'arco_nominal = [min(no_batente.arco_ponta.Data) max(no_batente.arco_ponta.Data)]', ...
    'off = find(abs(diff(no_batente.u.Data)) > Vreg/2)+1;', 'instantes_comutacao_nominal = t_c(off)');
diary off;
abrir_log_append('q4d');
cw('theta_d = ajustado.y.Data;', 't_d = ajustado.y.Time;', ...
    'theta_pos_abertura = theta_d(find(t_d<30,1,''last''))', 'theta_pos_fechamento = theta_d(end)', ...
    'erros_terminais_graus = rad2deg([theta_pos_abertura-pi/2 theta_pos_fechamento])', ...
    'arco_ajustado = [min(ajustado.arco_ponta.Data) max(ajustado.arco_ponta.Data)]', ...
    'pico_tensao = max(abs(ajustado.u.Data))');
diary off;
assert(max(abs(erros_terminais_graus))<0.001,'Q4d: verificar posicao final.');
fig = figure('Visible','off','Color','w');
tiledlayout(3,1,'Padding','compact','TileSpacing','compact');
nexttile; plot(t_d,rad2deg(ajustado.r.Data),'k--',t_d,rad2deg(theta_d),'LineWidth',1.6); grid on;
ylabel('Ângulo (graus)'); legend('Comando','Posição','Location','best'); title('Q4c — Ciclo com fins de curso');
nexttile; plot(t_d,ajustado.arco_ponta.Data,'LineWidth',1.6); grid on; ylabel('Arco na ponta (m)');
nexttile; plot(t_d,ajustado.u.Data,'LineWidth',1.6); grid on; ylabel('Tensão (V)'); xlabel('Tempo (s)');
salvar_fig('figs/q4c_ciclo.png',fig); close(fig);
fig = figure('Visible','off','Color','w');
tiledlayout(2,1,'Padding','compact','TileSpacing','compact');
nexttile; plot(t_c,1000*(rad2deg(theta_c)-90),t_d,1000*(rad2deg(theta_d)-90),'LineWidth',1.6);
yline(0,'k:'); xlim([23.96 24.15]); ylim([-80 90]); grid on; ylabel('Desvio de 90 graus (10^{-3} grau)');
title('Q4d — Efeito do adiantamento dos sensores');
legend('Sensor no batente','Sensor antecipado','Location','southeast');
nexttile; plot(t_c,1000*rad2deg(theta_c),t_d,1000*rad2deg(theta_d),'LineWidth',1.6);
yline(0,'k:'); xlim([53.95 54.2]); ylim([-90 80]); grid on; ylabel('Desvio de 0 grau (10^{-3} grau)'); xlabel('Tempo (s)');
salvar_fig('figs/q4d_batentes.png',fig); close(fig);
close_system(mdl,0);

function abrir_log(item)
nome = ['logs/' item '.txt'];
if isfile(nome), delete(nome); end
diary(nome);
end
function abrir_log_append(item)
diary(['logs/' item '.txt']);
end
function novo(mdl)
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
end
function bloco_tf(mdl,nome,G,pos)
[n,d] = tfdata(G,'v');
add_block('simulink/Continuous/Transfer Fcn',[mdl '/' nome], ...
    'Position',pos,'Numerator',mat2str(n,17),'Denominator',mat2str(d,17));
end
function ligar(mdl,ligacoes)
for k = 1:size(ligacoes,1)
    add_line(mdl,ligacoes{k,1},ligacoes{k,2},'autorouting','on');
end
end
function criar_rele(mdl,nome,angulo,pos)
add_block('simulink/Discontinuities/Relay',[mdl '/' nome], ...
    'Position',pos,'OnSwitchValue',num2str(angulo,17), ...
    'OffSwitchValue',num2str(angulo-1e-5,17),'OnOutputValue','0','OffOutputValue','1');
end
function arrumar(mdl,locais)
h = find_system(mdl,'SearchDepth',1,'FindAll','on','Type','block');
pos = get_param(h,'Position');
Simulink.BlockDiagram.arrangeSystem(mdl);
for k = 1:numel(h), set_param(h(k),'Position',pos{k}); end
for k = 1:size(locais,1), set_param([mdl '/' locais{k,1}],'Position',locais{k,2}); end
Simulink.BlockDiagram.routeLine(find_system(mdl,'SearchDepth',1,'FindAll','on','Type','line'));
end
function preparar(mdl,fim,passo)
set_param(mdl,'StopTime',fim,'Solver','ode15s','MaxStep',passo,'RelTol','1e-8','AbsTol','1e-10', ...
    'ReturnWorkspaceOutputs','on');
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
end
function evidencias(mdl,item,out,nom_y,nom_u)
p = ['figs/' item];
scope_print(mdl,'Scope_ry',[p '_scope_real_ry.png']);
scope_print(mdl,'Scope_u',[p '_scope_real_u.png']);
print_modelo(mdl,[p '_simulink.png']);
scope_reserva(out.y.Time,out.r.Data,out.y.Data,out.u.Data,p,nom_y,nom_u);
end
