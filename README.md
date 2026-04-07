# Projeto Uber - KPIs Mensais (Motorista de App)

Este repositório contém queries SQL para análise de performance operacional e financeira de um motorista de aplicativo.

## Conteúdo

- `kpis_motorista_app.sql`: consultas completas para:
  - KPIs mensais
  - crescimento mês a mês
  - ranking de meses
  - eficiência por quartil
  - dashboard executivo
  - insights acionáveis (Pareto, risco, simulações what-if)

## Observação de segurança

Uma instrução sensível de alteração de senha (`ALTER USER ... SET PASSWORD`) **não** foi incluída no arquivo versionado.
Nunca publique credenciais em repositórios Git.

## Como usar

1. Abra seu client SQL (ex.: Snowflake Worksheets).
2. Execute o script `kpis_motorista_app.sql`.
3. Ajuste banco/schema/tabela se necessário (atualmente: `UBER.PUBLIC.PROJETO_UBER`).

## Publicar no GitHub

```bash
git init
git add .
git commit -m "feat: adiciona projeto de KPIs mensais para motorista de app"
git branch -M main
git remote add origin https://github.com/<seu-usuario>/<seu-repo>.git
git push -u origin main
```
