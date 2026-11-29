function ligar_sinais(mdl,ref,saida,controle)
% Dois Scopes e os tres sinais registrados no mesmo passo do solver.
add_block('simulink/Signal Routing/Mux',[mdl '/Mux_ry'],'Inputs','2');
add_block('simulink/Sinks/Scope',[mdl '/Scope_ry']);
add_block('simulink/Sinks/Scope',[mdl '/Scope_u']);
add_line(mdl,ref,'Mux_ry/1','autorouting','on');
add_line(mdl,saida,'Mux_ry/2','autorouting','on');
add_line(mdl,'Mux_ry/1','Scope_ry/1','autorouting','on');
add_line(mdl,controle,'Scope_u/1','autorouting','on');
portas = {ref,saida,controle};
nomes = {'r','y','u'};
for k = 1:3
    bloco = ['Registro_' nomes{k}];
    add_block('simulink/Sinks/To Workspace',[mdl '/' bloco], ...
        'VariableName',nomes{k},'SaveFormat','Timeseries');
    h = add_line(mdl,portas{k},[bloco '/1'],'autorouting','on');
    set_param(h,'Name',nomes{k});
end
end
