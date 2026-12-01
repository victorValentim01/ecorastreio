-- 07 - Consultas e relatórios

-- Ver as coletas
SELECT coleta_id, data_coleta, status
FROM coletas
ORDER BY coleta_id;

-- Coletas com ponto, responsável e destino
SELECT c.coleta_id,
       c.status,
       p.nome AS ponto,
       u.nome AS responsavel,
       d.nome AS destino
FROM coletas c
JOIN pontos_coleta p    ON p.ponto_id      = c.ponto_id
JOIN usuarios u         ON u.usuario_id    = c.usuario_id
LEFT JOIN destinacoes d ON d.destinacao_id = c.destinacao_id
ORDER BY c.coleta_id;

-- Total de kg registrado (dá 372,95)
SELECT SUM(quantidade_kg) AS total_kg
FROM itens_coleta;

-- Kg por material (usa a view)
SELECT * FROM vw_total_por_material
ORDER BY total_kg DESC;

-- Kg por mês
SELECT TO_CHAR(c.data_coleta, 'MM/YYYY') AS mes,
       SUM(i.quantidade_kg) AS total_kg
FROM coletas c
JOIN itens_coleta i ON i.coleta_id = c.coleta_id
GROUP BY TO_CHAR(c.data_coleta, 'MM/YYYY')
ORDER BY mes;

-- % de coletas que já têm destino (dá 57,1)
SELECT ROUND(100.0 * COUNT(destinacao_id) / COUNT(*), 1) AS percentual
FROM coletas;

-- Histórico gravado pelo trigger
SELECT * FROM auditoria_coletas;


-- Testes: cada comando abaixo DEVE dar erro.
-- Tire o "--" da frente para testar.

-- INSERT INTO itens_coleta VALUES (2, 1, -5);                       -- peso negativo (CHECK)
-- UPDATE coletas SET status = 'Concluída' WHERE coleta_id = 2;       -- concluir sem destino (CHECK)
-- INSERT INTO itens_coleta VALUES (1, 4, 5);                        -- coleta já concluída (trigger)
-- INSERT INTO itens_coleta VALUES (2, 2, 10);                       -- material repetido (PRIMARY KEY)
-- INSERT INTO coletas (ponto_id, usuario_id, data_coleta) VALUES (99, 1, '2025-10-20');  -- ponto não existe (FK)
-- INSERT INTO usuarios (nome, email) VALUES ('Teste', 'ana.souza@ecorastreio.com');      -- e-mail repetido (UNIQUE)
