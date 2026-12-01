-- 08 - Segurança e backup

-- Perfil que só consulta os relatórios
CREATE ROLE eco_leitura;
GRANT SELECT ON vw_total_por_material, vw_coletas_detalhadas TO eco_leitura;

-- Perfil que registra coletas, mas não apaga nada
CREATE ROLE eco_operacao;
GRANT SELECT ON usuarios, pontos_coleta, materiais, destinacoes TO eco_operacao;
GRANT SELECT, INSERT, UPDATE ON coletas, itens_coleta TO eco_operacao;
GRANT INSERT ON auditoria_coletas TO eco_operacao;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO eco_operacao;

-- Usuário de exemplo (troque a senha antes de usar)
CREATE ROLE operador_app LOGIN PASSWORD 'troque_esta_senha' IN ROLE eco_operacao;

-- Backup (rodar no terminal, não aqui):
--   pg_dump -U postgres -F c -f ecorastreio.backup ecorastreio
-- Restaurar em um banco novo:
--   createdb -U postgres ecorastreio_teste
--   pg_restore -U postgres -d ecorastreio_teste ecorastreio.backup
