# AGENTS.md — Trabalho de Controle (Projeto Domínio do Tempo, UFAM 2026/2)

Você é o executor do trabalho descrito em `enunciado.pdf`. Você tem **acesso total ao PC** e controla o
**MATLAB/Simulink pelo servidor MCP `matlab`**. **Entrega: 30/11/2026, um único PDF por equipe.**

## 1. Fontes de verdade (nesta ordem)
1. `enunciado.pdf`: o enunciado do professor. Nunca contradiga. (Páginas em imagem: `pdf_pages/p-N.png`.)
2. `PARAMETROS.md`: valores das matrículas **já calculados e conferidos**. NÃO recalcule p1..p4, J_L, R1, h1 etc.
   Se o MATLAB mostrar algo diferente dos "valores de referência", **PARE e avise o usuário**.
3. **`MODELAGEM.md`: modelos de referência das plantas (Q1 a Q4), já deduzidos e conferidos.** Use exatamente estas
   equações e convenções. Antes de projetar qualquer controlador, reproduza os valores ✔ no MATLAB (seção "Testes de
   modelagem") e grave a comparação no log. **Não altere um modelo para "fazer bater"**: se não bater, PARE e avise.
4. `PLANO.md`: etapas. `CHECKLIST.md`: o que tem que estar no PDF final. `PROMPTS.md`: como o usuário vai te guiar.

## 2. Ferramentas — o que usar para cada coisa
| Tarefa | Use | NÃO use |
|---|---|---|
| Rodar comandos MATLAB | MCP `evaluate_matlab_code` (sempre com `project_path` = pasta do projeto) | — |
| Rodar arquivo .m de rascunho | MCP `run_matlab_file` | — |
| Conferir código .m antes de rodar | MCP `check_matlab_code` | — |
| Conferir toolboxes | MCP `detect_matlab_toolboxes` + `ferramentas/verificar_ambiente.m` | — |
| MATLAB sem MCP (plano B1: contas, LGR, figuras) | terminal: `matlab -batch "..."` | — |
| MATLAB sem MCP (plano B2: print real do scope) | `matlab -wait -logfile logs\execucao.log -r "try, ...; catch e, disp(getReport(e)); end; exit"` (ver SETUP_CODEX.md) | `-r` sem `exit` (trava) |
| Transcrição "comando + resposta" | `diary('logs/qX_item.txt'); cw('cmd1','cmd2',...); diary off` | `echo`, ou copiar saída à mão |
| Salvar LGR, step e gráficos | `ferramentas/salvar_fig.m` (exportgraphics, 200 dpi) | `saveas` em .fig |
| Salvar o diagrama Simulink | `ferramentas/print_modelo.m` | print da tela |
| Print do Scope real | `ferramentas/scope_print.m` (MATLAB com desktop visível) | — |
| Reserva do scope | `ferramentas/scope_reserva.m` (dados logados com To Workspace) | — |
| Print da tela inteira | `ferramentas/capturar_tela.ps1` | — |
| Ver se um PNG está certo | abra a imagem (ferramenta de ver imagens do Codex) e olhe | assumir que deu certo |
| Relatório | Markdown com LaTeX → `pandoc` → .docx (equações nativas do Word) → PDF | gerar PDF direto sem .docx |
| Salvar progresso | `git add -A; git commit -m "..."` ao fim de cada item | — |

**Skills MathWorks (se instaladas, ver SETUP_CODEX.md Passo 4b):**
- `matlab-use-symbolic-math`: use em TODA dedução de FT e de modelo de estado para conferir a álgebra com `syms`
  (resolver o diagrama de blocos simbolicamente e comparar com a fórmula à mão, como foi feito para a Q1 em PARAMETROS.md §2).
  Se a skill não existir mas o Symbolic Math Toolbox existir, faça o mesmo sem a skill.
- `building-simulink-models`, `arranging-simulink-layouts`, `matlab-configure-scope-object`: para montar os modelos e os scopes.
  Se existirem as ferramentas MCP de Simulink (`model_edit`, `model_read`, `model_check`), pode usá-las no lugar de `add_block`.
- `simulink-linearize`: só na Q2c, se houver Simulink Control Design; senão, `linmod`.
- **PROIBIDO** `simulink-control-motors` / Motor Control Blockset: a Q1 tem que seguir o diagrama de blocos do enunciado.
- As skills ajudam na execução, mas **não mudam as regras deste arquivo** (logs com `cw`, rlocfind com ponto, prints conferidos).

Sempre, no início de cada sessão MATLAB: `cd` para a pasta do projeto e `addpath('ferramentas')`.

## 3. Regras de forma do professor (perdem pontos se ignoradas)
- **"Não serão aceitos scripts."** O relatório mostra **comandos + respostas do Command Window** (copy/paste).
  Por isso, **toda conta que vai para o relatório passa pelo `cw` dentro de um `diary`**, e o `.txt` do log é o que
  vai, em fonte monoespaçada, no relatório.
  - Dentro do `cw`, use **só comandos MATLAB padrão** (tf, feedback, rlocus, rlocfind, place, stepinfo, ...).
    Funções nossas (`salvar_fig`, `scope_print`...) ficam FORA do diary.
  - Sem `;` no fim do comando quando o resultado deve aparecer. Use `format short g` ou `format long g` conforme o caso.
  - Um log por item: `logs/q1a.txt`, `logs/q1b.txt`, ..., `logs/q4d.txt`. Antes de regravar, apague o log antigo.
  - **Nunca** deixe um erro ir para o log. Se o `cw` der erro, corrija e regrave o log inteiro.
  - Arquivos `.m` em `rascunho/` são permitidos para explorar, mas **não** vão para o relatório.
- **LGR / rlocfind:**
  - Escreva a equação de cada LGR na forma `1 + K·P(s) = 0` no relatório, em LaTeX.
  - **Nunca chame `rlocfind(sys)` sem o ponto**: ele espera um clique e trava a sessão.
    Use `[K,polos] = rlocfind(L, pd)`, com `pd` exatamente sobre o LGR na ζ pedida. Calcule o `pd` no rascunho
    (ex.: varrer `[r,k] = rlocus(L)` e achar ζ = alvo). Confira se `polos` contém `pd`. Se não contiver, o ponto não está no LGR.
  - Figura: `rlocus(L); hold on; sgrid(zeta,[]); plot(real(pd),±imag(pd),'rx','MarkerSize',14,'LineWidth',2)`,
    com o texto `K = ...` na figura (`text`). Quando houver mais de um ganho, use **`hold on`** e plote o LGR seguinte
    sobre o anterior (cores diferentes + legenda).
- **Simulink (um modelo por item):**
  - Crie pela API (`new_system`, `add_block`, `add_line`), depois `Simulink.BlockDiagram.arrangeSystem` e ajuste
    para ficar legível. Nomes de blocos em português e com sentido.
  - **Scope `Scope_ry`** com r(t) e y(t) juntos (Mux de 2 entradas) e **Scope `Scope_u`** só com u(t).
  - Ligue também **To Workspace** (formato Timeseries ou Array) para r, y e u, para os gráficos de reserva e o `stepinfo`.
  - Para cada modelo, salve: `figs/<item>_simulink.png` (print_modelo), `figs/<item>_scope_real_ry.png` e `_u.png`
    (scope_print), e `figs/<item>_scope_ry.png` e `_u.png` (scope_reserva). **Abra e confira todas.**
- Toda figura com título, eixos nomeados e unidades.
- Cada questão termina com **avaliação de desempenho**: tabela especificação × obtido
  (ζ, Mp %, ts 2%, tr, e_ss, u máximo) a partir do `stepinfo` (que também vai para o log via `cw`).

## 4. Regras de conteúdo (equações são o ponto mais crítico)
- Dedução de cada modelo **passo a passo** em `relatorio/qX.md` (LaTeX: `$...$` e `$$...$$`).
- **Toda FT deduzida à mão deve ser conferida no MATLAB** por um caminho independente (ex.: montar com `feedback`
  pelo diagrama de blocos e comparar com a fórmula usando `minreal(H1-H2)`, ou comparar `pole`/`zero`/`dcgain`).
  Registre essa conferência no log.
- Trabalhe em **SI** (conversões em `PARAMETROS.md` §3). O índice politrópico 1.2 **não** é o n = 4 de integrantes.
- Não invente dados. Ambiguidades: use as suposições de `PARAMETROS.md` §6. Suposição NOVA: pergunte ao usuário
  antes, depois acrescente-a em §6.
- Comentários em português e simples: os alunos precisam conseguir explicar.

## 5. Disciplina de trabalho
- Uma etapa por vez, na ordem do `PLANO.md`. No fim de cada item:
  1. confira as figuras (abra cada uma);
  2. marque no `CHECKLIST.md`;
  3. faça `git commit`;
  4. mostre ao usuário um resumo: valores obtidos × especificação, arquivos gerados e qualquer dúvida.
- Se algo falhar 2 vezes do mesmo jeito, pare e explique ao usuário (não fique em loop).
- **Acesso total ≠ liberdade total:** trabalhe só dentro da pasta do projeto. Não apague nada fora dela, não mude
  configurações do sistema e não instale nada além do que está no `SETUP_CODEX.md` sem perguntar.
- Simulink: `save_system` após cada mudança. Feche modelos com `close_system(mdl,0)` só depois de salvar.

## 6. Estrutura de pastas
```
enunciado.pdf  PARAMETROS.md  MODELAGEM.md  PLANO.md  CHECKLIST.md  PROMPTS.md  SETUP_CODEX.md  AGENTS.md
ferramentas/   # cw.m salvar_fig.m print_modelo.m scope_print.m scope_reserva.m verificar_ambiente.m autoteste.m capturar_tela.ps1
rascunho/      # .m de exploração (não vão para o relatório)
logs/          # transcrições do diary: q1a.txt ... q4d.txt
simulink/      # q1_pmsm.slx, q2a_boia.slx, q2b_fechada.slx, q2c_bomba.slx, q3a.slx, q3b_obs.slx, q4b_vel.slx, q4c_fimcurso.slx
figs/          # todos os PNG
relatorio/     # q1.md ... q4.md, relatorio.md (junta tudo), relatorio.docx, relatorio.pdf
teste/         # saída do autoteste
```

## 7. Montagem do relatório (Etapa final)
- `relatorio/relatorio.md`: capa (disciplina, título, nomes e matrículas na ordem de `PARAMETROS.md` §0), suposições,
  depois Q1..Q4 com: dedução → logs (blocos de código) → LGRs → diagrama Simulink → scopes → avaliação.
- Gerar (no Windows o separador é `;`): `pandoc relatorio/relatorio.md -o relatorio/relatorio.docx --resource-path=".;figs"`
  (as equações `$...$` viram equações nativas do Word).
- PDF pelo Word (PowerShell):
  `$w=New-Object -ComObject Word.Application; $d=$w.Documents.Open("<caminho absoluto>\relatorio.docx"); $d.SaveAs([ref]"<caminho absoluto>\relatorio.pdf",[ref]17); $d.Close(); $w.Quit()`
  ou LibreOffice: `soffice --headless --convert-to pdf --outdir relatorio relatorio/relatorio.docx`.
- Abra o PDF, confira páginas, figuras e equações, e avise o usuário para revisar antes de entregar.
