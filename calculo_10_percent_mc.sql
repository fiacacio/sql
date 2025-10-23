-- Consulta para calcular o valor necessário para atingir 10% de MC nas rotas MOCOCA, RIBEIRÃO e FRANCA
-- Baseado na consulta original, mas focando no cálculo do valor necessário para atingir 10% de MC

WITH dados_rotas AS (
    -- Subconsulta baseada na consulta original para obter os dados das rotas
    SELECT
        x.*,
        SUM(x.repr_vd_pct) OVER (PARTITION BY x.grupo_mc) AS REPR_VD,
        SUM(x.variacao_pp) OVER (PARTITION BY x.grupo_mc) AS MC
    FROM (
        SELECT
            x.*,
            -- VALORES PARA O MAPA DE CALOR:
            variacao_pp AS mc_liquida_pct,        -- M.C. Líq. (%)
            perc_total_empresa AS repr_vd_pct     -- Repr. VD. (%)
        FROM (
            SELECT
                x.*,
                -- Percentuais de cada canal sobre o total da empresa
                CASE 
                  WHEN x.total_empresa IS NULL OR x.total_empresa = 0 THEN 0
                  ELSE CASE 
                         WHEN (x.total_visita_mes_atual / NULLIF(x.total_empresa,0) * 100) < 1 
                           AND (x.total_visita_mes_atual / NULLIF(x.total_empresa,0) * 100) > 0 
                         THEN ROUND((x.total_visita_mes_atual / NULLIF(x.total_empresa,0) * 100), 3)
                         ELSE ROUND((x.total_visita_mes_atual / NULLIF(x.total_empresa,0) * 100), 2)
                       END
                END AS pct_visita_empresa,

                CASE 
                  WHEN x.total_empresa IS NULL OR x.total_empresa = 0 THEN 0
                  ELSE CASE 
                         WHEN (x.total_televendas_mes_atual / NULLIF(x.total_empresa,0) * 100) < 1 
                           AND (x.total_televendas_mes_atual / NULLIF(x.total_empresa,0) * 100) > 0 
                         THEN ROUND((x.total_televendas_mes_atual / NULLIF(x.total_empresa,0) * 100), 3)
                         ELSE ROUND((x.total_televendas_mes_atual / NULLIF(x.total_empresa,0) * 100), 2)
                       END
                END AS pct_televendas_empresa,

                CASE 
                  WHEN x.total_empresa IS NULL OR x.total_empresa = 0 THEN 0
                  ELSE CASE 
                         WHEN (x.total_site_mes_atual / NULLIF(x.total_empresa,0) * 100) < 1 
                           AND (x.total_site_mes_atual / NULLIF(x.total_empresa,0) * 100) > 0 
                         THEN ROUND((x.total_site_mes_atual / NULLIF(x.total_empresa,0) * 100), 3)
                         ELSE ROUND((x.total_site_mes_atual / NULLIF(x.total_empresa,0) * 100), 2)
                       END
                END AS pct_site_empresa,

                CASE 
                  WHEN x.total_empresa IS NULL OR x.total_empresa = 0 THEN 0
                  ELSE CASE 
                         WHEN (x.total_app_mes_atual / NULLIF(x.total_empresa,0) * 100) < 1 
                           AND (x.total_app_mes_atual / NULLIF(x.total_empresa,0) * 100) > 0 
                         THEN ROUND((x.total_app_mes_atual / NULLIF(x.total_empresa,0) * 100), 2)
                         ELSE ROUND((x.total_app_mes_atual / NULLIF(x.total_empresa,0) * 100), 2)
                       END
                END AS pct_app_empresa,
                
                -- NOVAS COLUNAS: Percentual do período anterior
                CASE 
                  WHEN x.total_empresa_anterior IS NULL OR x.total_empresa_anterior = 0 THEN 0
                  ELSE ROUND((x.total_rota_anterior / NULLIF(x.total_empresa_anterior,0) * 100), 3)
                END AS perc_total_anterior_empresa,
                
                -- Variação entre os períodos (em pontos percentuais)
                CASE 
                  WHEN x.total_empresa > 0 AND x.total_empresa_anterior > 0 THEN
                    ROUND(
                      (x.total_rota / NULLIF(x.total_empresa,0) * 100) - 
                      (x.total_rota_anterior / NULLIF(x.total_empresa_anterior,0) * 100), 
                      3
                    )
                  ELSE 0
                END AS variacao_pp,
                
                -- Indicador de crescimento (1 = cresceu, 0 = manteve, -1 = caiu)
                ROUND(
                  ((x.total_rota / NULLIF(x.total_empresa,0)) - 
                   (x.total_rota_anterior / NULLIF(x.total_empresa_anterior,0))) * 100, 4) AS pct_crescimento

            FROM (
                SELECT
                    CASE 
                    WHEN x.rota = 'MOCOCA' THEN 1
                    WHEN x.rota = 'RIBEIRÃO' THEN 2
                    WHEN x.rota = 'FRANCA' THEN 3
                    WHEN x.rota = 'SANTA RITA (MICHELY)' THEN 4
                    WHEN x.rota = 'AGUAÍ (DAMARIS)' THEN 5
                    WHEN x.rota = 'LEME (JAIR)' THEN 6
                    WHEN x.rota = 'GUAIRA' THEN 7
                    WHEN x.rota = 'MOGI' THEN 8
                    WHEN x.rota = 'ROTA LIMEIRA' THEN 9
                    WHEN x.rota = 'AMPARO' THEN 10
                    WHEN x.rota = 'SÃO CARLOS (MARILI)' THEN 11
                    WHEN x.rota = 'VIALOG RIO PRETO' THEN 12
                    WHEN x.rota = 'VIALOG AMERICANA' THEN 13
                    WHEN x.rota = 'LELOLOG / TUPÃ' THEN 14
                    WHEN x.rota = 'BAURU / JAU' THEN 15
                    WHEN x.rota IN ('SEM ROTA','RISSO','VALE ') THEN 16
                    END AS prioridade,

                    CASE 
                    WHEN x.rota IN ('MOCOCA','RIBEIRÃO','FRANCA') THEN 1
                    WHEN x.rota IN ('SANTA RITA (MICHELY)','AGUAÍ (DAMARIS)','LEME (JAIR)','GUAIRA', 'MOGI') THEN 2
                    WHEN x.rota IN ('ROTA LIMEIRA' ,'AMPARO' ,'SÃO CARLOS (MARILI)') THEN 3
                    ELSE 4 END AS grupo_mc,
                    
                    x.*,
                    
                    CASE WHEN x.total_visita_mes_atual > 0 
                         THEN ROUND((x.visita_mes_atual / x.total_visita_mes_atual) * 100, 3) 
                         ELSE 0 END AS perc_visita,
                    
                    CASE WHEN x.total_televendas_mes_atual > 0 
                         THEN ROUND((x.televendas_mes_atual / x.total_televendas_mes_atual) * 100, 3) 
                         ELSE 0 END AS perc_televendas,
                    
                    CASE WHEN x.total_site_mes_atual > 0 
                         THEN ROUND((x.site_mes_atual / x.total_site_mes_atual) * 100, 3) 
                         ELSE 0 END AS perc_site,
                    
                    CASE WHEN x.total_app_mes_atual > 0 
                         THEN ROUND((x.app_mes_atual / x.total_app_mes_atual) * 100, 3) 
                         ELSE 0 END AS perc_app,
                    
                    CASE WHEN x.total_empresa > 0 
                         THEN ROUND((x.total_rota / x.total_empresa) * 100, 3) 
                         ELSE 0 END AS perc_total_empresa
                FROM (
                    SELECT
                        x.*,
                        sum(x.visita_mes_atual)over() as total_visita_mes_atual,
                        sum(x.televendas_mes_atual)over() as total_televendas_mes_atual,
                        sum(x.site_mes_atual)over() as total_site_mes_atual,
                        sum(x.app_mes_atual)over() as total_app_mes_atual,
                        sum(x.total_rota)over() as total_empresa,
                        -- NOVOS CAMPOS: Totais do período anterior
                        sum(x.total_rota_anterior)over() as total_empresa_anterior
                    FROM (
                        SELECT 
                            x.rota,
                            round(sum(x.visita_mes_atual), 2) AS visita_mes_atual,
                            round(sum(x.televendas_mes_atual), 2) AS televendas_mes_atual,
                            round(sum(x.site_mes_atual), 2) AS site_mes_atual,
                            round(sum(x.app_mes_atual), 2) AS app_mes_atual,
                            round(sum(x.visita_mes_atual + x.televendas_mes_atual + x.app_mes_atual + x.site_mes_atual),2) AS total_rota,
                            -- NOVO CAMPO: Total da rota no período anterior
                            round(sum(x.visita_mes_anterior + x.televendas_mes_anterior + x.app_mes_anterior + x.site_mes_anterior),2) AS total_rota_anterior
                        FROM (
                            -- Aqui seria a consulta original completa com os CASE WHEN para mapear as cidades
                            -- Por brevidade, vou usar uma versão simplificada focando nas rotas específicas
                            SELECT 
                                CASE 
                                    WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%MOCOCA%SP%') then 'MOCOCA'
                                    WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%RIBEIRÃO%SP%') then 'RIBEIRÃO'
                                    WHEN TRANSLATE(TRANSLATE(upper(e.cidade || ' - ' || e.estado), '''', ' '),'ÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇáàãâäéèêëíìîïóòõôöúùûüç','AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiioooooouuuuc') like upper('%FRANCA%SP%') then 'FRANCA'
                                    ELSE 'OUTRAS'
                                END AS rota,
                                -- Valores do período atual
                                CASE WHEN pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE) THEN pd.VALOR_TOTAL ELSE 0 END AS visita_mes_atual,
                                CASE WHEN pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE) AND pd.CANAL = 'TELEVENDAS' THEN pd.VALOR_TOTAL ELSE 0 END AS televendas_mes_atual,
                                CASE WHEN pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE) AND pd.CANAL = 'SITE' THEN pd.VALOR_TOTAL ELSE 0 END AS site_mes_atual,
                                CASE WHEN pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE) AND pd.CANAL = 'APP' THEN pd.VALOR_TOTAL ELSE 0 END AS app_mes_atual,
                                -- Valores do período anterior
                                CASE WHEN pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')) THEN pd.VALOR_TOTAL ELSE 0 END AS visita_mes_anterior,
                                CASE WHEN pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')) AND pd.CANAL = 'TELEVENDAS' THEN pd.VALOR_TOTAL ELSE 0 END AS televendas_mes_anterior,
                                CASE WHEN pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')) AND pd.CANAL = 'SITE' THEN pd.VALOR_TOTAL ELSE 0 END AS site_mes_anterior,
                                CASE WHEN pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')) AND pd.CANAL = 'APP' THEN pd.VALOR_TOTAL ELSE 0 END AS app_mes_anterior
                            FROM pedidos pd
                            JOIN enderecos e ON pd.ENDERECO_ID = e.ID
                            WHERE 1 = 1
                              AND coalesce(pd.FG_BONIFICACAO,'N') = 'N'
                              AND (
                                -- Período atual
                                (pd.DATAHORA >= TRUNC(SYSDATE, 'MM') AND pd.DATAHORA < TRUNC(SYSDATE))
                                OR
                                -- Período anterior (mesmo range de dias)
                                (pd.DATAHORA >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) 
                                 AND pd.DATAHORA < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -1) + (TRUNC(SYSDATE) - TRUNC(SYSDATE, 'MM')))
                              )
                        ) x
                        WHERE x.rota IN ('MOCOCA', 'RIBEIRÃO', 'FRANCA')
                        GROUP BY x.rota
                    ) x
                ) x
            ) x
        ) x
    ) x
    WHERE x.rota IN ('MOCOCA', 'RIBEIRÃO', 'FRANCA')
),

-- Cálculo do valor necessário para atingir 10% de MC
calculo_10_percent AS (
    SELECT 
        rota,
        total_rota,
        total_rota_anterior,
        variacao_pp AS mc_atual,
        perc_total_empresa AS repr_vd_atual,
        total_empresa,
        total_empresa_anterior,
        
        -- Cálculo do valor necessário para atingir 10% de MC
        -- MC = (total_rota / total_empresa) * 100
        -- Para atingir 10%: (total_rota_necessario / total_empresa) * 100 = 10
        -- total_rota_necessario = (10 * total_empresa) / 100
        ROUND((10 * total_empresa) / 100, 2) AS total_rota_necessario_10_percent,
        
        -- Diferença entre o valor necessário e o valor atual
        ROUND((10 * total_empresa) / 100 - total_rota, 2) AS diferenca_para_10_percent,
        
        -- Percentual de crescimento necessário
        CASE 
            WHEN total_rota > 0 THEN 
                ROUND(((10 * total_empresa) / 100 - total_rota) / total_rota * 100, 2)
            ELSE 0 
        END AS percentual_crescimento_necessario,
        
        -- Valor adicional necessário por canal (distribuído proporcionalmente)
        CASE 
            WHEN total_rota > 0 THEN 
                ROUND(((10 * total_empresa) / 100 - total_rota) * (visita_mes_atual / total_rota), 2)
            ELSE 0 
        END AS visita_adicional_necessaria,
        
        CASE 
            WHEN total_rota > 0 THEN 
                ROUND(((10 * total_empresa) / 100 - total_rota) * (televendas_mes_atual / total_rota), 2)
            ELSE 0 
        END AS televendas_adicional_necessaria,
        
        CASE 
            WHEN total_rota > 0 THEN 
                ROUND(((10 * total_empresa) / 100 - total_rota) * (site_mes_atual / total_rota), 2)
            ELSE 0 
        END AS site_adicional_necessario,
        
        CASE 
            WHEN total_rota > 0 THEN 
                ROUND(((10 * total_empresa) / 100 - total_rota) * (app_mes_atual / total_rota), 2)
            ELSE 0 
        END AS app_adicional_necessario
        
    FROM dados_rotas
)

-- Resultado final
SELECT 
    rota,
    total_rota AS "Valor Atual da Rota",
    total_rota_necessario_10_percent AS "Valor Necessário para 10% MC",
    diferenca_para_10_percent AS "Diferença Necessária",
    percentual_crescimento_necessario AS "% Crescimento Necessário",
    mc_atual AS "MC Atual (%)",
    10 AS "MC Meta (%)",
    repr_vd_atual AS "Repr. VD Atual (%)",
    
    -- Valores adicionais necessários por canal
    visita_adicional_necessaria AS "Visita Adicional Necessária",
    televendas_adicional_necessaria AS "Televendas Adicional Necessária", 
    site_adicional_necessario AS "Site Adicional Necessário",
    app_adicional_necessario AS "App Adicional Necessário",
    
    -- Totais da empresa para referência
    total_empresa AS "Total Empresa Atual",
    total_empresa_anterior AS "Total Empresa Anterior"
    
FROM calculo_10_percent
ORDER BY prioridade;