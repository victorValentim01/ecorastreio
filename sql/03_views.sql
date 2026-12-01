-- 03 - Views (consultas prontas para os relatórios)

-- Total de kg por material
CREATE VIEW vw_total_por_material AS
SELECT m.nome AS material,
       SUM(i.quantidade_kg) AS total_kg
FROM itens_coleta i
JOIN materiais m ON m.material_id = i.material_id
GROUP BY m.nome;

-- Coletas com os nomes no lugar dos ids
CREATE VIEW vw_coletas_detalhadas AS
SELECT c.coleta_id,
       c.data_coleta,
       c.status,
       p.nome AS ponto,
       u.nome AS responsavel,
       d.nome AS destino
FROM coletas c
JOIN pontos_coleta p     ON p.ponto_id      = c.ponto_id
JOIN usuarios u          ON u.usuario_id    = c.usuario_id
LEFT JOIN destinacoes d  ON d.destinacao_id = c.destinacao_id;
