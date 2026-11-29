# PROMPTS — colar no Codex, um por vez, na ordem

Modelo de cada etapa entre colchetes: troque com `/model` (Astra = gpt-6.2-astra, Sol = gpt-6.2-sol).
Se a cota do Astra acabar, use Sol com effort xhigh.

Só passe para o próximo depois de conferir o resultado do anterior (figuras abertas, valores batendo).

**Prompt 0: verificação (obrigatório)** `[Sol · high]`
> Leia AGENTS.md, PARAMETROS.md, PLANO.md e CHECKLIST.md inteiros. Depois: (1) use o MCP matlab para rodar
> `ferramentas/verificar_ambiente.m` e me mostre `logs/ambiente.txt`; (2) rode `ferramentas/autoteste.m`;
> (3) abra cada PNG em `teste/` e me diga o que aparece em cada um; (4) confira se `logs/autoteste.txt`
> tem os comandos com `>>` e as respostas, e se rlocfind deu K = 2 e polos -1±1i. Não comece o trabalho ainda.
> Se algo falhar, explique e proponha a correção.

**Prompt 1: parâmetros** `[Sol · high]`
> Faça a Etapa 0 do PLANO.md: crie as pastas e gere `logs/q0_parametros.txt` com cw, digitando p1..p4 e J_L
> com `format long g`. Compare com PARAMETROS.md e me mostre a comparação. Faça commit.

**Prompt 2: Q3a** `[Astra · high]`
> Faça a Q3 item a) seguindo PLANO.md Etapa 1. Antes de projetar, me mostre o LGR da planta e diga qual
> compensador você vai usar e por quê. Siga todas as regras da seção 3 do AGENTS.md.

**Prompt 3: Q3b** `[Astra · high]`
> Faça a Q3 item b) (observador + realimentação de estados). Mostre os 2 casos (estado real e estado
> estimado com condições iniciais diferentes).

**Prompt 4: Q1** `[Astra · high]`
> Faça a Q1 inteira (a, b, c, d) seguindo PLANO.md Etapa 2 e MODELAGEM.md. Primeiro confira no MATLAB a FT da malha interna
> de PARAMETROS.md §2 por um caminho independente (feedback dos blocos) e me mostre que bate.

**Prompt 5: Q4** `[Astra · high]` para o modelo e o projeto; `[Sol]` para a lógica on/off e os prints
> Faça a Q4 (opção 2, portão pivotante robô) seguindo PLANO.md Etapa 3 e o modelo da Q4 em MODELAGEM.md.
> Antes de projetar, rode os testes de modelagem da Q4 (J_ref, J_eq, polos, ganho DC, conferência simbólica)
> e me mostre a comparação com os valores ✔.

**Prompt 6: Q2a** `[Astra · high]`
> Faça a Q2 item a) usando EXATAMENTE o modelo e as convenções da Q2 em MODELAGEM.md. Primeiro rode os testes
> de modelagem 4 (P_nó e q12) e me mostre que batem com os valores ✔. Depois monte o Simulink e rode a
> simulação de referência de 24 h (teste 7). Só depois faça os pulsos de carga do relatório.

**Prompt 7: Q2b, Q2c, Q2d** (um prompt por item, no mesmo estilo) `[Astra · high]`
> Ex. Q2c: Faça a Q2 item c) com o modelo da Q2c em MODELAGEM.md. Primeiro encontre o ponto de operação com fsolve e
> confira com os valores ✔ (q*, H_tq*, x2*, p_g*, H_b*, ω*). Depois linearize, projete os dois PI (velocidade e
> pressão) e valide no modelo não linear.

**Prompt 8: relatório** `[Sol · high]`
> Monte o relatório conforme a seção 7 do AGENTS.md. Gere o .docx e o PDF, abra o PDF e confira cada
> página. Liste o que estiver faltando no CHECKLIST.md.

**Trocar de sessão a cada questão (recomendado):**
1. No fim da questão, peça: *"Marque o CHECKLIST.md e faça git commit de tudo."* Confira com `git log --oneline` que o commit saiu.
2. No Codex, digite `/new` (ou saia com `/quit` e rode `codex` de novo na mesma pasta).
3. Na sessão nova, troque o modelo com `/model` se precisar e cole o **prompt de retomada**:
> Leia AGENTS.md, PARAMETROS.md, MODELAGEM.md, PLANO.md e CHECKLIST.md. Rode `git log --oneline` e me diga o que já
> foi feito. Depois, no MATLAB, `cd` para a pasta do projeto e `addpath('ferramentas')`. Então faça o Prompt N: <cole aqui o texto do Prompt N>.
- Para voltar a uma sessão antiga, use `codex resume` e escolha na lista. Só é útil para consultar algo: o trabalho
  continua nas sessões novas.

**Se o Codex se perder:**
> Pare. Releia AGENTS.md e PARAMETROS.md. Diga em que etapa estamos, o que já foi feito (git log) e o que falta.
