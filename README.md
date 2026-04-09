# Análise de KPIs — Motorista de Aplicativo 2024

Análise completa de performance operacional e financeira de um motorista de aplicativo ao longo de 2024 — 3.823 corridas, 273 dias trabalhados e R$ 47.441 em receita bruta, processados no Snowflake e documentados em relatório analítico.

## Contexto

Dados de corridas existem no app, mas não respondem perguntas como: qual dia da semana tem melhor retorno por hora? Qual faixa de distância é mais eficiente? Quanto a sazonalidade impacta a receita?

Este projeto estrutura esses dados no Snowflake e constrói uma camada analítica com 12 módulos de análise para responder exatamente essas perguntas.

## Resultados em Destaque

| Indicador | Resultado |
|-----------|-----------|
| Receita bruta total | R$ 47.441 |
| Receita líquida (após combustível) | R$ 32.926 |
| Custo de combustível | R$ 14.514 (30,6% da receita bruta) |
| Ticket médio | R$ 12,54 |
| KM total rodado | 29.793 km |
| Melhor dia da semana (R$/hora) | Domingo — R$ 42,71/h |
| Sweet spot de distância | 5–10 km (94,6% da receita) |
| Mês mais forte | Outubro — R$ 5.070 |

## Módulos de Análise (kpis_motorista_app.sql)

| # | Módulo | Descrição |
|---|--------|-----------|
| 01 | Dashboard executivo mensal | KPIs completos mês a mês |
| 02 | Performance operacional | KM, horas e eficiência por mês |
| 03 | Ranking de meses | Sazonalidade identificada |
| 04 | Crescimento MoM | Variação percentual de receita e corridas |
| 05 | Performance por dia da semana | Eficiência e ganho por hora |
| 06 | Top 3 vs Bottom 3 meses | Padrões dos melhores e piores meses |
| 07 | Sweet spot de distância | Melhor relação valor × km percorrido |
| 08 | Análise de Pareto (80/20) | Quais dias geram 80% da receita |
| 09 | Volatilidade e risco financeiro | Estabilidade da receita mensal |
| 10 | Simulação What-If | Potencial de melhoria de receita |
| 11 | Dias abaixo do esperado | Custo de oportunidade — piores dias |
| 12 | Conclusões e recomendações | Síntese analítica e ações acionáveis |

## Principais Achados

- **Domingo é o dia mais lucrativo** — R$ 42,71/hora, mas foi trabalhado apenas 17 vezes no ano. Priorizar domingos e sábados gera ~30% mais receita por hora que segundas-feiras.
- **5–10 km é o sweet spot** — corridas nessa faixa respondem por 94,6% da receita. Corridas longas têm o pior R$/km e consomem mais combustível.
- **Volume é a principal alavanca** — trabalhar +1 dia por semana projetaria a receita para R$ 63.428/ano (+33,7%).
- **Sazonalidade clara** — Set–Out respondem por 20,8% da receita anual. Jul e Jan juntos somam apenas 9,4%.
- **Dezembro surpreende** — menor volume de corridas, maior ticket médio do ano (R$ 14,65) e maior R$/hora (R$ 40,05).

## Relatório Completo

O relatório analítico com todos os módulos, tabelas e conclusões está disponível em:

- [`relatorio_motorista_uber.pdf`](relatorio_motorista_uber.pdf)
- [`relatorio_motorista_uber.html`](relatorio_motorista_uber.html)

## Como Usar

1. Abra o Snowflake Worksheets (ou outro client SQL compatível).
2. Execute o script `kpis_motorista_app.sql`.
3. Ajuste banco, schema e tabela se necessário — atualmente configurado para `UBER.PUBLIC.PROJETO_UBER`.

## Segurança

Credenciais e instruções de alteração de senha não estão versionadas neste repositório. Nunca publique credenciais em repositórios Git.

## Tecnologias

- **Snowflake** — Data Warehouse e processamento das queries
- **SQL** — modelagem analítica e KPIs
