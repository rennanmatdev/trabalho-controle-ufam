function verificar_ambiente()
% VERIFICAR_AMBIENTE  Etapa 0: confere versão, licenças e funções. Saída em logs/ambiente.txt
raiz = fileparts(fileparts(mfilename('fullpath')));
if ~exist(fullfile(raiz, 'logs'), 'dir'), mkdir(fullfile(raiz, 'logs')); end
arq = fullfile(raiz, 'logs', 'ambiente.txt');
if exist(arq, 'file'), delete(arq); end
diary(arq);
fprintf('MATLAB %s\n', version);
lic = {'MATLAB', 'Simulink', 'Control_Toolbox'};
for k = 1:numel(lic)
    fprintf('Licença %-16s : %d\n', lic{k}, license('test', lic{k}));
end
fun = {'exportgraphics', 'rlocus', 'rlocfind', 'sgrid', 'place', 'acker', 'stepinfo', ...
       'ctrb', 'obsv', 'linmod', 'sim', 'new_system'};
for k = 1:numel(fun)
    fprintf('Função %-16s : %s\n', fun{k}, ternario(exist(fun{k}) > 0)); %#ok<EXIST>
end
fprintf('Java/AWT (scope_print): %s\n', ternario(usejava('awt')));
fprintf('Desktop visível       : %s\n', ternario(usejava('desktop')));
fprintf('Stateflow (opcional)  : %d\n', license('test', 'Stateflow'));
fprintf('Symbolic Math (conferir equações)   : %d\n', license('test', 'Symbolic_Toolbox'));
fprintf('Simulink Control Design (linearizar): %d\n', license('test', 'Simulink_Control_Design'));
diary off;
end

function s = ternario(c)
if c, s = 'OK'; else, s = 'FALTANDO'; end
end
