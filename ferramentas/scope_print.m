function scope_print(modelo, blocoScope, arquivo, pos)
% SCOPE_PRINT  Tira print da janela REAL de um Scope do Simulink.
%   Requisitos: MATLAB com desktop visível (não funciona em -batch), modelo JÁ simulado (sim).
%   Windows com escala de tela em 100% (Configurações > Tela > Escala) para as coordenadas baterem.
%   scope_print('q1_pmsm', 'Scope_ry', 'figs/q1_scope_ry.png')
%   pos = [esquerda baixo largura altura] em pixels (padrão [100 120 900 560]).
%   DEPOIS: abrir o PNG e CONFERIR visualmente. Se falhar, use scope_reserva.m.
if nargin < 4, pos = [100 120 900 560]; end
if ~usejava('awt')
    error('Sem Java/AWT neste MATLAB: use scope_reserva.m');
end
blk = [modelo '/' blocoScope];
cfg = get_param(blk, 'ScopeConfiguration');
cfg.Position = pos;
cfg.Visible = true;           % abre/traz a janela do scope para frente
drawnow; pause(3);            % espera desenhar

scr = get(0, 'ScreenSize');   % [1 1 L A], origem embaixo-esquerda
m = 40;                       % margem para pegar a barra de título
x = max(pos(1) - m, 0);
yTopo = max(scr(4) - (pos(2) + pos(4)) - m, 0);   % Java usa origem em cima-esquerda
w = min(pos(3) + 2*m, scr(3) - x);
h = min(pos(4) + 2*m, scr(4) - yTopo);

robot = java.awt.Robot;
img = robot.createScreenCapture(java.awt.Rectangle(x, yTopo, w, h));
W = img.getWidth; H = img.getHeight;
px = typecast(img.getRGB(0, 0, W, H, [], 0, W), 'uint8');   % pixels em B,G,R,A
px = reshape(px, 4, W, H);
rgb = permute(px([3 2 1], :, :), [3 2 1]);                    % -> H x W x RGB

pasta = fileparts(arquivo);
if ~isempty(pasta) && ~exist(pasta, 'dir'), mkdir(pasta); end
imwrite(rgb, arquivo);
fprintf('OK scope: %s (%dx%d) -> CONFIRA A IMAGEM\n', arquivo, W, H);
end
