function salvar_fig(arquivo, fig)
% SALVAR_FIG  Exporta uma figura (LGR, step, gráficos) em PNG 200 dpi e confere se o arquivo existe.
%   salvar_fig('figs/q3a_lgr.png')          % figura atual
%   salvar_fig('figs/q3a_lgr.png', h)       % figura h
if nargin < 2, fig = gcf; end
pasta = fileparts(arquivo);
if ~isempty(pasta) && ~exist(pasta, 'dir'), mkdir(pasta); end
drawnow;
exportgraphics(fig, arquivo, 'Resolution', 200);
d = dir(arquivo);
assert(~isempty(d) && d.bytes > 5000, 'Figura %s NAO foi salva corretamente', arquivo);
fprintf('OK figura: %s (%d bytes)\n', arquivo, d.bytes);
end
