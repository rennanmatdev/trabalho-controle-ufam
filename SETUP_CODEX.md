# SETUP — preparar a máquina para o Codex controlar o PC e o MATLAB

Para quem vai rodar o Codex. Leva cerca de 30 a 40 min. Escrito para **Windows**; as diferenças do Linux estão no final.
**Não pule o Passo 7 (autoteste).** É ele que garante que os prints vão sair.

---

## Passo 1 — Requisitos de software
| O quê | Para quê | Como conferir/instalar |
|---|---|---|
| MATLAB **R2021a ou mais novo** (ideal: R2023a+) | servidor MCP oficial exige R2021a+ | `ver` no MATLAB |
| Simulink + **Control System Toolbox** | rlocus, rlocfind, place, stepinfo | `ver` (devem aparecer) |
| MATLAB no **PATH** do Windows | o Codex e o servidor MCP acham o MATLAB | PowerShell: `where.exe matlab` deve achar `...\R20xx\bin\matlab.exe`. Se não achar, adicione `C:\Program Files\MATLAB\R20xx\bin` em Variáveis de Ambiente > Path |
| Codex CLI **0.171.0 ou mais novo** (tem o GPT-6.2) | o agente | `codex --version`; atualizar: `npm install -g @openai/codex@latest` |
| Plano ChatGPT **Plus, Pro ou Edu** | Free/Go só dão acesso ao GPT-6 Luna, fraco demais para este trabalho | no Edu, o admin precisa ter liberado o GPT-6.2 |
| Git | desfazer qualquer estrago do Codex | `winget install Git.Git` |
| Pandoc | gerar o .docx com **equações nativas do Word** (o professor pede editor de equações) | `winget install JohnMacFarlane.Pandoc` |
| Word **ou** LibreOffice | converter .docx em PDF | Word já instalado ou `winget install TheDocumentFoundation.LibreOffice` |

Feche e reabra o terminal depois de instalar, para o PATH atualizar.

## Passo 2 — Configurações do Windows (para os prints)
- **Configurações > Sistema > Tela > Escala = 100%.** Com 125% ou 150%, o print do Scope sai cortado ou deslocado.
- Desative o descanso de tela e a suspensão enquanto o Codex trabalha (Energia > Nunca).
- Não mexa no mouse nem deixe janelas por cima do MATLAB enquanto o Codex tira prints dos scopes.

## Passo 3 — Pasta do projeto
1. Extraia `trabalho_controle.zip` em `C:\Users\<SEU_USUARIO>\trabalho_controle` (caminho **sem acentos e sem espaços**).
2. No PowerShell, dentro da pasta:
   ```powershell
   git init
   git add -A
   git commit -m "estado inicial"
   ```
   Assim dá para voltar atrás se o Codex fizer besteira: `git log`, `git checkout -- .`.

## Passo 4 — Servidor MCP oficial do MATLAB (é o que dá ao Codex o controle do MATLAB)
1. Baixe `matlab-mcp-server-windows-x64.exe` de https://github.com/matlab/matlab-mcp-server/releases/latest
   e salve em `C:\ferramentas\matlab-mcp-server-windows-x64.exe`.
2. Instale o add-on no MATLAB (uma vez só):
   ```powershell
   C:\ferramentas\matlab-mcp-server-windows-x64.exe --setup-matlab
   ```
3. Ferramentas que o Codex vai ganhar: `evaluate_matlab_code`, `run_matlab_file`, `check_matlab_code`,
   `detect_matlab_toolboxes`, `run_matlab_test_file`.

## Passo 4b (OPCIONAL, cerca de 10 min) — Skills oficiais da MathWorks para agentes
Não existe skill de projeto de controle (LGR, compensador, alocação de polos). Esse projeto o Codex faz com as
regras do AGENTS.md. Mas há skills que ajudam no **equacionamento** e no **Simulink**:

| Skill | Para quê, neste trabalho | Requer |
|---|---|---|
| `matlab-use-symbolic-math` | deduzir e **conferir simbolicamente** as FTs e os modelos de estado (Q1, Q2, Q4) | Symbolic Math Toolbox |
| `building-simulink-models` / `arranging-simulink-layouts` | montar os modelos e deixar o diagrama legível para print | Simulink, R2023a+ |
| `matlab-configure-scope-object` | configurar os blocos Scope (2 entradas, legenda, grade) | Simulink |
| `simulink-linearize` | linearizar a Q2c em torno do ponto de operação | Simulink Control Design (se não tiver, usa `linmod`) |

**Não usar** `simulink-control-motors`. Ela exige o Motor Control Blockset e trocaria o diagrama do professor da Q1 por um FOC pronto.

Instalação (PowerShell, com internet no PC):
1. Baixe `agentic-toolkit-installer.exe` de https://github.com/matlab/agentic-toolkit-installer/releases/latest
2. Rode:
   ```powershell
   .\agentic-toolkit-installer.exe install --matlab-root "C:\Program Files\MATLAB\R20xx" --disable-telemetry true
   ```
   Quando ele perguntar os grupos de skills, escolha **só**: MATLAB Core, Math and Optimization, Model-Based Design
   Core (Simulink), Signal Processing e Control Systems (Simulink). Muitos grupos atrapalham o agente.
3. Esse instalador **também instala o servidor MCP** (Passo 4) e registra o MCP no Codex. Depois, confira se o
   `config.toml` ficou como no Passo 5 e acrescente o que faltar (`env_vars`, timeouts, args).
4. Para conferir, rode no MATLAB `satk_doctor` e, no Codex, pergunte: "Quais skills de MATLAB/Simulink você tem?"

**Se falhar ou demorar mais de 15 min, pule.** O trabalho funciona sem as skills: o AGENTS.md já cobre tudo.
Com MATLAB anterior a R2023a, as skills de Simulink não funcionam (as de MATLAB sim, a partir de R2021a).

## Passo 5 — Configurar o Codex: acesso total + MATLAB
Edite (ou crie) `C:\Users\<SEU_USUARIO>\.codex\config.toml`:

```toml
# acesso total ao PC, sem pedir aprovação (use só nesta máquina e neste trabalho)
sandbox_mode = "danger-full-access"
approval_policy = "never"
model = "gpt-6.2-astra"          # o mais forte; troca para gpt-6.2-sol nas etapas braçais (ver PROMPTS.md)
model_reasoning_effort = "high"

[mcp_servers.matlab]
command = 'C:\\ferramentas\\matlab-mcp-server-windows-x64.exe'
args = [
  '--initial-working-folder=C:\\Users\\<SEU_USUARIO>\\trabalho_controle',
  '--matlab-display-mode=desktop',
  '--matlab-session-mode=new',
  '--disable-telemetry=true',
]
env_vars = ["WINDIR"]          # obrigatório no Windows, senão o Simulink não abre
startup_timeout_sec = 120      # o MATLAB demora para abrir
tool_timeout_sec = 900         # simulações longas (Q2) passam de 60 s
```
- Troque `<SEU_USUARIO>`. No TOML, entre aspas simples, a barra invertida é literal. Mantenha as barras duplas, como no exemplo oficial.
- **Modelo:** `gpt-6.2-astra` (effort `high`) nas etapas de **equações e projeto**; `gpt-6.2-sol` (effort `high`)
  nas etapas **braçais** (Simulink, prints, relatório). Troque no meio da sessão com `/model`. Cada prompt do
  `PROMPTS.md` diz qual usar. Motivo: no Plus, o Astra tem cota curta (cerca de 6 a 50 mensagens a cada 5 h); o Sol rende
  cerca de 3× mais. Se a cota do Astra acabar, siga com o Sol em `xhigh`. **Nunca** use Luna ou Terra neste trabalho.
- Se o Codex reclamar de alguma chave, apague só aquela linha e avise.
- Se `approval_policy = "never"` estiver bloqueado na máquina (máquina gerenciada), use `codex --dangerously-bypass-approvals-and-sandbox`, ou aceite as aprovações manualmente.

## Passo 6 — Primeira execução
```powershell
cd C:\Users\<SEU_USUARIO>\trabalho_controle
codex
```
Dentro do Codex, rode `/mcp` e confirme que o servidor `matlab` aparece com as 5 ferramentas.
O Codex lê o `AGENTS.md` sozinho.

## Passo 7 — Autoteste (OBRIGATÓRIO antes do trabalho)
Cole o **Prompt 0** do arquivo `PROMPTS.md`. O Codex vai:
- rodar `ferramentas/verificar_ambiente.m`, que gera `logs/ambiente.txt` (tudo tem que estar OK);
- rodar `ferramentas/autoteste.m`, que gera em `teste/` um LGR com ponto, o diagrama Simulink, o print real do scope e os gráficos de reserva.
**Abra você mesmo cada PNG em `teste/`.** Se o `scope_real_ry.png` estiver errado, o plano B já está pronto (seção "Evidências" do AGENTS.md).

## MATLAB sem internet: o que muda
- **O trabalho em si não precisa de internet no MATLAB.** Control System Toolbox, Simulink, rlocus, sim e
  exportgraphics funcionam offline. O servidor MCP também roda localmente (com `--disable-telemetry=true` ele não
  manda nada para fora).
- **O Codex precisa de internet** (ele roda na nuvem da OpenAI). O PC tem que estar online, mesmo que o MATLAB esteja
  bloqueado pelo firewall. Se o PC inteiro estiver sem internet, o Codex não funciona nele.
- **Downloads (servidor MCP, Git, Pandoc, LibreOffice):** se o `winget` não funcionar no PC, baixe os instaladores em
  outro computador e leve de pendrive.
- **`--setup-matlab` falhou?** Pule esse passo: ele serve para conectar numa sessão compartilhada, e nós usamos
  `--matlab-session-mode=new`. Se o MCP mesmo assim não conectar, vá para o plano B.
- **Licença:** se o MATLAB dele abre normalmente hoje, ele vai abrir igual quando o Codex chamar. Teste antes:
  `matlab -batch "disp(version)"` no PowerShell tem que imprimir a versão.

## Se o MCP não funcionar (plano B: sem MCP, sem perder nada)
Com acesso total, o Codex chama o MATLAB direto pelo terminal. São dois modos:

**B1 — contas, LGR, diagramas e gráficos (sem interface):**
```powershell
matlab -batch "cd('C:/Users/<SEU_USUARIO>/trabalho_controle'); addpath('ferramentas'); verificar_ambiente"
```

**B2 — o que precisa de janela (print REAL do Scope e autoteste completo):** abre o MATLAB com interface, roda e fecha.
```powershell
matlab -wait -logfile logs\execucao.log -r "try, cd('C:/Users/<SEU_USUARIO>/trabalho_controle'); addpath('ferramentas'); autoteste; catch e, disp(getReport(e)); end; exit"
```
- `-wait` faz o PowerShell esperar o MATLAB terminar, e o `logs\execucao.log` guarda tudo o que apareceu na tela.
- O `try/catch ... exit` garante que o MATLAB fecha mesmo com erro, senão o Codex fica travado esperando.
- Cada chamada abre o MATLAB de novo (de 20 a 60 s). Por isso, agrupe vários comandos num `.m` em `rascunho/` por chamada.
- As variáveis não ficam guardadas entre chamadas: cada `.m` precisa recriar o que usa (ou `save`/`load` em `rascunho/dados.mat`).

## Linux (se for o caso)
- Binário Linux na mesma página de releases; `chmod +x`. Config em `~/.codex/config.toml`, sem `env_vars = ["WINDIR"]`.
- Precisa de sessão gráfica (X11/Wayland) para os scopes. `capturar_tela.ps1` não serve: use `gnome-screenshot -f arquivo.png` ou `import -window root arquivo.png`.
- Pandoc/LibreOffice pelo gerenciador de pacotes.
