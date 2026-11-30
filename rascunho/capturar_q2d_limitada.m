% Fotografa o Command Window com os resultados atuais da comparação Q2d.
cd('C:/Users/rondy/Downloads/trabalho_controle/trabalho_controle');
addpath('ferramentas');
assert(usejava('desktop'),'Abra o MATLAB Desktop.');
qa=load('rascunho/q2a_resultados.mat','out');
qb=load('rascunho/q2b_resultados.mat','out');
qc=load('rascunho/q2c_resultados.mat','out');
a=qa.out; b=qb.out; c=qc.out;
tA=a.y.Time; tB=b.y.Time; tC=c.y.Time;
teste_a=mod(tA,7200)>3601 & mod(tA,7200)<4199;
teste_b=mod(tB,7200)>3601 & mod(tB,7200)<4199;
teste_c=mod(tC,7200)>3601 & mod(tC,7200)<4199;
desktop; commandwindow;
desk=com.mathworks.mde.desk.MLDesktop.getInstance;
janela=desk.getMainFrame(); janela.setExtendedState(6);
commandwindow; clc; format compact; format short g;
cw('p_ch_max = [max(a.p_ch_teste.Data(teste_a)) max(b.p_ch_teste.Data(teste_b)) max(c.y.Data(teste_c))]', ...
   'q_t_pico = 60000*[max(a.qt.Data) max(b.qt.Data) max(c.qt.Data)]', ...
   'vol_ch_L = 1000*[trapz(tA,a.qc.Data) trapz(tB,b.qc.Data) c.volume.Data(end)]');
drawnow; pause(3);
janela.setAlwaysOnTop(true);
janela.toFront(); commandwindow; drawnow; pause(0.8);
painel=desk.getClient('Command Window');
assert(~isempty(painel) && painel.isShowing(),'Painel do Command Window não localizado.');
origem=painel.getLocationOnScreen();
regiao=java.awt.Rectangle(origem.x,origem.y,min(painel.getWidth(),900),min(painel.getHeight(),245));
robot=java.awt.Robot(); imagem=robot.createScreenCapture(regiao);
pixel=java.awt.Color(imagem.getRGB(1,1));
if pixel.getRed()>248 && pixel.getGreen()>248 && pixel.getBlue()<244
    imagem=imagem.getSubimage(0,26,imagem.getWidth(),imagem.getHeight()-26);
end
arquivo=fullfile(pwd,'figs','cw_etapa_q2d.png');
assert(javax.imageio.ImageIO.write(imagem,'png',java.io.File(arquivo)), ...
    'Falha ao gravar captura do Command Window.');
janela.setAlwaysOnTop(false);
out=c;
commandwindow; clc;
cw('nivel_minimo = min(out.x1.Data)', ...
   'bloqueios = nnz(diff(out.habilitada.Data)<0)', ...
   'volume_L = 1000*out.volume.Data(end)');
drawnow; pause(2);
janela.setAlwaysOnTop(true); janela.toFront(); commandwindow; drawnow; pause(0.8);
origem=painel.getLocationOnScreen();
regiao=java.awt.Rectangle(origem.x,origem.y,min(painel.getWidth(),900),min(painel.getHeight(),220));
imagem=robot.createScreenCapture(regiao);
pixel=java.awt.Color(imagem.getRGB(1,1));
if pixel.getRed()>248 && pixel.getGreen()>248 && pixel.getBlue()<244
    imagem=imagem.getSubimage(0,26,imagem.getWidth(),imagem.getHeight()-26);
end
arquivo=fullfile(pwd,'figs','q2_command_window.png');
assert(javax.imageio.ImageIO.write(imagem,'png',java.io.File(arquivo)), ...
    'Falha ao gravar a captura resumida da Q2.');
janela.setAlwaysOnTop(false);
disp('F1: Command Windows Q2d e Q2 atualizados.');
