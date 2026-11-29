function print_modelo(modelo, arquivo)
% PRINT_MODELO  Salva o DIAGRAMA DE BLOCOS de um modelo Simulink em PNG (funciona sem interface).
%   print_modelo('q1_pmsm', 'figs/q1_simulink.png')
%   Para subsistema: print_modelo('q2a_boia/Caixa1', 'figs/q2a_caixa1.png')
raiz = strtok(modelo, '/');
load_system(raiz);
pasta = fileparts(arquivo);
if ~isempty(pasta) && ~exist(pasta, 'dir'), mkdir(pasta); end
print(['-s' modelo], '-dpng', '-r200', arquivo);
d = dir(arquivo);
assert(~isempty(d) && d.bytes > 5000, 'Diagrama %s NAO foi salvo', arquivo);
fprintf('OK diagrama: %s (%d bytes)\n', arquivo, d.bytes);
end
