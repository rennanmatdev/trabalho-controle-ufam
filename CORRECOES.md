# CORREÇÕES v2 — rodada final antes da entrega (30/11/2026)

Arquivo de instruções para o Codex. Coloque na raiz do repositório `trabalho-controle-ufam`, **junto com as versões
novas de `PARAMETROS.md` e `MODELAGEM.md`** (v2), que substituem as antigas.
Origem: auditoria completa do repositório (commit `c2525ff`): scripts, logs, modelos Simulink e PDF.

## Resumo
- **C-MAT (crítico):** a leitura das fórmulas de pᵢ e J_L mudou. **Q1 e Q3 precisam ser refeitas**, e a Q4 precisa
  ser regerada (muda pouco). **A Q2 NÃO muda.**
- **C-TXT:** o relatório precisa de mais texto: justificativas, interpretação de cada figura, conclusão por questão, introdução e conclusão geral.
- **C-CMD (importante):** os logs usam variáveis definidas em scripts escondidos (`P0`, `Pn`, `R1h`, `Gm`...). Todas as definições têm que aparecer como comandos.
- **C-BLK:** as equações da Q2 estão dentro de blocos MATLAB Function (código). Passar para blocos padrão do Simulink.
- **C-PREM e C-CW:** premissas que faltam e capturas do Command Window com valores antigos.
- Os demais itens são ajustes. Os modelos Simulink da Q1, Q2 e Q4 foram auditados e estão corretos; a física não muda.

## Regras desta rodada
- Continuam valendo TODAS as regras do `AGENTS.md`: logs só com `cw` + `diary`, figuras abertas e conferidas, um
  commit por item. `PARAMETROS.md` e `MODELAGEM.md` v2 são a nova fonte de verdade: **não altere esses arquivos.**
- Ao mudar uma simulação, atualize juntos: o log, as figuras, as tabelas e o texto que citam aqueles números. Ao final
  de cada item, faça um `grep` em `relatorio/*.md` pelos números antigos para garantir que nenhum sobrou.
- Modelo: `gpt-6.2-astra` (effort high) para C-MAT (Q1 e Q3), C-BLK, C2 e **C-TXT** (a redação técnica pede o modelo mais forte). `gpt-6.2-sol` (high) para o resto. Se a cota do Astra acabar, use Sol com effort xhigh.
- Ordem: **C-MAT → C-BLK → C2 → C3 → C-CMD → C4 → C5 → C6 → C-PREM → C-TXT → C-CW → (C-OPT) → C7 → C8**.
  A C-BLK vem antes da C2 e da C3 porque a validação dela compara com o modelo atual da Q2. No fim de cada item: commit `Correcao <ID>: ...` e resumo ao usuário.

---

## C0 — MANUAL (Rennan, no navegador): deixar o repositório privado
No GitHub: Settings → General → Danger Zone → *Change repository visibility* → **Private**. Depois, convidar a equipe em
Settings → Collaborators. O repo público expõe matrículas e o trabalho resolvido antes da entrega.

---

## C-MAT — Nova leitura de pᵢ e J_L (CRÍTICO)
**O que mudou:** o denominador "Σ Dᵢ·(dezena da matrícula do aluno j)" passa a ser lido como **Σ Dⱼ**, e não como Dᵢ·Σ Dⱼ.
A justificativa completa está em `PARAMETROS.md` §6, item 2, e **deve ir para as Premissas do relatório**, citando a
leitura literal como alternativa.

| | antes (literal) | **agora (v2)** |
|---|---|---|
| p1, p2, p3, p4 | 0.1498, 0.3079, 0.4935, 0.1031 | **1681/181, 1319/119, 983/83, 359/59** = 9.28729, 11.08403, 11.84337, 6.08475 |
| J_L (kg·m²) | 1.8724e-3 | **1681/14480 = 0.1160911602** |
| J (Q1) | 0.0098724 | **0.1240911602** |
| G(s) Q3, polos | −2.015, −0.0743, −0.0129 | **−0.953203 ± j2.894598, −0.760593** (zero −9.287293, G(0) = 65.7382) |
| Mp (Q4) | 40.1008 kg | **45.0532137 kg** |

### C-MAT.1 — Dados calculados das matrículas, não digitados
Em `rascunho/q1_dados.m`, `q3_dados.m` e `q4_dados.m`, **calcule** os valores a partir das matrículas, em vez de
usar números fixos. Assim, uma eventual troca de leitura vira uma linha:
```matlab
mat = [22250362 22251336 22252624 22250359];   % ordem: Diogo, João, Sofia, Rennan
D = mod(mat,100); C = mod(mat,1000);
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)), 1:4);   % leitura v2
JL = sum(C)/(80*sum(D));
Mp = 40 + p(1)*p(2)/(p(1)+p(2));
```
O `q4_dados.m` hoje tem `Mp = 40.1008` fixo e arredondado: remover. Regerar `logs/q0_parametros.txt` com os valores v2,
comparando com `PARAMETROS.md` §1 (diferença < 1e-9).

### C-MAT.2 — Q3 refeita do zero (a planta mudou de natureza)
A planta agora tem **par complexo pouco amortecido (ζ ≈ 0,313, ωn ≈ 3,05)** e e_ss = 1,5% com C = 1.
- **Q3a:** projete avanço/atraso para **ζ = 0,5** e **e_ss ≤ 4%**. Isso exige ganho DC do compensador ≥ 24/65,7382 = **0,3651**.
  Primeiro mostre o LGR da planta com `sgrid(0.5,[])` e diga se só o ganho resolve. Se não resolver, use avanço
  (condição de ângulo, com a conta do ângulo que falta) e, se o erro estourar, acrescente atraso. Mantenha `rlocfind`
  no ponto, a equação do LGR e o `hold on` se houver dois ganhos. O projeto antigo de cancelamento não serve mais.
- **Q3b:** realimentação de estados com integrador, ζ = 0,707, e_ss = 0, observador 2 a 5× mais rápido. Escolha e
  justifique um ωn novo (a planta agora é bem mais rápida: o polo real fica em −0,76 e o par em ωn ≈ 3).
  **Condições iniciais (pedido do PDF):** nos dois ramos, a planta começa em `x0_planta` com y(0) entre 0,3 e 1
  (ex.: em `tf2ss`, C = [0 50 464,36], e `x0_planta = [0;0;0.001]` dá y(0) ≈ 0,464); o observador começa em `zeros(3,1)`.
  As curvas dos ramos medido e estimado devem ser **visivelmente diferentes** no início, com a norma do erro de
  estimação indo a ≈ 0.
- Refazer tudo da Q3: logs `q3_modelo`, `q3a`, `q3b`, LGRs, Simulink, scopes, tabelas e texto.

### C-MAT.3 — Q1 refeita (a inércia ficou 12,6× maior)
- Valores ✔ novos: polos com Kc = 0 em **−250, −142.219, −0.79936**; zero do LGR de Kc em **−0.161172**. Confira antes de projetar.
- Refaça a) Kc, b) PI (ζ = 0,707), c) pré-filtro e d) avaliação, com o **mesmo método** usado antes. Reescolha o ωn da
  malha de velocidade para a nova mecânica e justifique (a dinâmica mecânica ficou bem mais lenta).
- Na d), **use um degrau de amplitude realista** (ex.: 100 rad/s), ou mantenha 1 rad/s e acrescente a frase de escala
  linear com os picos multiplicados (ver C6).
- Refazer: logs `q1_modelo`, `q1a`, `q1b`, `q1c`, `q1d`, LGR sobreposto, Simulink, scopes, tabela e texto.

### C-MAT.4 — Q4 regerada (muda pouco)
- Mp = 45.0532137 kg → J_portão = 135.159641 → J_ref = 5.279673e−5 → J_eq = 0.02505280; polos **−7954.565 e −93.334**;
  ganho DC 1.935484 (praticamente igual). Rodar `projetar_q4.m` de novo e atualizar todos os números no texto.
- **Corrigir no texto, se aparecer:** a relação entre ω_m e θ̇ é **1600:1** (1/k = a·N/r_w), e não 120:1.

### C-MAT.5 — Premissas e capa
Reescrever o item das premissas que diz "A inércia de carga do PMSM usa i = 1 na fórmula do enunciado" para explicar
a leitura v2 (Σ Dⱼ) com os dois argumentos de `PARAMETROS.md` §6, item 2, e citar os valores da leitura literal.

**Pronto quando:** `grep -rn "0.1497\|0,1497\|3878\|40,1008\|40.1008\|0.00987\|0,00987\|1681/11222\|897760" relatorio/ logs/`
não retorna nada, exceto na frase das premissas que cita a leitura alternativa.

---

## C2 — Q2c: proteção contra falta d'água na bomba pressurizadora
**Problema:** na simulação de 24 h, x1 mínimo = **0,0341 m (2% de H1)**. O PDF pede "não ocorrer pane de falta d'água
na bomba". Além disso, se x1 chegar a 0, o integrador satura mas a vazão q continua sendo retirada: água criada do nada.

**Fazer** (`rascunho/montar_q2c.m`, `simulink/q2c*.slx`, `rascunho/avaliar_q2.m`):
- Intertravamento com histerese sobre x1: **bloqueia** a bomba pressurizadora com x1 < **0,10·H1 = 0,15546 m** e
  **libera** com x1 > **0,25·H1 = 0,38865 m**.
- Com a bomba bloqueada: i = 0 e ω_ref = 0, com os **dois integradores dos PI congelados**, usando o mesmo anti-windup.
- Regerar a simulação de 24 h. Reportar via `cw`: x1 mínimo, número de bloqueios, tempo total bloqueado, pressão
  mínima no chuveiro nos pulsos, volume entregue e pico de corrente. Atualizar a tabela da Q2d e o texto: durante o
  bloqueio, a pressão cai e o chuveiro pode parar (< 3,5 mca). É o custo da proteção, porque 43 L/min < 66,7 L/min.
- O degrau local (11,5 → 12 mca) não muda.

**Pronto quando:** x1 mínimo ≥ ≈ 0,15 m e a figura de 24 h mostra os períodos de bloqueio.

---

## C3 — Q2a/Q2b: boia DESLIGANDO e RELIGANDO, e o scope "vazio"
**Problemas:**
1. O scope da vazão da bomba de poço parece vazio: a bomba só fica ligada de 0 a 978 s, num eixo de 86 400 s.
2. O PDF pede a boia desligando a 90% **e religando** a 25%. Nas 24 h, só desliga. A religação calculada
   (`t_liga_seguinte`, já no log) é em ≈ 642 982 s ≈ 7,4 dias.

**Fazer:**
- **Zoom:** rode o modelo da Q2a com `StopTime = 2000` (mesmas condições iniciais) para os scopes da bomba de poço e do
  nível da caixa 1, mostrando os limiares de 25% e 90% e o comando da boia (0/1). Faça o mesmo na Q2b.
- **Ciclo completo na Q2a:** simulação de **8 dias = 691 200 s**, mesmos pulsos, ode23t/ode15s. Figura com eixo em
  dias: x1 com os dois limiares, comando da boia e x2. Reportar via `cw` o instante de religação simulado ×
  `t_liga_seguinte` (aceite alguns % de diferença, porque os pulsos alteram a drenagem).
- **Q2b:** calcular o tempo até a religação. Se passar de 30 dias, não simular: escrever o número e explicar.
- Texto: 2 ou 3 frases sobre por que a boia demora dias (gravidade dá ≈ 0,02 a 0,15 L/min no cano 1, contra 650 L entre os limiares).

**Pronto quando:** o PDF mostra o nível cruzando 90% (desliga) e 25% (religa), e nenhum scope parece vazio.

---

## C-CMD — Comandos completos: nenhuma variável pode "aparecer do nada" (IMPORTANTE)
**Problema:** os logs usam variáveis que nunca aparecem sendo definidas: `P0`, `Pkc`, `Lcorr`, `D0` (Q1); `A1`, `R1h`,
`Pn`, `Pg`, `ref`, `out`, `pulsos`, `trecho_estavel`, `teste_a` (Q2); `Gm`, `Am`, `no_batente`, `ajustado` (Q4). Elas
vêm de `rascunho/q*_dados.m` e de simulações rodadas por fora. O professor exige "mostre o comando e resultado" e
"não serão aceitos scripts". Do jeito que está, **fica parecendo que um script rodou escondido**.

**Fazer:**
- No **início do primeiro log de cada questão** (`q1_modelo`, `q2a`, `q3_modelo`, `q4a`), passe pelo `cw` **todas** as
  definições que hoje estão nos `q*_dados.m`: parâmetros (`Rs = 1.2`, `R1h = 474750`...), matrículas e pᵢ (C-MAT.1),
  funções anônimas (`Pn = @(H,ut,uc) ...`, `Pg = @(x2) ...`) e funções de transferência (`G1 = 1/(Rs+s*Lq)`...).
  Os parâmetros podem ser vários por linha, para não ficar enorme.
- **Simulações:** o comando que roda o modelo tem que aparecer no log (`out = sim('q2a_boia');`), assim como qualquer
  índice usado depois (`pulsos = ...`, `trecho_estavel = ...`, `teste_a = ...`).
- Os `.m` do `rascunho/` podem continuar existindo para **gerar** os logs, mas o log tem que ser autossuficiente:
  copiando os comandos dele na ordem, num MATLAB limpo com os `.slx` na pasta, tudo roda.
- **Teste obrigatório:** em um MATLAB novo (`clear all`), execute em sequência só as linhas `>>` extraídas dos logs de
  cada questão (script temporário em `rascunho/`, que depois é apagado) e confirme que não há erro de "Unrecognized
  function or variable". Registre o resultado do teste no resumo ao usuário.

**Pronto quando:** o teste de reexecução passa nas 4 questões.

---

## C-BLK — Equações da Q2 em blocos do Simulink, e não em "MATLAB Function"
**Problema:** na Q2, a física e os PIs estão dentro de blocos **MATLAB Function** (`rede`, `dinamica`, `consumo`,
`pi_limitado`), ou seja, código dentro do Simulink. O PDF pede "Modelo de blocos do Simulink" e recusa scripts. O
professor pode olhar o diagrama e não ver as equações. As Q1, Q3 e Q4 já usam blocos padrão.

**Fazer** (mantendo exatamente as mesmas equações do `MODELAGEM.md`):
- Q2a/Q2b, rede: `q12 = max(0, h1+x1−H2[−pg])/R1h` → Sum + Saturation (inferior 0) + Gain. O bloqueio com caixa 2 cheia
  vai com Relational Operator + Product. `P_nó = H/(1+R2h(ut/Rt+uc/Rc))` → Gain, Sum, Divide. A regra do chuveiro
  (`p_teste ≥ 3,5`) → Relational Operator + Product. Pg → Fcn ou Math Function (potência), com nome claro.
- Q2c: `Hb = a0·ω² − a2·q²` → Math Function (square) + Gain + Sum; `Th = ρg·Hb·q/(η·max(ω,0,1))` → Product, MinMax
  e Divide; os balanços → Sum + Gain + Integrator.
- **PIs da Q2c com blocos padrão:** Gain (Kp), Integrator (Ki), Saturation e anti-windup por back-calculation com Sum
  + Gain, ou o bloco PID Controller (forma PI, com saturação e anti-windup "back-calculation").
- Agrupar em **subsistemas com nomes** ("Caixa 1", "Cano 1", "Rede de consumo", "Bomba", "PI de pressão") para o
  diagrama ficar legível, e imprimir também o interior de cada subsistema (`print_modelo('mdl/Subsistema',...)`).
- **Validação obrigatória:** rodar o modelo novo e o antigo com as mesmas entradas e mostrar, via `cw`, que a diferença
  máxima de x1, x2, q12 e P_nó é < 1e-6 (Q2a e Q2b) e que as métricas da Q2c (degrau e 24 h) batem. Só depois
  substitua o modelo antigo.
- **Se o tempo apertar:** mantenha os MATLAB Function, mas coloque no relatório, logo abaixo de cada diagrama, o código
  de cada bloco com as equações correspondentes em LaTeX, e explique. É pior, mas é melhor do que esconder.

---

## C-PREM — Premissas que faltam no relatório
Acrescentar à seção "Premissas e convenções":
1. **Q1:** L_d não entra no modelo porque, no controle FOC, a corrente de eixo direto é mantida em zero (i_d = 0) e o
   torque depende só de i_q. Por isso só L_q aparece.
2. **Unidades corrigidas do enunciado:** Jm "Kgm" → kg·m²; Bm "N/m/s" → N·m·s/rad (Q1 e Q4); L_h "2,0x⁶" → 2,0×10⁶.
3. **Q2:** o enunciado fala em "torneiras" e "chuveiros", no plural. Foram modelados **um ponto de cada tipo**, com os
   pulsos defasados de 1 h (nunca abertos ao mesmo tempo).
4. **Q4:** abertura total do portão = **90°** (o enunciado não dá o ângulo). O ciclo simulado é abertura → fechamento
   (o PDF diz "fechamento e abertura"; justificar ou inverter a ordem no ensaio).

---

## C4 — Scopes: referência amarela invisível
Em `ferramentas/scope_print.m`, antes do `print`: `set(f,'InvertHardcopy','off');` (mantém o fundo escuro, igual à tela).
Regerar todos os `figs/*_scope_real_*.png` e abrir cada um. Se o fundo escuro ficar ruim, a alternativa é fundo
branco com a linha de referência em preto, pela configuração de estilo do Scope.

---

## C5 — Limpeza dos logs (mudar o script e regerar; **nunca editar o .txt à mão**)
- Q1: remover `qual_simbolico = which('syms')` (responde `0x0 empty`).
- Q2c: remover `dif_ref = obtido-ref` (0,42 na corrente por causa de referência arredondada) ou comparar com
  `i* = 801.420639` em diferença relativa.
- Q3 (e qualquer outro log): sobra a palavra solta **"Model Properties"** depois de cada `tf` exibida. É o texto do link
  que o `cw` mantém. Em `ferramentas/cw.m`, troque a regex para **apagar a linha inteira** desse link:
  `out = regexprep(out, '[^\n]*<a href="matlab:[^\n]*\n?', '');`
  Regerar os logs afetados.

---

## C6 — Q1d: escala do degrau
Se a C-MAT.3 mantiver o degrau de 1 rad/s, acrescente após a tabela: "Como o modelo é linear, as grandezas escalam com
a amplitude do degrau. Para um degrau de 100 rad/s, os picos seriam X A em I_qs e Y V em V_q." Calcule X e Y via `cw`
(`100*max(abs(...))`). Se o degrau já for realista, pule este item.

---

## C-TXT — Texto: mais descrição, interpretação e conclusões
**Problema:** o relatório atual é quase só comando e resultado, com pouco texto explicando **por que** cada escolha
foi feita e **o que** os resultados significam. Não há introdução, conclusão por questão nem conclusão geral. O PDF
pede explicitamente "Avaliar o desempenho do controlador em função dos resultados obtidos e especificações requeridas".

**Fazer DEPOIS da C-MAT, C2 e C3**, para o texto já usar os números finais.

### Estrutura (em todas as questões)
Cada questão, e cada item a), b), c)..., segue esta ordem:
1. **Objetivo** (1 a 2 frases): o que o item pede, nas palavras do enunciado, com as especificações (ζ, e_ss, ts...).
2. **Modelagem/abordagem:** cada equação vem com uma frase dizendo o **significado físico** (ex.: "o termo K_b·ω é a
   força contraeletromotriz, que se opõe à tensão aplicada"). Nada de equação solta.
3. **Projeto:** **justificar cada escolha** (por que esse ωn, por que esse zero do PI, por que avanço e não atraso, por que
   esses polos do observador) com um argumento técnico e um número.
4. **Resultados:** depois de **cada figura**, 2 a 4 frases interpretando o que ela mostra (ex.: "a Figura 7 mostra que a
   velocidade atinge a referência em 0,18 s, com sobressinal de 4,1%, porque o pré-filtro cancela o zero do PI").
5. **Avaliação de desempenho:** tabela especificação × obtido + um parágrafo dizendo se **cada especificação foi
   atendida**, com folga ou não, e explicando os desvios.
6. **Conclusão da questão:** 1 a 2 parágrafos (≈ 150 a 250 palavras): o que foi atingido, limitações do modelo/projeto
   e uma sugestão de melhoria.

### Conteúdo que precisa aparecer (usar os números finais dos logs)
- **Introdução geral** (nova, antes da Q1, ≈ 200 palavras): objetivo do trabalho (projeto no domínio do tempo), as 4
  plantas, as ferramentas (MATLAB/Simulink, LGR, realimentação de estados) e a organização do relatório.
- **Q1:**
  - por que a realimentação K_c acelera a malha interna e permite tratar as malhas em cascata;
  - a separação de dinâmicas (polos elétricos × mecânicos);
  - o efeito do zero do PI no sobressinal e como o pré-filtro o elimina;
  - o efeito da inércia de carga (J ≈ 15·Jm) na velocidade de resposta;
  - se a corrente e a tensão de pico são plausíveis para o motor.
- **Q2:**
  - por que a gravidade nunca dá 3,5 mca no chuveiro (perdas no cano 2 e nas conexões);
  - por que a boia leva dias para religar;
  - por que a caixa hermética guarda menos água (ar comprimido);
  - que a pressurização atinge 12 mca, mas exige ≈ 640 mca na bomba e ≈ 800 A, e o custo do intertravamento;
  - **crítica de engenharia aos dados** (resistências muito altas, 78 conexões em 25 m) e sugestões (cano mais
    grosso, menos conexões, bomba na distribuição).
- **Q3:**
  - por que a planta (ζ ≈ 0,31) precisa de compensação para ζ = 0,5;
  - o compromisso entre ζ e erro e como o compensador resolve isso;
  - comparação entre o projeto clássico (a) e a realimentação de estados (b): vantagens, ação integral e e_ss = 0;
  - a convergência do observador e o efeito das condições iniciais diferentes.
- **Q4:**
  - as simplificações do modelo (eixo vertical sem gravidade, sem fim irreversível, inércia refletida desprezível por
    causa da relação de 1600:1);
  - a folga do PI em relação ao ts ≤ 4 s;
  - a interpretação do ciclo on/off (rotação × translação);
  - o ajuste dos fins de curso e a segurança (trava do sem fim; sugestão de sensor antiesmagamento citado no enunciado).
- **Conclusão geral** (nova, no fim, ≈ 300 a 400 palavras):
  - uma **tabela-resumo** com todas as especificações do PDF × obtido (Q1 a Q4) e se foi atendida (✔/✘);
  - os principais aprendizados;
  - as limitações (as suposições adotadas, os dados do enunciado);
  - sugestões de trabalhos futuros.

### Regras de redação
- Português formal e **impessoal** ("foi projetado", "observa-se"), sem "eu" ou "nós".
- **Toda afirmação sobre resultado traz o número** do log ou da tabela. Nunca invente valores: se não existe no log, calcule via `cw` primeiro.
- **Numere e cite** as figuras e tabelas ("Figura 3", "Tabela 2"), com legendas descritivas.
- Nada de enchimento: cada frase precisa informar algo. Prefira parágrafos curtos.
- Os blocos de comando e resposta continuam como estão (são exigência do professor). O texto **explica** esses blocos,
  não os substitui.

**Pronto quando:**
- toda figura tem uma frase de interpretação logo depois;
- cada questão tem avaliação e conclusão;
- existem introdução e conclusão geral com a tabela-resumo;
- um `grep` não acha nenhuma figura sem "Figura N" citada no texto.

---

## C-CW — Capturas do Command Window no apêndice
`rascunho/capturar_command_window.m` tem `assert`s com os valores **antigos** (`Kp-0.021289`, `K-0.084306`,
`ess_percentual-3.4316`, `x2_faixa(1)-2.5513`, `info_b.SettlingTime-0.85719`...) e os comandos da Q1 e da Q3 do
projeto antigo. Atualize os comandos e os valores para o projeto novo (C-MAT, C2, C3) e **recapture as 4 imagens**
com o MATLAB Desktop visível. Abra cada PNG e confira que mostra os números novos.

---

## (Opcional, se sobrar tempo) C-OPT
- **Apêndice de verificações:** mover para um apêndice "Verificações numéricas" os logs longos que só conferem
  (comparação com os valores ✔, solução exata por intervalos da Q2a e Jacobiano por diferenças da Q2c), deixando o
  corpo de cada questão mais legível. Os comandos continuam no relatório, só mudam de lugar.
- **Q4c com a malha de velocidade:** usar o PI da Q4b como malha interna e o relé de fim de curso gerando a referência
  (±25 rpm / 0), em vez de tensão em malha aberta. Isso integra os itens b e c. Se fizer, refazer a C-MAT.4/Q4d (a
  distância de parada muda).

---

## C7 — PDF pelo Word (vírgulas espaçadas nas equações)
O `.docx` já tem 438 equações nativas do Word e o texto-fonte está correto (`7{,}1667`, `\mathrm{mca}`). Quem estraga é
o LibreOffice (o PDF atual tem "Creator: Writer").
1. Testar `New-Object -ComObject Word.Application`. **Se houver Word:** gerar o PDF pelo COM (`SaveAs` com formato 17,
   caminhos absolutos).
2. **Se não houver:** gerar o .docx e avisar o usuário para abrir no Word (ou Word Online da UFAM) e *Salvar como PDF*.
   Plano B: trocar nos `.md` os decimais dentro das fórmulas de `7{,}1667` para `\text{7,1667}` e regerar.
3. Conferir as páginas com decimais em fórmulas.

---

## C8 — Fechamento
1. Regerar o `.docx` e o PDF (C7). Abrir e conferir **todas** as páginas: o texto novo da C-TXT muda a paginação do relatório inteiro.
2. `grep` dos números antigos: os da C-MAT, mais `0,0341`, `0.034089`, `which('syms')`, `dif_ref`, `Model Properties`.
   Repetir o teste de reexecução dos logs da C-CMD com a versão final.
3. Atualizar o `CHECKLIST.md`, commit `Correcoes da revisao final` e push.
4. Mostrar ao usuário: o que mudou (antes → depois, com números), os novos ganhos e polos da Q1 e da Q3, o número de
   páginas e o caminho do PDF.

---

## Se o professor responder que a leitura LITERAL (produto) é a certa
Pule a C-MAT. Restaure `calc/PARAMETROS_leitura_literal_ANTIGO.md` → `PARAMETROS.md` e
`calc/MODELAGEM_leitura_literal_ANTIGO.md` → `MODELAGEM.md`, e faça só C1-antigo (condições iniciais da Q3b:
`x0_planta = [0;0.01;0.05]`), C2 a C8.
