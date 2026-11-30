-- =====================================================================
-- EcoRastreio | 07 - Consultas para relatórios e indicadores
-- =====================================================================

-- 1) Indicador: massa total registrada (kg), sem coletas canceladas
SELECT SUM(i.quantidade_kg) AS total_kg
FROM itens_coleta i
JOIN coletas c ON c.coleta_id = i.coleta_id
WHERE c.status <> 'Cancelada';

-- 2) Indicador: kg por material (usa a view)
SELECT material, categoria, qtd_coletas, total_kg
FROM vw_total_por_material
ORDER BY total_kg DESC;

-- 3) Indicador: kg e coletas por mês (usa a view)
SELECT TO_CHAR(mes, 'MM/YYYY') AS mes, qtd_coletas, coletas_concluidas, total_kg
FROM vw_resumo_mensal
ORDER BY mes;

-- 4) Indicador: coletas e kg por ponto (usa a view)
SELECT ponto, bairro, cidade, qtd_coletas, total_kg
FROM vw_coletas_por_ponto
ORDER BY total_kg DESC;

-- 5) Indicador: % de coletas com destinação registrada
SELECT
    COUNT(*)                                          AS total_coletas,
    COUNT(destinacao_id)                              AS com_destinacao,
    ROUND(100.0 * COUNT(destinacao_id) / NULLIF(COUNT(*), 0), 1) AS percentual
FROM coletas
WHERE status <> 'Cancelada';

-- 6) Quantidade de coletas por status
SELECT status, COUNT(*) AS quantidade
FROM coletas
GROUP BY status
ORDER BY quantidade DESC;

-- 7) Quanto cada destinação recebeu, por material
SELECT d.nome AS destino, m.nome AS material, SUM(i.quantidade_kg) AS total_kg
FROM coletas c
JOIN destinacoes d  ON d.destinacao_id = c.destinacao_id
JOIN itens_coleta i ON i.coleta_id     = c.coleta_id
JOIN materiais m    ON m.material_id   = i.material_id
WHERE c.status = 'Concluída'
GROUP BY d.nome, m.nome
ORDER BY d.nome, total_kg DESC;

-- 8) Ranking de coletores por kg registrado
SELECT u.nome AS coletor,
       COUNT(DISTINCT c.coleta_id) AS coletas,
       SUM(i.quantidade_kg)        AS total_kg,
       RANK() OVER (ORDER BY SUM(i.quantidade_kg) DESC) AS posicao
FROM usuarios u
JOIN coletas c      ON c.usuario_id = u.usuario_id
JOIN itens_coleta i ON i.coleta_id  = c.coleta_id
WHERE c.status <> 'Cancelada'
GROUP BY u.nome;

-- 9) Coletas pendentes há mais de 7 dias (alerta operacional)
SELECT coleta_id, data_coleta, ponto, responsavel,
       CURRENT_DATE - data_coleta AS dias_em_aberto
FROM vw_coletas_detalhadas
WHERE status IN ('Pendente', 'Em andamento')
  AND data_coleta < CURRENT_DATE - 7
ORDER BY data_coleta;

-- 10) Histórico de auditoria de uma coleta
SELECT coleta_id, operacao, status_anterior, status_novo, usuario_banco, alterado_em
FROM auditoria_coletas
WHERE coleta_id = 3
ORDER BY alterado_em;

-- 11) Total de uma coleta usando a função
SELECT coleta_id, fn_total_kg_coleta(coleta_id) AS total_kg
FROM coletas
ORDER BY coleta_id;

-- ---------------------------------------------------------------------
-- Testes de integridade (cada um DEVE falhar com erro)
-- Descomente para demonstrar na apresentação.
-- ---------------------------------------------------------------------
-- INSERT INTO itens_coleta (coleta_id, material_id, quantidade_kg) VALUES (2, 1, -5);     -- CHECK quantidade > 0
-- INSERT INTO itens_coleta (coleta_id, material_id, quantidade_kg) VALUES (2, 2, 10);     -- UNIQUE (coleta, material)
-- INSERT INTO coletas (ponto_id, usuario_id, status) VALUES (99, 1, 'Pendente');          -- FK ponto inexistente
-- UPDATE coletas SET status = 'Concluída' WHERE coleta_id = 2;                             -- concluída sem destino
-- INSERT INTO usuarios (nome, email) VALUES ('Teste', 'ana.souza@ecorastreio.com');        -- e-mail duplicado
-- INSERT INTO itens_coleta (coleta_id, material_id, quantidade_kg) VALUES (1, 4, 5);       -- coleta já concluída (trigger)
