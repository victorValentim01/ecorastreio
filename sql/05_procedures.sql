-- 05 - Procedure
-- Conclui uma coleta e informa o destino em um passo só.
-- Uso: CALL sp_finalizar_destinacao(2, 1);

CREATE PROCEDURE sp_finalizar_destinacao(p_coleta INTEGER, p_destino INTEGER)
AS $$
BEGIN
    UPDATE coletas
    SET destinacao_id = p_destino,
        status        = 'Concluída'
    WHERE coleta_id = p_coleta;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Coleta % não existe', p_coleta;
    END IF;
END;
$$ LANGUAGE plpgsql;
