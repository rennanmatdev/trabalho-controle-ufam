function capturar_etapas_relatorio(questoes)
assert(usejava('desktop'),'Abra o MATLAB Desktop.');
desktop;
commandwindow;
desk = com.mathworks.mde.desk.MLDesktop.getInstance;
janela = desk.getMainFrame();
janela.setExtendedState(6);
robot = java.awt.Robot();
grupos = { ...
    'q1', {{'q1a', 'Kc', 'polos_e'}, {'q1b', 'Kp', 'Ki', 'erro_analitico'}, {'q1c', 'sobressinal = [med_sem.Overshoot med_com.Overshoot]', 'acomodacao = [med_sem.SettlingTime med_com.SettlingTime]'}, {'q1d', 'pico_iq', 'pico_vq', 'erro_ao_fim'}}; ...
    'q2', {{'q2a', 'x1_faixa', 'x2_faixa', 'pressao_ch_max'}, {'q2a_boia', 'desliga_zoom_s', 't_religa_s', 't_liga_seguinte'}, {'q2b', 'x2_faixa', 'pg_max', 'pressao_ch_max'}, {'q2b_boia', 'desliga_zoom_s', 'estimativa_religa_dias', 't_religa_fechada_s'}, {'q2c', 'menor_nivel_m', 'quantidade_bloqueios', 'volume_chuveiro_L'}, {'q2d', 'p_ch_max', 'q_ch_pico', 'vol_ch_L'}}; ...
    'q3', {{'q3a', 'K', 'polos_sem_cancelar', 'ess_percentual'}, {'q3b', 'polos_observador', 'norma_inicio_e_fim', 'diferenca_max_saidas'}}; ...
    'q4', {{'q4a', 'Mp', 'Jeq', 'pp'}, {'q4b', 'Kp', 'rpm_coroa_final', 'info_b.SettlingTime'}, {'q4c', 'extremos_nominais_graus', 'instantes_comutacao_nominal'}, {'q4d', 'delta_m', 'sensores_graus', 'erros_terminais_graus'}}};
if nargin==0, questoes=1:size(grupos,1); end
for g=questoes
    bdclose('all');
    evalin('base','clearvars');
    nome = grupos{g,1};
    capturas = grupos{g,2};
    fonte = fileread(fullfile('rascunho','transcricoes',[nome '.m']));
    secoes = regexp(fonte,'(?m)^%% ([a-z0-9_]+)\s*$', 'tokens');
    for i=1:numel(secoes)
        item = secoes{i}{1};
        if any(strcmp(item,{'q2_blocos','q2_volume'})), break; end
        transcricao = fileread(fullfile('logs',[item '.txt']));
        comandos = regexp(transcricao,'(?m)^>> ([^\r\n]*)','tokens');
        for j=1:numel(comandos)
            try
                evalc('evalin(''base'', comandos{j}{1});');
            catch erro
                fprintf(2,'Falha em %s: %s\n',item,comandos{j}{1});
                rethrow(erro);
            end
        end
        indice = find(cellfun(@(c) strcmp(c{1},item),capturas),1);
        if isempty(indice), continue; end
        fprintf('Capturando %s\n',item);
        commandwindow;
        clc;
        evalin('base','format compact');
        pause(1.5);
        comandos = capturas{indice};
        cw(comandos{2:end});
        drawnow;
        pause(3);
        capturar_painel(janela,desk,robot,item);
    end
end
bdclose('all');
end

function capturar_painel(janela,desk,robot,item)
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
    min(painel.getWidth(),700),min(painel.getHeight(),340));
imagem = robot.createScreenCapture(regiao);
% Retira a faixa do guia introdutório quando ela está visível.
pixel = java.awt.Color(imagem.getRGB(1,1));
if pixel.getRed()>248 && pixel.getGreen()>248 && pixel.getBlue()<244
    imagem = imagem.getSubimage(0,26,imagem.getWidth(),imagem.getHeight()-26);
end
arquivo = fullfile(pwd,'figs',['cw_etapa_' item '.png']);
assert(javax.imageio.ImageIO.write(imagem,'png',java.io.File(arquivo)), ...
    'Falha ao gravar captura do Command Window.');
end
