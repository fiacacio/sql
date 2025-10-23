-- Consulta integrada para calcular o valor necessário para atingir 10% de MC
-- Esta consulta adiciona os cálculos necessários à consulta original

SELECT
    x.*,
    -- Cálculos para atingir 10% de MC
    ROUND((10 * x.total_empresa) / 100, 2) AS valor_necessario_10_percent,
    ROUND((10 * x.total_empresa) / 100 - x.total_rota, 2) AS diferenca_necessaria,
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) / x.total_rota * 100, 2)
        ELSE 0 
    END AS percentual_crescimento_necessario,
    
    -- Status do objetivo
    CASE 
        WHEN (x.total_rota / x.total_empresa) * 100 >= 10 THEN 'OBJETIVO ATINGIDO'
        WHEN (x.total_rota / x.total_empresa) * 100 >= 8 THEN 'PRÓXIMO DO OBJETIVO'
        WHEN (x.total_rota / x.total_empresa) * 100 >= 5 THEN 'DISTANTE DO OBJETIVO'
        ELSE 'MUITO DISTANTE DO OBJETIVO'
    END AS status_objetivo

FROM (
    -- Aqui você cola toda a sua consulta original
    -- Por exemplo:
    SELECT
        x.*,
        SUM(x.repr_vd_pct) OVER (PARTITION BY x.grupo_mc) AS REPR_VD,
        SUM(x.variacao_pp) OVER (PARTITION BY x.grupo_mc) AS MC
    FROM (
        -- Sua consulta original completa aqui
        -- ... (cole toda a consulta do arquivo rotas aqui)
    ) x
    WHERE x.rota IN ('MOCOCA', 'RIBEIRÃO', 'FRANCA')
) x

ORDER BY 
    CASE x.rota 
        WHEN 'MOCOCA' THEN 1
        WHEN 'RIBEIRÃO' THEN 2  
        WHEN 'FRANCA' THEN 3
    END;