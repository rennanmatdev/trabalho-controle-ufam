% Acrescenta Scopes reais para o ramo de estados medidos da Q3b.
cd('C:/Users/rondy/Downloads/trabalho_controle/trabalho_controle');
addpath('ferramentas'); addpath('rascunho');
mdl='q3b_obs';
if bdIsLoaded(mdl), close_system(mdl,0); end
load_system(fullfile('simulink',[mdl '.slx']));
if isempty(find_system(mdl,'SearchDepth',1,'Name','Mux_ry_medido'))
    add_block('simulink/Signal Routing/Mux',[mdl '/Mux_ry_medido'], ...
        'Inputs','2','Position',[930 510 945 562]);
    add_block('simulink/Sinks/Scope',[mdl '/Scope_ry_medido'], ...
        'Position',[990 509 1035 550]);
    add_block('simulink/Sinks/Scope',[mdl '/Scope_u_medido'], ...
        'Position',[990 578 1035 619]);
    add_line(mdl,'Referencia/1','Mux_ry_medido/1','autorouting','on');
    add_line(mdl,'Estado real/1','Mux_ry_medido/2','autorouting','on');
    add_line(mdl,'Mux_ry_medido/1','Scope_ry_medido/1','autorouting','on');
    add_line(mdl,'Estado real/2','Scope_u_medido/1','autorouting','on');
end
Simulink.BlockDiagram.arrangeSystem(mdl);
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
open_system([mdl '/Scope_ry_medido']);
open_system([mdl '/Scope_u_medido']);
out=sim(mdl);
if ~isfile('figs/q3b_medido_scope_real_ry.png')
    scope_print(mdl,'Scope_ry_medido','figs/q3b_medido_scope_real_ry.png');
end
scope_print(mdl,'Scope_u_medido','figs/q3b_medido_scope_real_u.png');
save_system(mdl);
close_system(mdl,0);
disp('F10: Scopes reais do ramo medido capturados.');
