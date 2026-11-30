-- =====================================================================
-- EcoRastreio | 08 - Segurança (perfis de acesso)
-- Princípio do menor privilégio: cada perfil só faz o necessário.
-- TROQUE as senhas abaixo antes de usar em um ambiente real.
-- =====================================================================

-- Perfis (grupos, sem login)
CREATE ROLE eco_leitura;     -- consulta relatórios
CREATE ROLE eco_operacao;    -- registra e atualiza coletas
CREATE ROLE eco_admin;       -- administra cadastros

-- Ninguém além dos perfis acessa o schema
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO eco_leitura, eco_operacao, eco_admin;

-- Leitura: apenas as views de relatório
GRANT SELECT ON vw_total_por_material, vw_resumo_mensal,
                vw_coletas_por_ponto, vw_coletas_detalhadas
      TO eco_leitura;

-- Operação: lê cadastros, registra coletas e itens, usa a procedure
GRANT eco_leitura TO eco_operacao;
GRANT SELECT ON usuarios, pontos_coleta, materiais, destinacoes TO eco_operacao;
GRANT SELECT, INSERT, UPDATE ON coletas, itens_coleta TO eco_operacao;
GRANT INSERT ON auditoria_coletas TO eco_operacao;   -- necessário para o trigger
GRANT USAGE ON SEQUENCE coletas_coleta_id_seq, itens_coleta_item_id_seq,
                        auditoria_coletas_auditoria_id_seq TO eco_operacao;
GRANT EXECUTE ON PROCEDURE sp_finalizar_destinacao(INTEGER, INTEGER) TO eco_operacao;

-- Administração: controle total sobre os dados do sistema
GRANT eco_operacao TO eco_admin;
GRANT ALL PRIVILEGES ON ALL TABLES    IN SCHEMA public TO eco_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO eco_admin;
GRANT SELECT ON auditoria_coletas TO eco_admin;

-- Usuários de login (exemplo)
CREATE ROLE relatorio_app LOGIN PASSWORD 'troque_esta_senha_1' IN ROLE eco_leitura;
CREATE ROLE operador_app  LOGIN PASSWORD 'troque_esta_senha_2' IN ROLE eco_operacao;
CREATE ROLE admin_eco     LOGIN PASSWORD 'troque_esta_senha_3' IN ROLE eco_admin;

-- =====================================================================
-- Backup e recuperação (executar no terminal, fora do SQL)
-- ---------------------------------------------------------------------
-- Backup lógico completo (formato custom, compactado):
--   pg_dump -U postgres -F c -f ecorastreio_AAAA-MM-DD.backup ecorastreio
--
-- Restauração em um banco novo (teste de recuperação):
--   createdb -U postgres ecorastreio_teste
--   pg_restore -U postgres -d ecorastreio_teste ecorastreio_AAAA-MM-DD.backup
--
-- Monitoramento básico:
--   SELECT pg_size_pretty(pg_database_size('ecorastreio'));   -- tamanho
--   SELECT count(*) FROM pg_stat_activity WHERE datname = 'ecorastreio'; -- conexões
-- =====================================================================
