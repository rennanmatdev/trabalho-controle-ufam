% Roda no MATLAB Desktop a partir da raiz e captura trechos reais do painel.
% Cada trecho repete comandos das transcrições ou lê resultados já validados.
assert(usejava('desktop'),'Abra o MATLAB Desktop para capturar o Command Window.');
desktop;
commandwindow;
desk = com.mathworks.mde.desk.MLDesktop.getInstance;
janela = desk.getMainFrame();
janela.setExtendedState(6);
janela.toFront();
pause(1);
robot = java.awt.Robot();
format short g
format compact

q1_dados;
[~,d] = tfdata(P0,'v');
A2 = d(2)/d(1);
B0 = d(3)/d(1);
C0 = d(4)/d(1);
Bc = Kin*J/d(1);
Cc = Kin*Bm/d(1);
zeta_e = 0.9;
r_e = @(sig) A2-2*sig;
ganho_e = @(sig) ((sig/zeta_e)^2 + 2*sig*r_e(sig) - B0)/Bc;
sig_e = fzero(@(sig) (sig/zeta_e)^2*r_e(sig)-C0-Cc*ganho_e(sig),[0.35*A2 0.5*A2]);
Kc = rlocfind(Pkc,sig_e*(-1+1i*sqrt(1-zeta_e^2)/zeta_e));
Gint = KT*Kin/(D0+Kc*Kin*(Bm+s*J));
pd = 15*(-0.707+1i*sqrt(1-0.707^2));
q = -pd/evalfr(Gint,pd);
Kp_alvo = imag(q)/imag(pd);
z = (real(q)-Kp_alvo*real(pd))/Kp_alvo;
Ppi = ((s+z)/s)*Gint;
clc;
cw('[Kp,polos_PI] = rlocfind(Ppi,pd)', ...
    'Ki = Kp*z','erro_analitico = abs(1-dcgain(feedback(Kp*Ppi,1)))');
assert(abs(Kp-0.15179)<1e-5 && erro_analitico<1e-10,'Resultados da Q1 divergentes.');
capturar(janela,desk,robot,'q1',278);

dados = load(fullfile('rascunho','q2c_resultados.mat'),'out');
out = dados.out;
clc;
cw('nivel_minimo = min(out.x1.Data)', ...
    'bloqueios = nnz(diff(out.habilitada.Data)<0)', ...
    'volume_L = 1000*out.volume.Data(end)');
assert(abs(nivel_minimo-0.15546)<1e-5 && bloqueios==11 && abs(volume_L-5771.5)<0.1, ...
    'Resultados da Q2 divergentes.');
capturar(janela,desk,robot,'q2',200);

q3_dados;
zeta = 0.5;
pd = 10*(-zeta+1i*sqrt(1-zeta^2));
fase_falta = mod(rad2deg(angle(-1/evalfr(G,pd))),360);
z = 10.75;
h = -real(pd)+imag(pd)/tand(rad2deg(angle(pd+z))-fase_falta/2);
Cforma = ((s+z)/(s+h))^2;
P = Cforma*G;
clc;
cw('[K,polos] = rlocfind(P,pd)','zeta_obtido = -real(pd)/abs(pd)', ...
    'ess_percentual = 100/(1+dcgain(K*Cforma*G))');
assert(abs(K-429.0767)<1e-3 && abs(ess_percentual-0.86767)<1e-4, ...
    'Resultados da Q3 divergentes.');
capturar(janela,desk,robot,'q3',300);

q4_dados;
load_system(fullfile(pwd,'simulink','q4b_vel.slx'));
out = sim('q4b_vel');
close_system('q4b_vel',0);
commandwindow;
info_b = stepinfo(out.y.Data,out.y.Time,wref,'SettlingTimeThreshold',0.02);
clc;
cw('rpm_coroa_final = out.y.Data(end)*60/(2*pi*N)', ...
    'info_b.SettlingTime','Va_max = max(abs(out.u.Data))');
assert(abs(rpm_coroa_final-25)<1e-5 && abs(info_b.SettlingTime-0.85720)<1e-4, ...
    'Resultados da Q4 divergentes.');
capturar(janela,desk,robot,'q4',189);

function capturar(janela,desk,robot,questao,altura)
% Traz o painel à frente e enquadra a região onde os comandos apareceram.
janela.setAlwaysOnTop(true);
restaurar = onCleanup(@() janela.setAlwaysOnTop(false));
janela.toFront();
commandwindow;
drawnow;
pause(0.8);
painel = [];
for tentativa = 1:30
    painel = desk.getClient('Command Window');
    if ~isempty(painel) && painel.isShowing(), break; end
    drawnow;
    pause(0.3);
end
assert(~isempty(painel) && painel.isShowing(),'Painel do Command Window nao localizado.');
origem = painel.getLocationOnScreen();
regiao = java.awt.Rectangle(origem.x,origem.y, ...
    min(painel.getWidth(),560),min(painel.getHeight(),altura+26));
imagem = robot.createScreenCapture(regiao);
% Retira a faixa do guia introdutório quando ela está visível.
pixel = java.awt.Color(imagem.getRGB(1,1));
if pixel.getRed()>248 && pixel.getGreen()>248 && pixel.getBlue()<244
    imagem = imagem.getSubimage(0,26,imagem.getWidth(),imagem.getHeight()-26);
end
arquivo = fullfile(pwd,'figs',[questao '_command_window.png']);
assert(javax.imageio.ImageIO.write(imagem,'png',java.io.File(arquivo)), ...
    'Falha ao gravar captura do Command Window.');
end
