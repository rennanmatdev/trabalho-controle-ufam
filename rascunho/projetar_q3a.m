q3_dados;
if isfile('logs/q3a.txt'), delete('logs/q3a.txt'); end
diary('logs/q3a.txt');
cw('format short g', 'polo = pole(G)', ...
    'sigma_todos = roots([8 -4*den(2) 2*p1*den(2) den(4)-p1*den(3)])', ...
    'sigma = sort(real(sigma_todos(abs(imag(sigma_todos)) < 1e-9 & real(sigma_todos)>0)))', ...
    'ganho_puro = (2*den(2)*sigma - den(3))/50', ...
    'terceiro_polo = -den(2)+2*sigma', ...
    'ganhos_admissiveis = ganho_puro(ganho_puro>=0 & terceiro_polo<0)', ...
    'zeta = 0.5', 'wn = 10', 'pd = wn*(-zeta+1i*sqrt(1-zeta^2))', ...
    'fase_falta = mod(rad2deg(angle(-1/evalfr(G,pd))),360)', ...
    'z = 10.75','ang_p = rad2deg(angle(pd+z))-fase_falta/2', ...
    'h = -real(pd)+imag(pd)/tand(ang_p)', ...
    'Cforma = ((s+z)/(s+h))^2;', 'P = Cforma*G;', ...
    'fase = rad2deg(angle(evalfr(P,pd)))', ...
    '[K,polos] = rlocfind(P,pd)', 'min(abs(polos-pd))', ...
    'zeta_obtido = -real(pd)/abs(pd)', 'C3 = K*Cforma;', ...
    'polos_sem_cancelar = pole(feedback(C3*G,1))', ...
    'Kp = dcgain(C3*G)', 'ess_percentual = 100/(1+Kp)', ...
    'T3 = feedback(K*P,1);', 'stepinfo(T3,''SettlingTimeThreshold'',0.02)');
diary off;
assert(min(abs(polos-pd)) < 1e-8 && ess_percentual <= 4 && max(real(polos)) < real(pd)+1e-7,'Q3a fora da especificacao.');
fig = figure('Visible','off','Color','w');
tracar_lgr(G,[0 logspace(-6,2,1400)],[0 0.32 0.62]);
sgrid(0.5,[]); hold on;
plot([-5 0 -5],sqrt(3)*[5 0 -5],'k:');
title('Q3a - LGR da planta v2 e reta de amortecimento 0,5'); xlim([-11 2]); ylim([-9 9]);
salvar_fig('figs/q3a_lgr_planta.png',fig); close(fig);
fig = figure('Visible','off','Color','w');
tracar_lgr(P,sort([0 logspace(-6,3.5,1900) K]),[0 0.32 0.62]);
plot([-9 0 -9],sqrt(3)*[9 0 -9],'k:');
plot(real(pd),[imag(pd) -imag(pd)],'rx','MarkerSize',14,'LineWidth',2);
text(real(pd)+0.4,imag(pd)+0.7,sprintf('K = %.4f',K));
title('Q3a - LGR com dois estágios de avanço'); xlim([-13 3]); ylim([-13 13]);
salvar_fig('figs/q3a_lgr.png',fig); close(fig);
mdl = 'q3a';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
add_block('simulink/Sources/Step',[mdl '/Referencia'],'Time','0');
add_block('simulink/Math Operations/Sum',[mdl '/Erro'],'Inputs','+-');
[num_c,den_c] = tfdata(C3,'v');
add_block('simulink/Continuous/Transfer Fcn',[mdl '/Compensador'], ...
    'Numerator',mat2str(num_c,17),'Denominator',mat2str(den_c,17));
add_block('simulink/Continuous/Transfer Fcn',[mdl '/Planta'], ...
    'Numerator',mat2str(num,17),'Denominator',mat2str(den,17));
add_line(mdl,'Referencia/1','Erro/1');
add_line(mdl,'Erro/1','Compensador/1');
add_line(mdl,'Compensador/1','Planta/1');
add_line(mdl,'Planta/1','Erro/2','autorouting','on');
ligar_sinais(mdl,'Referencia/1','Planta/1','Compensador/1');
Simulink.BlockDiagram.arrangeSystem(mdl);
set_param(mdl,'StopTime','15','MaxStep','0.025','RelTol','1e-8','AbsTol','1e-10', ...
    'ReturnWorkspaceOutputs','on');
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
out = sim(mdl);
scope_print(mdl,'Scope_ry','figs/q3a_scope_real_ry.png');
scope_print(mdl,'Scope_u','figs/q3a_scope_real_u.png');
print_modelo(mdl,'figs/q3a_simulink.png');
ts = out.y.Time;
rr = out.r.Data;
yy = out.y.Data;
uu = out.u.Data;
scope_reserva(ts,rr,yy,uu,'figs/q3a','r, y (u.a.)','u (u.a.)');
diary('logs/q3a.txt');
cw('stepinfo(yy,ts,dcgain(T3),''SettlingTimeThreshold'',0.02)', ...
    'max(abs(uu))', 'erro_sim_percentual = 100*abs(rr(end)-yy(end))');
diary off;
assert(erro_sim_percentual <= 4,'Erro do Simulink fora da especificacao.');
close_system(mdl,0);
