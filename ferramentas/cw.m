function cw(varargin)
% CW  Executa comandos no workspace base e imprime como no Command Window:
%       >> comando
%       resposta
%   Use com diary para gerar o "copy/paste" exigido pelo professor:
%       diary('logs/q3.txt'); cw('p1 = 1681/11222', 'G = tf(50*[1 p1],[1 2 3])'); diary off
%   Regras: só comandos MATLAB padrão (nada de funções nossas) dentro do cw.
%   Aspas simples dentro do comando devem ser dobradas (padrão do MATLAB).
for k = 1:numel(varargin)
    cmd = char(varargin{k});
    fprintf('>> %s\n', cmd);
    assignin('base', 'cw_cmd__', cmd);
    try
        out = evalin('base', 'evalc(cw_cmd__)');
    catch erro
        evalin('base', 'clear cw_cmd__');
        fprintf(2, '%s\n', erro.message);
        rethrow(erro);   % erro deve parar tudo: não pode ir erro para o relatório
    end
    % Preserva o texto visivel e remove hyperlinks proprios do Command Window.
    out = regexprep(out, '<a href="matlab:[^\r\n]*?">([^<\r\n]*)</a>', '$1');
    fprintf('%s', out);
end
evalin('base', 'clear cw_cmd__');
end
