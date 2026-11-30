-- =====================================================================
-- EcoRastreio | 02 - Índices
-- O PostgreSQL já cria índices para PRIMARY KEY e UNIQUE.
-- Aqui ficam os índices das FKs e dos filtros mais usados nos relatórios.
-- =====================================================================

-- Chaves estrangeiras (aceleram JOINs e checagens de integridade)
CREATE INDEX idx_pontos_responsavel   ON pontos_coleta (responsavel_id);
CREATE INDEX idx_coletas_ponto        ON coletas (ponto_id);
CREATE INDEX idx_coletas_usuario      ON coletas (usuario_id);
CREATE INDEX idx_coletas_destinacao   ON coletas (destinacao_id);
CREATE INDEX idx_itens_material       ON itens_coleta (material_id);
-- itens_coleta(coleta_id) já é coberto pelo UNIQUE (coleta_id, material_id)

-- Filtros frequentes dos relatórios
CREATE INDEX idx_coletas_data         ON coletas (data_coleta);
CREATE INDEX idx_coletas_status       ON coletas (status);
CREATE INDEX idx_auditoria_coleta     ON auditoria_coletas (coleta_id);
