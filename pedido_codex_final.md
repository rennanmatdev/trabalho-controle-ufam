# Pedido final ao Codex (entrega hoje)

Pré-requisito: o `atualizacao_relatorio.zip` já foi descompactado na raiz do repositório. Ele coloca na raiz
`conferencia_final_matlab.m`, `graficos_matlab.m` e este arquivo. Antes de começar, faça o commit do relatório:
`git add relatorio/relatorio-latex.tex relatorio/relatorio-latex.pdf figs; git commit -m "Relatorio final"; git push`.

## Regras desta rodada (valem acima do AGENTS.md)
- NÃO edite `relatorio/relatorio-latex.tex` (o texto final já foi revisado; qualquer mudança desfaz as correções).
  O PDF só pode ser regerado pela recompilação da tarefa 2.
- NÃO regenere arquivos em `logs/` e NÃO refaça projetos, LGR ou modelos Simulink.
- Só pode alterar as 6 PNGs listadas na tarefa 2. Nada mais.
- Ao terminar, mostre a saída COMPLETA do Command Window de cada tarefa, sem resumir.

## Tarefa 1: conferência (obrigatória, ~2 min)
Rode `conferencia_final_matlab.m` na raiz do repositório, com o MATLAB R2024a.
Copie a saída inteira na resposta. Ponto principal: o bloco 4 (`sim('q3b_obs')` + `stepinfo`).
Diga se `a` é igual a `b` ou igual a `c`. Não altere nada com base no resultado, só informe.

## Tarefa 2: gráficos no MATLAB (opcional, ~10 min)
Rode `graficos_matlab.m`. Ele regrava estas 6 figuras em `figs/`:
q1_mapa_polos, q2_perdas_carga, q2c_curva_bomba, q2b_ar_mola, q3a_fase_wn, q3a_condicao_angulo.
- Se der erro, copie a mensagem de erro inteira e pare (as figuras atuais continuam valendo).
- Abra cada PNG com a ferramenta de ver imagens e confira: texto legível, legenda sem cobrir curvas,
  eixos com rótulo. Se alguma ficar pior, desfaça só ela: `git checkout figs/NOME.png`.
- Recompile: dentro de `relatorio/`, `pdflatex relatorio-latex.tex` duas vezes.
- Commit: `git add figs relatorio/relatorio-latex.pdf; git commit -m "Graficos regenerados no MATLAB"`.

## Tarefa 3: validação dos logs (opcional, só se sobrar tempo)
Rode `addpath('rascunho'); reexecutar_logs('validar','logs')` e informe o resumo final
(quantos comandos conferem e quais divergem). Não use o modo 'gerar'.

## Por último
Deixe o repositório do GitHub como privado (Settings > General > Danger Zone > Change visibility).
