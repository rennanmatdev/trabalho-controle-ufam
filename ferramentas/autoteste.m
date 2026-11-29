% AUTOTESTE  Etapa 0: testa TODA a cadeia de evidências antes do trabalho de verdade.
% Rodar com MATLAB com desktop visível. Gera arquivos em teste/ e logs/autoteste.txt
% Critério: todos os PNG existem e, ABERTOS, mostram o que deveriam.
raiz = fileparts(fileparts(mfilename('fullpath')));
cd(raiz); addpath(fullfile(raiz, 'ferramentas'));
if ~exist('teste', 'dir'), mkdir('teste'); end
if exist('logs/autoteste.txt', 'file'), delete('logs/autoteste.txt'); end

% 1) Transcrição estilo Command Window
diary('logs/autoteste.txt');
cw('s = tf(''s'');', 'Gt = 1/(s*(s+2))', '[K,polos] = rlocfind(Gt, -1+1i)');
diary off;

% 2) LGR com ponto marcado
figure; rlocus(Gt); hold on; sgrid(0.707, []);
plot(-1, 1, 'rx', 'MarkerSize', 14, 'LineWidth', 2); plot(-1, -1, 'rx', 'MarkerSize', 14, 'LineWidth', 2);
title('Autoteste: LGR com ponto do rlocfind');
salvar_fig('teste/lgr.png');

% 3) Modelo Simulink mínimo: r -> soma -> ganho -> planta -> y, scopes separados
mdl = 'autoteste_mdl';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); open_system(mdl);
add_block('simulink/Sources/Step', [mdl '/r']);
add_block('simulink/Math Operations/Sum', [mdl '/Soma'], 'Inputs', '+-');
add_block('simulink/Math Operations/Gain', [mdl '/K'], 'Gain', '2');
add_block('simulink/Continuous/Transfer Fcn', [mdl '/Planta'], 'Numerator', '1', 'Denominator', '[1 2 0]');
add_block('simulink/Signal Routing/Mux', [mdl '/Mux'], 'Inputs', '2');
add_block('simulink/Sinks/Scope', [mdl '/Scope_ry']);
add_block('simulink/Sinks/Scope', [mdl '/Scope_u']);
add_line(mdl, 'r/1', 'Soma/1'); add_line(mdl, 'Soma/1', 'K/1'); add_line(mdl, 'K/1', 'Planta/1');
add_line(mdl, 'Planta/1', 'Soma/2', 'autorouting', 'on');
add_line(mdl, 'r/1', 'Mux/1', 'autorouting', 'on'); add_line(mdl, 'Planta/1', 'Mux/2', 'autorouting', 'on');
add_line(mdl, 'Mux/1', 'Scope_ry/1'); add_line(mdl, 'K/1', 'Scope_u/1', 'autorouting', 'on');
Simulink.BlockDiagram.arrangeSystem(mdl);
set_param(mdl, 'StopTime', '10');
save_system(mdl, fullfile(raiz, 'teste', [mdl '.slx']));
out = sim(mdl); %#ok<NASGU>
print_modelo(mdl, 'teste/diagrama.png');

% 4) Print da janela real do scope (pode falhar: aí vale o 5)
try
    scope_print(mdl, 'Scope_ry', 'teste/scope_real_ry.png');
catch erro
    fprintf(2, 'scope_print falhou: %s\n', erro.message);
end

% 5) Reserva: gráficos no formato de scope
t = linspace(0, 10, 500)'; [yy, tt] = step(feedback(2*Gt, 1), t);
scope_reserva(tt, ones(size(tt)), yy, 2*(1 - yy), 'teste/reserva', 'y', 'u');

disp('AUTOTESTE TERMINADO: abra cada PNG em teste/ e confira.');
