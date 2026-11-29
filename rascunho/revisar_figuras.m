load_system(fullfile(pwd,'simulink','q1_pmsm.slx'));
if getSimulinkBlockHandle('q1_pmsm/Erro de velocidade')>0
    set_param('q1_pmsm/Erro de velocidade','Name','Erro de w');
end
save_system('q1_pmsm');
print_modelo('q1_pmsm','figs/q1_simulink.png');
close_system('q1_pmsm',0);
load_system(fullfile(pwd,'simulink','q3b_obs.slx'));
out = sim('q3b_obs');
scope_reserva(out.y_real.Time,out.r.Data,out.y_real.Data,out.u_real.Data, ...
    'figs/q3b_estados_reais','r, y (u.a.)','u (u.a.)');
scope_reserva(out.y.Time,out.r.Data,out.y.Data,out.u.Data, ...
    'figs/q3b','r, y (u.a.)','u (u.a.)');
close_system('q3b_obs',0);
