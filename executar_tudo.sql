-- =====================================================================
-- EcoRastreio | Executa todos os scripts em ordem (uso no psql)
-- Antes, crie o banco:  psql -U postgres -f sql/00_criar_banco.sql
-- Depois rode:          psql -U postgres -d ecorastreio -f executar_tudo.sql
-- =====================================================================
\set ON_ERROR_STOP on
\echo '01 - Tabelas'
\i sql/01_tabelas.sql
\echo '02 - Índices'
\i sql/02_indices.sql
\echo '03 - Views'
\i sql/03_views.sql
\echo '04 - Triggers'
\i sql/04_triggers.sql
\echo '05 - Procedures'
\i sql/05_procedures.sql
\echo '06 - Dados de teste'
\i sql/06_dados_teste.sql
\echo '07 - Consultas de relatório'
\i sql/07_consultas_relatorios.sql
\echo '08 - Segurança'
\i sql/08_seguranca.sql
\echo 'EcoRastreio criado com sucesso!'
