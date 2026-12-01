-- 04 - Triggers

-- 1) Auditoria: quando o status da coleta muda, grava no histórico
CREATE FUNCTION fn_auditar_coletas() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status <> OLD.status THEN
        INSERT INTO auditoria_coletas (coleta_id, status_anterior, status_novo)
        VALUES (NEW.coleta_id, OLD.status, NEW.status);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_coletas_auditoria
AFTER UPDATE ON coletas
FOR EACH ROW EXECUTE FUNCTION fn_auditar_coletas();


-- 2) Bloqueio: não deixa adicionar ou mudar itens de coleta já concluída
CREATE FUNCTION fn_bloquear_coleta_fechada() RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT status FROM coletas WHERE coleta_id = NEW.coleta_id) = 'Concluída' THEN
        RAISE EXCEPTION 'A coleta % já foi concluída', NEW.coleta_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_itens_coleta_fechada
BEFORE INSERT OR UPDATE ON itens_coleta
FOR EACH ROW EXECUTE FUNCTION fn_bloquear_coleta_fechada();
