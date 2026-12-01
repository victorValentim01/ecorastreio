-- 02 - Índices
-- Deixam mais rápidas as buscas e os JOINs mais usados.

CREATE INDEX idx_coletas_ponto   ON coletas (ponto_id);
CREATE INDEX idx_coletas_usuario ON coletas (usuario_id);
CREATE INDEX idx_coletas_data    ON coletas (data_coleta);
CREATE INDEX idx_itens_material  ON itens_coleta (material_id);
