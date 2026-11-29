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
painel = desk.getClient('Command Window');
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
pd = 35*(-0.707+1i*sqrt(1-0.707^2));
q = -pd/evalfr(Gint,pd);
Kp_alvo = imag(q)/imag(pd);
z = (real(q)-Kp_alvo*real(pd))/Kp_alvo;
Ppi = ((s+z)/s)*Gint;
clc;
cw('[Kp,polos_PI] = rlocfind(Ppi,pd)', ...
    'Ki = Kp*z','erro_analitico = abs(1-dcgain(feedback(Kp*Ppi,1)))');
assert(abs(Kp-0.021289)<1e-6 && erro_analitico<1e-10,'Resultados da Q1 divergentes.');
capturar(janela,painel,robot,'q1',278);

dados = load(fullfile('rascunho','q2a_resultados.mat'),'out');
out = dados.out;
clc;
cw('x1_faixa = [min(out.y.Data) max(out.y.Data)]', ...
    'x2_faixa = [min(out.x2.Data) max(out.x2.Data)]', ...
    'pressao_ch_max = max(out.p_ch_teste.Data)');
assert(abs(x2_faixa(1)-2.5513)<1e-4 && abs(pressao_ch_max-0.40037)<1e-4, ...
    'Resultados da Q2 divergentes.');
capturar(janela,painel,robot,'q2',189);

q3_dados;
Cforma = (s+p4/8)/(s+p1);
P = minreal(Cforma*G);
zeta = 0.5;
wn = a/(2*zeta);
pd = wn*(-zeta+1i*sqrt(1-zeta^2));
clc;
cw('[K,polos] = rlocfind(P,pd)','zeta_obtido = -real(pd)/abs(pd)', ...
    'ess_percentual = 100/(1+dcgain(K*Cforma*G))');
assert(abs(K-0.084306)<1e-6 && abs(ess_percentual-3.4316)<1e-4, ...
    'Resultados da Q3 divergentes.');
capturar(janela,painel,robot,'q3',243);

q4_dados;
load_system(fullfile(pwd,'simulink','q4b_vel.slx'));
out = sim('q4b_vel');
close_system('q4b_vel',0);
commandwindow;
info_b = stepinfo(out.y.Data,out.y.Time,wref,'SettlingTimeThreshold',0.02);
clc;
cw('rpm_coroa_final = out.y.Data(end)*60/(2*pi*N)', ...
    'info_b.SettlingTime','Va_max = max(abs(out.u.Data))');
assert(abs(rpm_coroa_final-25)<1e-5 && abs(info_b.SettlingTime-0.85719)<1e-4, ...
    'Resultados da Q4 divergentes.');
capturar(janela,painel,robot,'q4',189);

function capturar(janela,painel,robot,questao,altura)
% Traz o painel à frente e enquadra a região onde os comandos apareceram.
janela.setAlwaysOnTop(true);
restaurar = onCleanup(@() janela.setAlwaysOnTop(false));
janela.toFront();
commandwindow;
drawnow;
pause(0.8);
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
