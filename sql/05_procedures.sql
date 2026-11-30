-- =====================================================================
-- EcoRastreio | 05 - Stored procedures
-- =====================================================================

-- ---------------------------------------------------------------------
-- Finaliza a destinação de uma coleta:
--   valida a coleta, o destino e os itens, informa o destino e muda o
--   status para 'Concluída'. Qualquer erro desfaz tudo (transação).
-- Uso: CALL sp_finalizar_destinacao(2, 1);
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_finalizar_destinacao(
    p_coleta_id     INTEGER,
    p_destinacao_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status     VARCHAR(20);
    v_ativa      BOOLEAN;
    v_qtd_itens  INTEGER;
BEGIN
    SELECT status INTO v_status
    FROM coletas
    WHERE coleta_id = p_coleta_id
    FOR UPDATE;                       -- trava a linha durante a operação

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Coleta % não encontrada.', p_coleta_id;
    END IF;

    IF v_status IN ('Concluída', 'Cancelada') THEN
        RAISE EXCEPTION 'Coleta % já está "%".', p_coleta_id, v_status;
    END IF;

    SELECT ativa INTO v_ativa
    FROM destinacoes
    WHERE destinacao_id = p_destinacao_id;

    IF NOT FOUND OR NOT v_ativa THEN
        RAISE EXCEPTION 'Destinação % inexistente ou inativa.', p_destinacao_id;
    END IF;

    SELECT COUNT(*) INTO v_qtd_itens
    FROM itens_coleta
    WHERE coleta_id = p_coleta_id;

    IF v_qtd_itens = 0 THEN
        RAISE EXCEPTION 'Coleta % não possui itens registrados.', p_coleta_id;
    END IF;

    UPDATE coletas
    SET destinacao_id = p_destinacao_id,
        status        = 'Concluída'
    WHERE coleta_id = p_coleta_id;

    RAISE NOTICE 'Coleta % concluída e enviada para a destinação %.',
        p_coleta_id, p_destinacao_id;
END;
$$;

-- ---------------------------------------------------------------------
-- Função auxiliar: total em kg de uma coleta
-- Uso: SELECT fn_total_kg_coleta(1);
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_total_kg_coleta(p_coleta_id INTEGER)
RETURNS NUMERIC
LANGUAGE sql
STABLE
AS $$
    SELECT COALESCE(SUM(quantidade_kg), 0)
    FROM itens_coleta
    WHERE coleta_id = p_coleta_id;
$$;
