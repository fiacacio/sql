-- Consulta simplificada para calcular o valor necessário para atingir 10% de MC
-- nas rotas MOCOCA, RIBEIRÃO e FRANCA

WITH dados_base AS (
    -- Obter dados básicos das rotas específicas
    SELECT 
        CASE 
            WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%MOCOCA%SP%') then 'MOCOCA'
            WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%RIBEIRÃO%SP%') then 'RIBEIRÃO'
            WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%FRANCA%SP%') then 'FRANCA'
        END AS rota,
        
        -- Valores do período atual
        CASE WHEN pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE) THEN pd.VALOR_TOTAL ELSE 0 END AS valor_atual,
        
        -- Valores do período anterior para comparação
        CASE WHEN pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) 
                  AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')) 
             THEN pd.VALOR_TOTAL ELSE 0 END AS valor_anterior
             
    FROM pedidos pd
    JOIN enderecos e ON pd.ENDERECO_ID = e.ID
    WHERE 1 = 1
      AND coalesce(pd.FG_BONIFICACAO,'N') = 'N'
      AND (
        -- Período atual
        (pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE))
        OR
        -- Período anterior
        (pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) 
         AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')))
      )
),

totais_por_rota AS (
    SELECT 
        rota,
        ROUND(SUM(valor_atual), 2) AS total_rota_atual,
        ROUND(SUM(valor_anterior), 2) AS total_rota_anterior
    FROM dados_base
    WHERE rota IS NOT NULL
    GROUP BY rota
),

total_empresa AS (
    SELECT 
        ROUND(SUM(valor_atual), 2) AS total_empresa_atual,
        ROUND(SUM(valor_anterior), 2) AS total_empresa_anterior
    FROM dados_base
    WHERE rota IS NOT NULL
),

calculo_mc AS (
    SELECT 
        tr.rota,
        tr.total_rota_atual,
        tr.total_rota_anterior,
        te.total_empresa_atual,
        te.total_empresa_anterior,
        
        -- MC atual (em percentual)
        ROUND((tr.total_rota_atual / te.total_empresa_atual) * 100, 3) AS mc_atual_percent,
        
        -- MC anterior (em percentual)
        ROUND((tr.total_rota_anterior / te.total_empresa_anterior) * 100, 3) AS mc_anterior_percent,
        
        -- Variação em pontos percentuais
        ROUND(
            (tr.total_rota_atual / te.total_empresa_atual) * 100 - 
            (tr.total_rota_anterior / te.total_empresa_anterior) * 100, 
            3
        ) AS variacao_pp,
        
        -- Valor necessário para atingir 10% de MC
        ROUND((10 * te.total_empresa_atual) / 100, 2) AS valor_necessario_10_percent,
        
        -- Diferença entre valor necessário e valor atual
        ROUND((10 * te.total_empresa_atual) / 100 - tr.total_rota_atual, 2) AS diferenca_necessaria,
        
        -- Percentual de crescimento necessário
        CASE 
            WHEN tr.total_rota_atual > 0 THEN 
                ROUND(((10 * te.total_empresa_atual) / 100 - tr.total_rota_atual) / tr.total_rota_atual * 100, 2)
            ELSE 0 
        END AS percentual_crescimento_necessario
        
    FROM totais_por_rota tr
    CROSS JOIN total_empresa te
)

-- Resultado final
SELECT 
    rota AS "Rota",
    total_rota_atual AS "Valor Atual da Rota",
    total_rota_anterior AS "Valor Anterior da Rota",
    total_empresa_atual AS "Total Empresa Atual",
    total_empresa_anterior AS "Total Empresa Anterior",
    
    mc_atual_percent AS "MC Atual (%)",
    mc_anterior_percent AS "MC Anterior (%)",
    variacao_pp AS "Variação (p.p.)",
    
    valor_necessario_10_percent AS "Valor Necessário para 10% MC",
    diferenca_necessaria AS "Diferença Necessária",
    percentual_crescimento_necessario AS "% Crescimento Necessário",
    
    -- Status do objetivo
    CASE 
        WHEN mc_atual_percent >= 10 THEN 'OBJETIVO ATINGIDO'
        WHEN mc_atual_percent >= 8 THEN 'PRÓXIMO DO OBJETIVO'
        WHEN mc_atual_percent >= 5 THEN 'DISTANTE DO OBJETIVO'
        ELSE 'MUITO DISTANTE DO OBJETIVO'
    END AS status_objetivo
    
FROM calculo_mc
ORDER BY 
    CASE rota 
        WHEN 'MOCOCA' THEN 1
        WHEN 'RIBEIRÃO' THEN 2  
        WHEN 'FRANCA' THEN 3
    END;