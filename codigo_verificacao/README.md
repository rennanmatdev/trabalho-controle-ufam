# Código MATLAB e modelos Simulink para conferência

Esta pasta reúne o código de cálculo **separado por questão**. Os arquivos `Q1.m` a `Q4.m` contêm os comandos usados na elaboração do relatório, com comentários que explicam cada etapa. Os modelos executáveis estão em `simulink/`. O relatório entregue continua em `relatorio/relatorio-latex.pdf`.

## Como executar

1. Abra o MATLAB R2024a com Control System Toolbox e Simulink.
2. Defina como pasta atual a **raiz deste repositório** (a pasta que contém `PARAMETROS.md`).
3. Execute uma questão por vez, de preferência em uma sessão nova:

```matlab
addpath('ferramentas');
run('codigo_verificacao/Q1.m')
```

Troque `Q1.m` por `Q2.m`, `Q3.m` ou `Q4.m`. A Q2 faz simulações longas e pode levar alguns minutos. Os comandos mostram os valores no Command Window. Os arquivos `.slx` podem ser abertos para inspecionar os blocos, os sinais e os scopes; por exemplo, `open_system('simulink/q1_pmsm.slx')`.

| Questão | Código | Modelos principais | O que conferir |
|---|---|---|---|
| Q1 | `Q1.m` | `simulink/q1_pmsm.slx` | função de transferência, ganhos `Kc`, `Kp`, `Ki`, polos, resposta com e sem pré-filtro, corrente e tensão máximas |
| Q2 | `Q2.m` | `simulink/q2a_boia.slx`, `q2b_fechada.slx`, `q2c_bomba.slx` | níveis, pressão e vazão nas caixas abertas/fechada e com bomba; linearização; comparação dos três casos |
| Q3 | `Q3.m` | `simulink/q3a.slx`, `q3b_obs.slx` | compensação de fase, erro de regime, polos, estados, observador e resposta |
| Q4 | `Q4.m` | `simulink/q4b_vel.slx`, `q4c_fimcurso.slx` | modelo eletromecânico, PI de velocidade, ciclo do portão e posição dos sensores |

Os resultados esperados de cada item estão nas transcrições `logs/q1*.txt` a `logs/q4*.txt`. As equações, hipóteses e justificativas estão em `relatorio/q1.md` a `relatorio/q4.md` e no PDF. `PARAMETROS.md` e `MODELAGEM.md` registram as convenções e os valores de referência.

## Escopo e observação de conferência

Os scripts carregam e simulam os modelos existentes; **não** recriam os diagramas `.slx`. Os três modelos da Q2 dependem também das versões históricas em `simulink/comparacao/` para conferir a equivalência entre realizações. O código da Q2 altera temporariamente um modelo histórico carregado na memória para comparar a integração do volume e o fecha sem salvar. Os arquivos de modelo no disco não são modificados.

Uma execução completa de `reexecutar_logs('validar','logs')` executou 566 comandos sem erro. Esse modo verifica a execução, não compara automaticamente os números impressos. Em Q2d, o segundo valor de `p_ch_max` foi `0,11801` na nova execução e aparece como `0,1181` na transcrição antiga; os resultados podem variar ligeiramente com a simulação. Consulte `logs/validacao_final.txt` e `logs/saida_validacao_completa.txt`.

Os scripts são material suplementar para conferência. O PDF preserva a apresentação solicitada para a entrega.
