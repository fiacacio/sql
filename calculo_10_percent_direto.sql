-- Consulta direta para calcular o valor necessário para atingir 10% de MC
-- Baseada na consulta original, mas focando apenas no cálculo do valor necessário

SELECT 
    x.rota,
    x.total_rota AS valor_atual_rota,
    x.total_empresa AS total_empresa_atual,
    
    -- MC atual em percentual
    ROUND((x.total_rota / x.total_empresa) * 100, 3) AS mc_atual_percent,
    
    -- Valor necessário para atingir exatamente 10% de MC
    ROUND((10 * x.total_empresa) / 100, 2) AS valor_necessario_10_percent,
    
    -- Diferença que precisa ser alcançada
    ROUND((10 * x.total_empresa) / 100 - x.total_rota, 2) AS diferenca_necessaria,
    
    -- Percentual de crescimento necessário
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
    -- Aqui você pode usar a consulta original completa, mas filtrando apenas as rotas desejadas
    -- Por simplicidade, vou mostrar a estrutura básica
    SELECT
        x.rota,
        x.total_rota,
        x.total_empresa
    FROM (
        -- Sua consulta original aqui, mas com WHERE para filtrar apenas as rotas específicas
        SELECT 
            x.rota,
            x.total_rota,
            x.total_empresa
        FROM (
            -- Consulte a consulta original completa aqui
            -- Por brevidade, estou mostrando apenas a estrutura
            SELECT 
                'MOCOCA' AS rota,
                100000 AS total_rota,  -- Exemplo de valor
                1000000 AS total_empresa  -- Exemplo de valor
            FROM dual
            UNION ALL
            SELECT 
                'RIBEIRÃO' AS rota,
                150000 AS total_rota,  -- Exemplo de valor
                1000000 AS total_empresa  -- Exemplo de valor
            FROM dual
            UNION ALL
            SELECT 
                'FRANCA' AS rota,
                80000 AS total_rota,  -- Exemplo de valor
                1000000 AS total_empresa  -- Exemplo de valor
            FROM dual
        ) x
    ) x
    WHERE x.rota IN ('MOCOCA', 'RIBEIRÃO', 'FRANCA')
) x

ORDER BY 
    CASE x.rota 
        WHEN 'MOCOCA' THEN 1
        WHEN 'RIBEIRÃO' THEN 2  
        WHEN 'FRANCA' THEN 3
    END;