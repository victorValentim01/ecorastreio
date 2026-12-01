-- Roda os scripts 01 a 08 em ordem (pelo psql, já conectado no banco ecorastreio)
\set ON_ERROR_STOP on
\i sql/01_tabelas.sql
\i sql/02_indices.sql
\i sql/03_views.sql
\i sql/04_triggers.sql
\i sql/05_procedures.sql
\i sql/06_dados_teste.sql
\i sql/07_consultas_relatorios.sql
\i sql/08_seguranca.sql
\echo 'EcoRastreio criado!'
