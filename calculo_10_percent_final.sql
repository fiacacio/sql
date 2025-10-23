-- SOLUÇÃO FINAL: Cálculo do valor necessário para atingir 10% de MC
-- nas rotas MOCOCA, RIBEIRÃO e FRANCA
-- 
-- Esta consulta adiciona as colunas necessárias à sua consulta original

SELECT
    x.*,
    -- CÁLCULOS PARA ATINGIR 10% DE MC:
    
    -- 1. Valor necessário para atingir exatamente 10% de MC
    ROUND((10 * x.total_empresa) / 100, 2) AS valor_necessario_10_percent,
    
    -- 2. Diferença entre o valor necessário e o valor atual da rota
    ROUND((10 * x.total_empresa) / 100 - x.total_rota, 2) AS diferenca_necessaria,
    
    -- 3. Percentual de crescimento necessário para atingir 10% de MC
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) / x.total_rota * 100, 2)
        ELSE 0 
    END AS percentual_crescimento_necessario,
    
    -- 4. MC atual em percentual (para comparação)
    ROUND((x.total_rota / x.total_empresa) * 100, 3) AS mc_atual_percent,
    
    -- 5. Status do objetivo
    CASE 
        WHEN (x.total_rota / x.total_empresa) * 100 >= 10 THEN 'OBJETIVO ATINGIDO'
        WHEN (x.total_rota / x.total_empresa) * 100 >= 8 THEN 'PRÓXIMO DO OBJETIVO'
        WHEN (x.total_rota / x.total_empresa) * 100 >= 5 THEN 'DISTANTE DO OBJETIVO'
        ELSE 'MUITO DISTANTE DO OBJETIVO'
    END AS status_objetivo,
    
    -- 6. Valores adicionais necessários por canal (distribuídos proporcionalmente)
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) * (x.visita_mes_atual / x.total_rota), 2)
        ELSE 0 
    END AS visita_adicional_necessaria,
    
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) * (x.televendas_mes_atual / x.total_rota), 2)
        ELSE 0 
    END AS televendas_adicional_necessaria,
    
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) * (x.site_mes_atual / x.total_rota), 2)
        ELSE 0 
    END AS site_adicional_necessario,
    
    CASE 
        WHEN x.total_rota > 0 THEN 
            ROUND(((10 * x.total_empresa) / 100 - x.total_rota) * (x.app_mes_atual / x.total_rota), 2)
        ELSE 0 
    END AS app_adicional_necessario

FROM (
    -- SUA CONSULTA ORIGINAL AQUI (cole todo o conteúdo do arquivo rotas)
    -- Substitua este comentário pela sua consulta original completa
    SELECT
        x.*,
        SUM(x.repr_vd_pct) OVER (PARTITION BY x.grupo_mc) AS REPR_VD,
        SUM(x.variacao_pp) OVER (PARTITION BY x.grupo_mc) AS MC
    FROM (
        -- ... sua consulta original completa aqui ...
        -- (cole todo o conteúdo do arquivo /workspace/rotas aqui)
    ) x
    WHERE x.rota IN ('MOCOCA', 'RIBEIRÃO', 'FRANCA')
) x

ORDER BY 
    CASE x.rota 
        WHEN 'MOCOCA' THEN 1
        WHEN 'RIBEIRÃO' THEN 2  
        WHEN 'FRANCA' THEN 3
    END;

-- INSTRUÇÕES DE USO:
-- 1. Copie todo o conteúdo do arquivo /workspace/rotas
-- 2. Cole no lugar do comentário "-- ... sua consulta original completa aqui ..."
-- 3. Execute a consulta
-- 
-- RESULTADO: Você terá todas as colunas originais mais as novas colunas que mostram:
-- - O valor necessário para atingir 10% de MC
-- - A diferença que precisa ser alcançada
-- - O percentual de crescimento necessário
-- - O status atual em relação ao objetivo
-- - Os valores adicionais necessários por canal