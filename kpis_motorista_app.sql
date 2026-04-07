-- ============================================================================
-- KPIs MENSAIS - MOTORISTA DE APP
-- ============================================================================

-- 1. RECEITA E CORRIDAS POR MÊS
SELECT 
    DATE_TRUNC('MONTH', DATA) AS MES,
    SUM(NR_VIAGENS) AS TOTAL_CORRIDAS,
    SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
    SUM(GANHOS_DO_DIA - CUSTO_COMBUSTIVEL) AS RECEITA_LIQUIDA,
    SUM(CUSTO_COMBUSTIVEL) AS TOTAL_CUSTO_COMBUSTIVEL,
    AVG(TICKET_MEDIO_CORRIDA) AS TICKET_MEDIO,
    AVG(GANHOS_POR_HORA) AS GANHO_MEDIO_POR_HORA,
    AVG(GANHO_POR_KM) AS GANHO_MEDIO_POR_KM
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DATE_TRUNC('MONTH', DATA)
ORDER BY MES;

-- 2. PERFORMANCE OPERACIONAL POR MÊS
SELECT 
    DATE_TRUNC('MONTH', DATA) AS MES,
    SUM(KM_PERCORRIDO) AS KM_TOTAL,
    SUM(TEMPO_EM_DECIMAL) AS HORAS_TOTAL,
    AVG(KM_PERCORRIDO) AS KM_MEDIO_POR_DIA,
    AVG(TEMPO_EM_DECIMAL) AS TEMPO_MEDIO_POR_DIA,
    AVG(AUTONOMIA_KM_L) AS AUTONOMIA_MEDIA,
    AVG(GANHO_POR_KM) AS RECEITA_POR_KM,
    AVG(GANHOS_POR_HORA) AS RECEITA_POR_HORA
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DATE_TRUNC('MONTH', DATA)
ORDER BY MES;

-- 3. ANÁLISE POR DIA DA SEMANA (DENTRO DE CADA MÊS)
SELECT 
    DATE_TRUNC('MONTH', DATA) AS MES,
    DAYNAME(DATA) AS DIA_SEMANA,
    COUNT(*) AS DIAS_TRABALHADOS,
    SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
    AVG(GANHOS_DO_DIA) AS GANHO_MEDIO_DIA,
    AVG(NR_VIAGENS) AS MEDIA_VIAGENS,
    AVG(KM_PERCORRIDO) AS KM_MEDIO
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DATE_TRUNC('MONTH', DATA), DAYNAME(DATA), DAYOFWEEK(DATA)
ORDER BY MES, DAYOFWEEK(DATA);

-- 4. RESUMO MENSAL SIMPLIFICADO
SELECT 
    DATE_TRUNC('MONTH', DATA) AS MES,
    COUNT(*) AS DIAS_TRABALHADOS,
    SUM(NR_VIAGENS) AS TOTAL_VIAGENS,
    SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
    SUM(GANHOS_DO_DIA - CUSTO_COMBUSTIVEL) AS RECEITA_LIQUIDA,
    AVG(TICKET_MEDIO_CORRIDA) AS TICKET_MEDIO,
    SUM(KM_PERCORRIDO) AS KM_TOTAL
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DATE_TRUNC('MONTH', DATA)
ORDER BY MES;

-- 5. CRESCIMENTO MÊS A MÊS (MoM Growth)
WITH metricas_mensais AS (
    SELECT 
        DATE_TRUNC('MONTH', DATA) AS MES,
        SUM(NR_VIAGENS) AS TOTAL_VIAGENS,
        SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
        SUM(KM_PERCORRIDO) AS KM_TOTAL
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY DATE_TRUNC('MONTH', DATA)
)
SELECT 
    MES,
    TOTAL_VIAGENS,
    RECEITA_BRUTA,
    KM_TOTAL,
    LAG(TOTAL_VIAGENS) OVER (ORDER BY MES) AS VIAGENS_MES_ANTERIOR,
    ROUND(((TOTAL_VIAGENS - LAG(TOTAL_VIAGENS) OVER (ORDER BY MES)) / 
     NULLIF(LAG(TOTAL_VIAGENS) OVER (ORDER BY MES), 0) * 100), 2) AS CRESCIMENTO_VIAGENS_PERC,
    LAG(RECEITA_BRUTA) OVER (ORDER BY MES) AS RECEITA_MES_ANTERIOR,
    ROUND(((RECEITA_BRUTA - LAG(RECEITA_BRUTA) OVER (ORDER BY MES)) / 
     NULLIF(LAG(RECEITA_BRUTA) OVER (ORDER BY MES), 0) * 100), 2) AS CRESCIMENTO_RECEITA_PERC
FROM metricas_mensais
ORDER BY MES;

-- 6. RANKING DE MESES - MELHORES E PIORES
SELECT 
    DATE_TRUNC('MONTH', DATA) AS MES,
    SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
    SUM(NR_VIAGENS) AS TOTAL_VIAGENS,
    SUM(KM_PERCORRIDO) AS KM_TOTAL,
    RANK() OVER (ORDER BY SUM(GANHOS_DO_DIA) DESC) AS RANKING_RECEITA,
    RANK() OVER (ORDER BY SUM(NR_VIAGENS) DESC) AS RANKING_VIAGENS,
    ROUND(RATIO_TO_REPORT(SUM(GANHOS_DO_DIA)) OVER () * 100, 2) AS PERC_RECEITA_TOTAL
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DATE_TRUNC('MONTH', DATA)
ORDER BY RECEITA_BRUTA DESC;

-- 7. ANÁLISE DE EFICIÊNCIA - DIAS COM MAIS KM vs MENOS KM
WITH quartis AS (
    SELECT 
        DATE_TRUNC('MONTH', DATA) AS MES,
        KM_PERCORRIDO,
        GANHOS_DO_DIA,
        NTILE(4) OVER (
            PARTITION BY DATE_TRUNC('MONTH', DATA)
            ORDER BY KM_PERCORRIDO
        ) AS QUARTIL_KM
    FROM UBER.PUBLIC.PROJETO_UBER
)
SELECT 
    MES,
    QUARTIL_KM,
    COUNT(*) AS TOTAL_DIAS,
    ROUND(AVG(KM_PERCORRIDO), 2) AS KM_MEDIO,
    ROUND(AVG(GANHOS_DO_DIA), 2) AS GANHO_MEDIO,
    ROUND(SUM(GANHOS_DO_DIA), 2) AS GANHO_TOTAL,
    ROUND(AVG(GANHOS_DO_DIA / NULLIF(KM_PERCORRIDO, 0)), 2) AS GANHO_POR_KM
FROM quartis
GROUP BY MES, QUARTIL_KM
ORDER BY MES, QUARTIL_KM;

-- 8. DASHBOARD EXECUTIVO - VISÃO CONSOLIDADA MENSAL
WITH metricas_base AS (
    SELECT 
        DATE_TRUNC('MONTH', DATA) AS MES,
        SUM(NR_VIAGENS) AS TOTAL_VIAGENS,
        COUNT(*) AS DIAS_TRABALHADOS,
        SUM(GANHOS_DO_DIA) AS RECEITA_BRUTA,
        SUM(GANHOS_DO_DIA - CUSTO_COMBUSTIVEL) AS RECEITA_LIQUIDA,
        SUM(CUSTO_COMBUSTIVEL) AS TOTAL_CUSTO_COMBUSTIVEL,
        SUM(KM_PERCORRIDO) AS KM_TOTAL,
        SUM(TEMPO_EM_DECIMAL) AS HORAS_TOTAL,
        AVG(TICKET_MEDIO_CORRIDA) AS TICKET_MEDIO
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY DATE_TRUNC('MONTH', DATA)
)
SELECT 
    TO_CHAR(MES, 'YYYY-MM') AS MES,
    TO_CHAR(MES, 'Month YYYY') AS MES_DESCRITIVO,
    TOTAL_VIAGENS,
    DIAS_TRABALHADOS,
    ROUND(TOTAL_VIAGENS / NULLIF(DIAS_TRABALHADOS, 0), 2) AS VIAGENS_POR_DIA,
    ROUND(RECEITA_BRUTA, 2) AS RECEITA_BRUTA,
    ROUND(RECEITA_LIQUIDA, 2) AS RECEITA_LIQUIDA,
    ROUND(TOTAL_CUSTO_COMBUSTIVEL, 2) AS CUSTO_COMBUSTIVEL,
    ROUND(TOTAL_CUSTO_COMBUSTIVEL / NULLIF(RECEITA_BRUTA, 0) * 100, 2) AS PERC_CUSTO_COMBUSTIVEL,
    ROUND(TICKET_MEDIO, 2) AS TICKET_MEDIO,
    ROUND(KM_TOTAL, 2) AS KM_RODADOS,
    ROUND(HORAS_TOTAL, 2) AS HORAS_TRABALHADAS,
    ROUND(RECEITA_LIQUIDA / NULLIF(DIAS_TRABALHADOS, 0), 2) AS RECEITA_DIA,
    ROUND(RECEITA_LIQUIDA / NULLIF(HORAS_TOTAL, 0), 2) AS RECEITA_HORA,
    ROUND(RECEITA_LIQUIDA / NULLIF(KM_TOTAL, 0), 2) AS RECEITA_KM
FROM metricas_base
ORDER BY MES DESC;

-- ============================================================================
-- QUERIES DE INSIGHTS ACIONÁVEIS
-- ============================================================================

-- INSIGHT 1: Top 3 vs Bottom 3 meses
WITH ranking_meses AS (
    SELECT 
        DATE_TRUNC('MONTH', DATA) AS mes,
        SUM(NR_VIAGENS) AS corridas,
        SUM(GANHOS_DO_DIA) AS receita,
        AVG(TICKET_MEDIO_CORRIDA) AS ticket_medio,
        SUM(KM_PERCORRIDO) / NULLIF(SUM(NR_VIAGENS), 0) AS km_medio,
        COUNT(DISTINCT DATA) AS dias_trabalhados,
        SUM(GANHOS_DO_DIA) / NULLIF(COUNT(DISTINCT DATA), 0) AS receita_por_dia,
        SUM(NR_VIAGENS) / NULLIF(COUNT(DISTINCT DATA), 0) AS corridas_por_dia
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY DATE_TRUNC('MONTH', DATA)
),
top_3_meses AS (
    SELECT * FROM ranking_meses ORDER BY receita DESC LIMIT 3
),
bottom_3_meses AS (
    SELECT * FROM ranking_meses ORDER BY receita ASC LIMIT 3
)
SELECT 
    'TOP 3' AS categoria,
    mes,
    receita,
    corridas,
    dias_trabalhados,
    corridas_por_dia,
    receita_por_dia,
    ticket_medio,
    km_medio
FROM top_3_meses
UNION ALL
SELECT 
    'BOTTOM 3' AS categoria,
    mes,
    receita,
    corridas,
    dias_trabalhados,
    corridas_por_dia,
    receita_por_dia,
    ticket_medio,
    km_medio
FROM bottom_3_meses
ORDER BY categoria DESC, receita DESC;

-- INSIGHT 2: Sweet Spot de Distância
WITH faixas_distancia AS (
    SELECT 
        CASE 
            WHEN KM_PERCORRIDO / NULLIF(NR_VIAGENS, 0) < 5 THEN '1. Curta (<5km)'
            WHEN KM_PERCORRIDO / NULLIF(NR_VIAGENS, 0) BETWEEN 5 AND 10 THEN '2. Média (5-10km)'
            WHEN KM_PERCORRIDO / NULLIF(NR_VIAGENS, 0) BETWEEN 10 AND 20 THEN '3. Longa (10-20km)'
            ELSE '4. Muito Longa (>20km)'
        END AS faixa,
        SUM(NR_VIAGENS) AS total_corridas,
        AVG(GANHOS_DO_DIA / NULLIF(NR_VIAGENS, 0)) AS valor_medio,
        AVG(KM_PERCORRIDO / NULLIF(NR_VIAGENS, 0)) AS km_medio,
        AVG(TEMPO_EM_DECIMAL * 60 / NULLIF(NR_VIAGENS, 0)) AS tempo_medio_min,
        AVG(GANHO_POR_KM) AS receita_por_km,
        AVG(GANHOS_POR_HORA) AS receita_por_hora,
        SUM(GANHOS_DO_DIA) AS receita_total
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY faixa
)
SELECT 
    faixa,
    total_corridas,
    ROUND(valor_medio, 2) AS valor_medio,
    ROUND(km_medio, 2) AS km_medio,
    ROUND(tempo_medio_min, 1) AS tempo_medio_min,
    ROUND(receita_por_km, 2) AS receita_por_km,
    ROUND(receita_por_hora, 2) AS receita_por_hora,
    ROUND(receita_total, 2) AS receita_total,
    ROUND(receita_total / SUM(receita_total) OVER () * 100, 1) AS perc_receita
FROM faixas_distancia
ORDER BY faixa;

-- INSIGHT 3: Performance por Dia da Semana
SELECT 
    DAYNAME(DATA) AS dia_semana,
    DAYOFWEEK(DATA) AS dia_num,
    COUNT(*) AS dias_trabalhados,
    SUM(NR_VIAGENS) AS corridas,
    ROUND(SUM(GANHOS_DO_DIA), 2) AS receita_total,
    ROUND(AVG(GANHOS_DO_DIA), 2) AS receita_media_dia,
    ROUND(AVG(GANHOS_POR_HORA), 2) AS ganho_por_hora_medio,
    ROUND(AVG(TICKET_MEDIO_CORRIDA), 2) AS ticket_medio,
    RANK() OVER (ORDER BY AVG(GANHOS_POR_HORA) DESC) AS ranking_eficiencia
FROM UBER.PUBLIC.PROJETO_UBER
GROUP BY DAYNAME(DATA), DAYOFWEEK(DATA)
ORDER BY AVG(GANHOS_POR_HORA) DESC;

-- INSIGHT 4: Custo de Oportunidade
WITH performance_diaria AS (
    SELECT 
        DATA,
        DAYNAME(DATA) AS dia_semana,
        NR_VIAGENS AS corridas,
        GANHOS_DO_DIA AS receita,
        KM_PERCORRIDO AS km_rodados,
        TEMPO_EM_DECIMAL AS horas_trabalhadas
    FROM UBER.PUBLIC.PROJETO_UBER
),
media_geral AS (
    SELECT 
        AVG(receita) AS receita_media,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY receita) AS percentil_25
    FROM performance_diaria
)
SELECT 
    p.DATA,
    p.dia_semana,
    p.corridas,
    ROUND(p.receita, 2) AS receita,
    ROUND(p.km_rodados, 2) AS km_rodados,
    ROUND(p.horas_trabalhadas, 1) AS horas_trabalhadas,
    ROUND(m.receita_media, 2) AS receita_media_dia,
    ROUND(p.receita - m.receita_media, 2) AS diferenca_media,
    CASE 
        WHEN p.receita < m.percentil_25 THEN 'Abaixo do esperado'
        WHEN p.receita >= m.receita_media THEN 'Acima da media'
        ELSE 'Medio'
    END AS performance
FROM performance_diaria p
CROSS JOIN media_geral m
WHERE p.receita < m.percentil_25
ORDER BY p.receita ASC
LIMIT 20;

-- INSIGHT 5: Volatilidade e Risco Financeiro
WITH metricas_mensais AS (
    SELECT DATE_TRUNC('MONTH', DATA) AS mes, SUM(GANHOS_DO_DIA) AS receita
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY DATE_TRUNC('MONTH', DATA)
),
estatisticas AS (
    SELECT 
        AVG(receita) AS media_mensal,
        STDDEV(receita) AS desvio_padrao,
        MIN(receita) AS min_receita,
        MAX(receita) AS max_receita,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY receita) AS mediana
    FROM metricas_mensais
)
SELECT 
    ROUND(media_mensal, 2) AS receita_media_mensal,
    ROUND(desvio_padrao, 2) AS desvio_padrao,
    ROUND(desvio_padrao / NULLIF(media_mensal, 0) * 100, 1) AS coef_variacao_perc,
    ROUND(min_receita, 2) AS pior_mes,
    ROUND(max_receita, 2) AS melhor_mes,
    ROUND(max_receita - min_receita, 2) AS amplitude,
    ROUND((max_receita - min_receita) / NULLIF(media_mensal, 0) * 100, 1) AS amplitude_perc,
    CASE 
        WHEN (desvio_padrao / NULLIF(media_mensal, 0) * 100) > 30 THEN 'ALTO RISCO - Receita muito instavel'
        WHEN (desvio_padrao / NULLIF(media_mensal, 0) * 100) > 15 THEN 'MEDIO RISCO - Alguma variacao'
        ELSE 'BAIXO RISCO - Receita estavel'
    END AS nivel_risco
FROM estatisticas;

-- INSIGHT 6: Simulação What-If
WITH cenario_atual AS (
    SELECT 
        SUM(NR_VIAGENS) AS total_corridas,
        SUM(GANHOS_DO_DIA) AS receita_total,
        AVG(TICKET_MEDIO_CORRIDA) AS ticket_medio,
        COUNT(DISTINCT DATA) AS dias_trabalhados,
        SUM(TEMPO_EM_DECIMAL) AS horas_totais
    FROM UBER.PUBLIC.PROJETO_UBER
)
SELECT 
    'Cenario Atual' AS cenario,
    ROUND(receita_total, 2) AS receita_anual,
    ROUND(receita_total / 12, 2) AS receita_mensal,
    total_corridas,
    ROUND(ticket_medio, 2) AS ticket_medio,
    dias_trabalhados
FROM cenario_atual
UNION ALL
SELECT 
    'Se aumentar ticket medio em 10%',
    ROUND(receita_total * 1.10, 2),
    ROUND(receita_total * 1.10 / 12, 2),
    total_corridas,
    ROUND(ticket_medio * 1.10, 2),
    dias_trabalhados
FROM cenario_atual
UNION ALL
SELECT 
    'Se fazer +20% de corridas/mes',
    ROUND(receita_total * 1.20, 2),
    ROUND(receita_total * 1.20 / 12, 2),
    ROUND(total_corridas * 1.20),
    ROUND(ticket_medio, 2),
    dias_trabalhados
FROM cenario_atual
UNION ALL
SELECT 
    'Se trabalhar +1 dia/semana',
    ROUND(receita_total * (365.0 / dias_trabalhados), 2),
    ROUND(receita_total * (365.0 / dias_trabalhados) / 12, 2),
    ROUND(total_corridas * (365.0 / dias_trabalhados)),
    ROUND(ticket_medio, 2),
    365
FROM cenario_atual;

-- INSIGHT 7: Pareto (80/20)
WITH receita_por_dia_semana AS (
    SELECT DAYNAME(DATA) AS dia_semana, SUM(GANHOS_DO_DIA) AS receita
    FROM UBER.PUBLIC.PROJETO_UBER
    GROUP BY DAYNAME(DATA)
)
SELECT 
    dia_semana,
    ROUND(receita, 2) AS receita,
    ROUND(receita / SUM(receita) OVER () * 100, 1) AS perc_receita,
    ROUND(SUM(receita) OVER (ORDER BY receita DESC) / SUM(receita) OVER () * 100, 1) AS perc_acumulado,
    CASE 
        WHEN SUM(receita) OVER (ORDER BY receita DESC) / SUM(receita) OVER () <= 0.80 THEN 'Top 80%'
        ELSE 'Bottom 20%'
    END AS categoria_pareto
FROM receita_por_dia_semana
ORDER BY receita DESC;
