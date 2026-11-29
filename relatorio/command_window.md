# Apêndice — Command Window do MATLAB

As capturas mostram trechos da execução no MATLAB R2024a. As transcrições completas dos comandos e resultados estão nas questões correspondentes.

## Questão 1 — Controle de velocidade do PMSM

![Figura 66. Ganho e polos obtidos com `rlocfind`, ganho integral e erro estacionário ao degrau.](figs/q1_command_window.png){width=16.2cm}

O ganho proporcional e o ganho integral determinam a resposta da malha de velocidade (Figura 66). O erro estacionário analítico verifica o rastreamento de uma referência constante.

## Questão 2 — Proteção da bomba pressurizadora

![Figura 67. Nível mínimo, número de bloqueios e volume entregue ao chuveiro em 24 h.](figs/q2_command_window.png){width=16.2cm}

Na Figura 67, o nível mínimo de 0,15546 m confirma a proteção da entrada da bomba. Os 11 bloqueios limitaram o volume entregue a 5.783,5 L no ensaio diário.

# Apêndice — Command Window do MATLAB (continuação)

## Questão 3 — Compensador por LGR

![Figura 68. Ganho e polos do compensador, amortecimento e erro estacionário percentual.](figs/q3_command_window.png){width=16.2cm}

Na Figura 68, a condição de módulo fornece o ganho no ponto escolhido do LGR. A leitura conjunta do amortecimento e do erro estacionário permite verificar as duas exigências da Q3a.

## Questão 4 — Controle de velocidade do portão

![Figura 69. Velocidade final na coroa em rpm, tempo de acomodação em segundos e tensão máxima em volts.](figs/q4_command_window.png){width=16.2cm}

A rotação final na coroa verifica o rastreamento de 25 rpm (Figura 69). O tempo de acomodação permite confrontar o ensaio com o limite de 4 s.
