# Estado das correções v4

Os itens obrigatórios 1 a 5 foram concluídos, cada um com seu commit:

| Item | Commit | Resultado |
|---|---|---|
| 1 | `4e86845` | Revisão externa incorporada nas fontes e no LaTeX; versões antigas DOCX/PDF removidas. |
| 2 | `f37b03c` | Comparação antecipada retirada do log e do relatório da Q2a. |
| 3 | `1ea950a` | Comparações com constantes digitadas retiradas do corpo; cálculos mantidos. |
| 4 | `b2ebd09` | Laços longos reunidos no apêndice de verificações numéricas. |
| 5 | `3599695` | Cinco LGRs regenerados no MATLAB e comandos `cw` apresentados antes das figuras. |

O item 6 também foi concluído. Na F1, os limites da cascata Q2c são $1,2\omega^*=58,096$ rad/s e $1,2i^*=961,7$ A. A simulação de 24 h atingiu exatamente esses máximos, entregou 5.771,5 L ao chuveiro, teve 11 bloqueios durante 2.302,5 s e manteve corrente e referência de rotação nulas nos bloqueios. A Tabela 8, a figura de 24 h, os diagramas dos limitadores, a comparação Q2d e as capturas do Command Window foram atualizados. A linha de base anterior permanece identificada como histórica no corpo da Q2.

Na F10, dois Scopes reais do ramo com estados medidos da Q3b foram capturados no MATLAB Desktop e inseridos no relatório. Na F13, os gráficos das quatro questões foram regenerados com acentos nos títulos, eixos e legendas; a Q4d usa $10^{-3}$ grau no lugar de “mgrau”. As imagens novas foram abertas e conferidas. `PARAMETROS.md` e `MODELAGEM.md` permaneceram intactos.

O arquivo de entrega é `relatorio/relatorio-latex.pdf`, recompilado duas vezes com pdfLaTeX e conferido com 122 páginas A4. As páginas afetadas, a Tabela 8, os Scopes da Q3b, a Q4d e o apêndice foram renderizados e inspecionados.
