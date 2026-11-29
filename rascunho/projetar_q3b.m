q3_dados;
if isfile('logs/q3b.txt'), delete('logs/q3b.txt'); end
diary('logs/q3b.txt');
cw('format short g','[A,B,Cm,Dm] = tf2ss(num,den)', ...
    'nctr = rank(ctrb(A,B))','nobs = rank(obsv(A,Cm))', ...
    'Aa = [A zeros(3,1); -Cm 0]', 'Ba = [B;0]', ...
    'nctr_a = rank(ctrb(Aa,Ba))', 'zeta = 0.707','wn = 3', ...
    'pd = wn*(-zeta+1i*sqrt(1-zeta^2))', 'p_desejados = [pd conj(pd) -5 -6]', ...
    'K = place(Aa,Ba,p_desejados)', 'Kx = K(1:3)', 'Ki = -K(4)', ...
    'Acl = Aa-Ba*K;', 'polos_controlador = eig(Acl)', ...
    'T = ss(Acl,[0;0;0;1],[Cm 0],0);', 'ess = abs(1-dcgain(T))', ...
    'p_obs = [-6.5 -7.5 -8.5]', 'L = place(A'',Cm'',p_obs)''', ...
    'polos_observador = eig(A-L*Cm)', ...
    'x0_planta = [0;0;0.001]', 'x0_real = x0_planta', 'y_inicial = Cm*x0_planta', 'x0_observador = zeros(3,1)');
diary off;
assert(nctr==3 && nobs==3 && nctr_a==4 && ess < 1e-9,'Q3b: estrutura ou ganho DC incorreto.');

mdl = 'q3b_obs';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
add_block('simulink/Sources/Step',[mdl '/Referencia'],'Time','0');
criar_ramo([mdl '/Estado real'],A,B,Cm,Kx,Ki,x0_real,[]);
criar_ramo([mdl '/Estado estimado'],A,B,Cm,Kx,Ki,x0_planta,L);
add_line(mdl,'Referencia/1','Estado real/1','autorouting','on');
add_line(mdl,'Referencia/1','Estado estimado/1','autorouting','on');
ligar_sinais(mdl,'Referencia/1','Estado estimado/1','Estado estimado/2');
for reg = {'y_real','u_real','erro_estado'}
    add_block('simulink/Sinks/To Workspace',[mdl '/Registro_' reg{1}], ...
        'VariableName',reg{1},'SaveFormat','Timeseries');
end
add_line(mdl,'Estado real/1','Registro_y_real/1','autorouting','on');
add_line(mdl,'Estado real/2','Registro_u_real/1','autorouting','on');
add_line(mdl,'Estado estimado/3','Registro_erro_estado/1','autorouting','on');
Simulink.BlockDiagram.arrangeSystem(mdl);
set_param(mdl,'StopTime','12','MaxStep','0.005','RelTol','1e-8','AbsTol','1e-10', ...
    'ReturnWorkspaceOutputs','on');
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
out = sim(mdl);
scope_print(mdl,'Scope_ry','figs/q3b_scope_real_ry.png');
scope_print(mdl,'Scope_u','figs/q3b_scope_real_u.png');
print_modelo(mdl,'figs/q3b_simulink.png');
print_modelo([mdl '/Estado real'],'figs/q3b_ramo_real.png');
print_modelo([mdl '/Estado estimado'],'figs/q3b_ramo_estimado.png');
t = out.y.Time;
rr = out.r.Data;
y_real = out.y_real.Data;
u_real = out.u_real.Data;
y_obs = out.y.Data;
u_obs = out.u.Data;
norma_e = vecnorm(out.erro_estado.Data,2,2);
scope_reserva(t,rr,y_obs,u_obs,'figs/q3b','r, y (u.a.)','u (u.a.)');
scope_reserva(t,rr,y_real,u_real,'figs/q3b_estados_reais','r, y (u.a.)','u (u.a.)');
fig = figure('Visible','off','Color','w');
plot(t,y_real,'LineWidth',1.6); hold on; plot(t,y_obs,'--','LineWidth',1.6); yline(1,':');
grid on; xlim([0 4]); xlabel('Tempo (s)'); ylabel('Saida (u.a.)');
title('Q3b - Efeito do erro inicial de estimacao');
legend('Estado medido','Estado estimado','Referencia','Location','southeast');
salvar_fig('figs/q3b_comparacao.png',fig); close(fig);
fig = figure('Visible','off','Color','w');
semilogy(t,max(norma_e,eps),'LineWidth',1.8); grid on;
xlabel('Tempo (s)'); ylabel('Norma Euclidiana do erro (u.a.)');
title('Q3b - Erro de estimacao dos estados');
salvar_fig('figs/q3b_erro_estimacao.png',fig); close(fig);
diary('logs/q3b.txt');
cw('medidas_real = stepinfo(y_real,t,1,''SettlingTimeThreshold'',0.02)', ...
    'medidas_obs = stepinfo(y_obs,t,1,''SettlingTimeThreshold'',0.02)', ...
    'pico_u = [max(abs(u_real)) max(abs(u_obs))]', ...
    'erro_final = abs([1-y_real(end) 1-y_obs(end)])', ...
    'norma_inicio_e_fim = norma_e([1 end])', 'diferenca_max_saidas = max(abs(y_real-y_obs))');
diary off;
assert(max(erro_final)<1e-5 && norma_e(end)<1e-8,'Q3b: erro final fora do esperado.');
close_system(mdl,0);

function criar_ramo(sub,A,B,Cm,Kx,Ki,x0,L)
% A planta entrega y e x. O ganho de estado recebe x ou a estimativa.
add_block('built-in/Subsystem',sub);
add_block('built-in/Inport',[sub '/Referencia']);
add_block('built-in/Outport',[sub '/Saida'],'Port','1');
add_block('built-in/Outport',[sub '/Controle'],'Port','2');
add_block('simulink/Continuous/State-Space',[sub '/Planta'], ...
    'A',mat2str(A,17),'B',mat2str(B,17),'C',mat2str([Cm; eye(3)],17), ...
    'D','zeros(4,1)','X0',mat2str(x0,17));
add_block('simulink/Signal Routing/Demux',[sub '/Saida e estados'],'Outputs','[1 3]');
add_block('simulink/Math Operations/Sum',[sub '/Erro de rastreamento'],'Inputs','+-');
add_block('simulink/Continuous/Integrator',[sub '/Integral do erro']);
add_block('simulink/Math Operations/Gain',[sub '/Ganho integral'],'Gain',num2str(Ki,17));
add_block('simulink/Math Operations/Gain',[sub '/Realimentacao de estados'], ...
    'Gain',mat2str(-Kx,17),'Multiplication','Matrix(K*u)');
add_block('simulink/Math Operations/Sum',[sub '/Lei de controle'],'Inputs','++');
add_line(sub,'Referencia/1','Erro de rastreamento/1','autorouting','on');
add_line(sub,'Lei de controle/1','Planta/1','autorouting','on');
add_line(sub,'Lei de controle/1','Controle/1','autorouting','on');
add_line(sub,'Planta/1','Saida e estados/1','autorouting','on');
add_line(sub,'Saida e estados/1','Erro de rastreamento/2','autorouting','on');
add_line(sub,'Saida e estados/1','Saida/1','autorouting','on');
add_line(sub,'Erro de rastreamento/1','Integral do erro/1','autorouting','on');
add_line(sub,'Integral do erro/1','Ganho integral/1','autorouting','on');
add_line(sub,'Ganho integral/1','Lei de controle/1','autorouting','on');
add_line(sub,'Realimentacao de estados/1','Lei de controle/2','autorouting','on');
if isempty(L)
    add_line(sub,'Saida e estados/2','Realimentacao de estados/1','autorouting','on');
else
    add_block('simulink/Signal Routing/Mux',[sub '/Entradas do observador'],'Inputs','2');
    add_block('simulink/Continuous/State-Space',[sub '/Observador'], ...
        'A',mat2str(A-L*Cm,17),'B',mat2str([B L],17),'C','eye(3)', ...
        'D','zeros(3,2)','X0','zeros(3,1)');
    add_block('simulink/Math Operations/Sum',[sub '/Erro de estimacao'],'Inputs','+-');
    add_block('built-in/Outport',[sub '/Erro de estado'],'Port','3');
    add_line(sub,'Lei de controle/1','Entradas do observador/1','autorouting','on');
    add_line(sub,'Saida e estados/1','Entradas do observador/2','autorouting','on');
    add_line(sub,'Entradas do observador/1','Observador/1','autorouting','on');
    add_line(sub,'Observador/1','Realimentacao de estados/1','autorouting','on');
    add_line(sub,'Saida e estados/2','Erro de estimacao/1','autorouting','on');
    add_line(sub,'Observador/1','Erro de estimacao/2','autorouting','on');
    add_line(sub,'Erro de estimacao/1','Erro de estado/1','autorouting','on');
end
Simulink.BlockDiagram.arrangeSystem(sub);
end
