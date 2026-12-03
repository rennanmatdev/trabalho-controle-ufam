function reexecutar_logs(modo,pasta,argumentos)
% Reproduz as fontes com cw ou testa exclusivamente os comandos impressos.
if nargin<3, argumentos = {'q0','q1','q2','q3','q4'}; end
for i=1:numel(argumentos)
    bdclose('all');
    evalin('base','clear all');
    evalin('base','set(groot,''DefaultFigureVisible'',''off'');');
    fonte=fullfile('rascunho','transcricoes',[argumentos{i} '.m']);
    linhas=splitlines(string(fileread(fonte)));
    secoes=find(startsWith(linhas,"%% "));
    fim=[secoes(2:end)-1;numel(linhas)];
    fprintf('Iniciando %s (%s).\n',argumentos{i},modo);
    for j=1:numel(secoes)
        nome=char(extractAfter(linhas(secoes(j)),3));
        arquivo=fullfile(pasta,[nome '.txt']);
        fprintf('  %s\n',nome);
        switch modo
            case 'gerar'
                comandos=linhas(secoes(j)+1:fim(j));
                comandos=comandos(strlength(strtrim(comandos))>0);
                if isfile(arquivo), delete(arquivo); end
                diary(arquivo);
                try
                    cw(comandos{:});
                catch erro
                    diary off;
                    rethrow(erro);
                end
                diary off;
            case 'validar'
                documento=fileread(arquivo);
                comandos=regexp(documento,'(?m)^>> ([^\r\n]*)','tokens');
                assert(~isempty(comandos),'Log vazio: %s',nome);
                % Q2d usa resultados e mascaras preparados fora do diary.
                if strcmp(nome,'q2d')
                    evalin('base','a = saida_aberta; b = saida_fechada; c = saida_pressurizada;');
                    evalin('base','tA = a.y.Time; tB = b.y.Time; tC = c.y.Time;');
                    evalin('base','teste_a = mod(tA,7200)>3601 & mod(tA,7200)<4199;');
                    evalin('base','teste_b = mod(tB,7200)>3601 & mod(tB,7200)<4199;');
                    evalin('base','teste_c = mod(tC,7200)>3601 & mod(tC,7200)<4199;');
                    evalin('base','estavel_c = mod(tC,7200)>3900 & mod(tC,7200)<4199;');
                end
                for k=1:numel(comandos)
                    try
                        evalin('base',comandos{k}{1});
                    catch erro
                        fprintf(2,'%s, comando %d: %s\n',nome,k,comandos{k}{1});
                        rethrow(erro);
                    end
                end
        end
    end
    fprintf('PASSOU %s (%s)\n',argumentos{i},modo);
end
bdclose('all');
end
