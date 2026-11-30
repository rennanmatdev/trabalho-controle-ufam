% Atualiza os diagramas dos dois limitadores após a revisão F1.
cd('C:/Users/rondy/Downloads/trabalho_controle/trabalho_controle');
addpath('ferramentas');
mdl='q2c_bomba';
if bdIsLoaded(mdl), close_system(mdl,0); end
load_system(fullfile('simulink',[mdl '.slx']));
print_modelo([mdl '/PI de pressao/Ganho e limitacao'], ...
    'figs/q2c_pi_de_pressao_ganho_e_limitacao.png');
print_modelo([mdl '/PI de velocidade/Ganho e limitacao'], ...
    'figs/q2c_pi_de_velocidade_ganho_e_limitacao.png');
print_modelo(mdl,'figs/q2c_simulink.png');
close_system(mdl,0);
