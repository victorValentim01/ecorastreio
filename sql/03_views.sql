-- =====================================================================
-- EcoRastreio | 03 - Views (relatórios prontos)
-- =====================================================================

-- Total coletado por material (apenas coletas não canceladas)
CREATE OR REPLACE VIEW vw_total_por_material AS
SELECT
    m.material_id,
    m.nome                          AS material,
    m.categoria,
    COUNT(DISTINCT i.coleta_id)     AS qtd_coletas,
    COALESCE(SUM(i.quantidade_kg), 0) AS total_kg
FROM materiais m
LEFT JOIN itens_coleta i ON i.material_id = m.material_id
LEFT JOIN coletas c      ON c.coleta_id  = i.coleta_id
WHERE c.status IS NULL OR c.status <> 'Cancelada'
GROUP BY m.material_id, m.nome, m.categoria;

-- Resumo mensal: número de coletas e kg registrados por mês
CREATE OR REPLACE VIEW vw_resumo_mensal AS
SELECT
    DATE_TRUNC('month', c.data_coleta)::DATE      AS mes,
    COUNT(DISTINCT c.coleta_id)                   AS qtd_coletas,
    COALESCE(SUM(i.quantidade_kg), 0)             AS total_kg,
    COUNT(DISTINCT c.coleta_id)
        FILTER (WHERE c.status = 'Concluída')     AS coletas_concluidas
FROM coletas c
LEFT JOIN itens_coleta i ON i.coleta_id = c.coleta_id
WHERE c.status <> 'Cancelada'
GROUP BY DATE_TRUNC('month', c.data_coleta);

-- Volume e número de coletas por ponto
CREATE OR REPLACE VIEW vw_coletas_por_ponto AS
SELECT
    p.ponto_id,
    p.nome                             AS ponto,
    p.bairro,
    p.cidade,
    COUNT(DISTINCT c.coleta_id)        AS qtd_coletas,
    COALESCE(SUM(i.quantidade_kg), 0)  AS total_kg
FROM pontos_coleta p
LEFT JOIN coletas c      ON c.ponto_id  = p.ponto_id AND c.status <> 'Cancelada'
LEFT JOIN itens_coleta i ON i.coleta_id = c.coleta_id
GROUP BY p.ponto_id, p.nome, p.bairro, p.cidade;

-- Visão detalhada de cada coleta (útil para telas e conferência)
CREATE OR REPLACE VIEW vw_coletas_detalhadas AS
SELECT
    c.coleta_id,
    c.data_coleta,
    c.status,
    p.nome                             AS ponto,
    u.nome                             AS responsavel,
    d.nome                             AS destino,
    COALESCE(SUM(i.quantidade_kg), 0)  AS total_kg,
    c.observacao
FROM coletas c
JOIN pontos_coleta p     ON p.ponto_id      = c.ponto_id
JOIN usuarios u          ON u.usuario_id    = c.usuario_id
LEFT JOIN destinacoes d  ON d.destinacao_id = c.destinacao_id
LEFT JOIN itens_coleta i ON i.coleta_id     = c.coleta_id
GROUP BY c.coleta_id, c.data_coleta, c.status, p.nome, u.nome, d.nome, c.observacao;
