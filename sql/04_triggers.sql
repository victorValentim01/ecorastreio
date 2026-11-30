-- =====================================================================
-- EcoRastreio | 04 - Funções e triggers
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) Atualiza automaticamente o campo atualizado_em em cada UPDATE
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_atualizar_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.atualizado_em := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_coletas_timestamp
    BEFORE UPDATE ON coletas
    FOR EACH ROW
    EXECUTE FUNCTION fn_atualizar_timestamp();

-- ---------------------------------------------------------------------
-- 2) Auditoria: registra inserções, mudanças de status e exclusões
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_auditar_coletas()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_coletas (coleta_id, operacao, status_novo)
        VALUES (NEW.coleta_id, 'INSERT', NEW.status);
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.status IS DISTINCT FROM OLD.status THEN
            INSERT INTO auditoria_coletas (coleta_id, operacao, status_anterior, status_novo)
            VALUES (NEW.coleta_id, 'UPDATE', OLD.status, NEW.status);
        END IF;
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria_coletas (coleta_id, operacao, status_anterior)
        VALUES (OLD.coleta_id, 'DELETE', OLD.status);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_coletas_auditoria
    AFTER INSERT OR UPDATE OR DELETE ON coletas
    FOR EACH ROW
    EXECUTE FUNCTION fn_auditar_coletas();

-- ---------------------------------------------------------------------
-- 3) Impede alterar itens de uma coleta já concluída ou cancelada
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_bloquear_itens_coleta_fechada()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    SELECT status INTO v_status
    FROM coletas
    WHERE coleta_id = COALESCE(NEW.coleta_id, OLD.coleta_id);

    IF v_status IN ('Concluída', 'Cancelada') THEN
        RAISE EXCEPTION 'A coleta % está "%" e não pode ter itens alterados.',
            COALESCE(NEW.coleta_id, OLD.coleta_id), v_status;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_itens_coleta_fechada
    BEFORE INSERT OR UPDATE OR DELETE ON itens_coleta
    FOR EACH ROW
    EXECUTE FUNCTION fn_bloquear_itens_coleta_fechada();
