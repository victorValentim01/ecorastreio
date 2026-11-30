-- =====================================================================
-- EcoRastreio | 01 - Tabelas e constraints
-- Modelo normalizado até a 3ª Forma Normal (3FN).
-- Ordem de criação respeita as dependências das chaves estrangeiras.
-- =====================================================================

-- ---------------------------------------------------------------------
-- USUARIOS: pessoas que operam o sistema ou realizam coletas
-- ---------------------------------------------------------------------
CREATE TABLE usuarios (
    usuario_id    SERIAL       PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    telefone      VARCHAR(20),
    tipo_usuario  VARCHAR(20)  NOT NULL DEFAULT 'coletor',
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE,
    criado_em     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_usuarios_tipo
        CHECK (tipo_usuario IN ('administrador', 'operador', 'coletor')),
    CONSTRAINT ck_usuarios_email
        CHECK (email LIKE '%_@_%._%')
);

-- ---------------------------------------------------------------------
-- PONTOS_COLETA: locais onde os materiais são recolhidos
-- ---------------------------------------------------------------------
CREATE TABLE pontos_coleta (
    ponto_id        SERIAL       PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    endereco        VARCHAR(150) NOT NULL,
    bairro          VARCHAR(80),
    cidade          VARCHAR(80)  NOT NULL,
    estado          CHAR(2)      NOT NULL,
    responsavel_id  INTEGER,
    ativo           BOOLEAN      NOT NULL DEFAULT TRUE,
    criado_em       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_pontos_responsavel
        FOREIGN KEY (responsavel_id) REFERENCES usuarios (usuario_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT ck_pontos_estado
        CHECK (estado ~ '^[A-Z]{2}$'),
    CONSTRAINT uq_pontos_nome_endereco
        UNIQUE (nome, endereco)
);

-- ---------------------------------------------------------------------
-- MATERIAIS: tipos de resíduo (papel, plástico, vidro, metal...)
-- ---------------------------------------------------------------------
CREATE TABLE materiais (
    material_id    SERIAL      PRIMARY KEY,
    nome           VARCHAR(60) NOT NULL UNIQUE,
    categoria      VARCHAR(40) NOT NULL,
    unidade_medida VARCHAR(10) NOT NULL DEFAULT 'kg',
    reciclavel     BOOLEAN     NOT NULL DEFAULT TRUE,

    CONSTRAINT ck_materiais_unidade
        CHECK (unidade_medida IN ('kg'))
);

-- ---------------------------------------------------------------------
-- DESTINACOES: cooperativas, recicladoras e outros destinos
-- ---------------------------------------------------------------------
CREATE TABLE destinacoes (
    destinacao_id  SERIAL       PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    tipo           VARCHAR(30)  NOT NULL,
    documento      VARCHAR(18)  UNIQUE,          -- CNPJ, quando houver
    cidade         VARCHAR(80)  NOT NULL,
    estado         CHAR(2)      NOT NULL,
    contato        VARCHAR(100),
    ativa          BOOLEAN      NOT NULL DEFAULT TRUE,

    CONSTRAINT ck_destinacoes_tipo
        CHECK (tipo IN ('cooperativa', 'recicladora', 'aterro', 'outro')),
    CONSTRAINT ck_destinacoes_estado
        CHECK (estado ~ '^[A-Z]{2}$')
);

-- ---------------------------------------------------------------------
-- COLETAS: cada evento de coleta (cabeçalho)
-- ---------------------------------------------------------------------
CREATE TABLE coletas (
    coleta_id      SERIAL      PRIMARY KEY,
    ponto_id       INTEGER     NOT NULL,
    usuario_id     INTEGER     NOT NULL,
    destinacao_id  INTEGER,
    data_coleta    DATE        NOT NULL DEFAULT CURRENT_DATE,
    status         VARCHAR(20) NOT NULL DEFAULT 'Pendente',
    observacao     TEXT,
    criado_em      TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_coletas_ponto
        FOREIGN KEY (ponto_id) REFERENCES pontos_coleta (ponto_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_coletas_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (usuario_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_coletas_destinacao
        FOREIGN KEY (destinacao_id) REFERENCES destinacoes (destinacao_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_coletas_status
        CHECK (status IN ('Pendente', 'Em andamento', 'Concluída', 'Cancelada')),
    -- Regra de negócio: coleta concluída precisa ter destino informado
    CONSTRAINT ck_coletas_concluida_com_destino
        CHECK (status <> 'Concluída' OR destinacao_id IS NOT NULL),
    CONSTRAINT ck_coletas_data
        CHECK (data_coleta <= CURRENT_DATE)
);

-- ---------------------------------------------------------------------
-- ITENS_COLETA: materiais e quantidades de cada coleta (relação N:N)
-- ---------------------------------------------------------------------
CREATE TABLE itens_coleta (
    item_id        SERIAL        PRIMARY KEY,
    coleta_id      INTEGER       NOT NULL,
    material_id    INTEGER       NOT NULL,
    quantidade_kg  NUMERIC(10,2) NOT NULL,

    CONSTRAINT fk_itens_coleta
        FOREIGN KEY (coleta_id) REFERENCES coletas (coleta_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_itens_material
        FOREIGN KEY (material_id) REFERENCES materiais (material_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    -- Regra de negócio: quantidade sempre maior que zero
    CONSTRAINT ck_itens_quantidade
        CHECK (quantidade_kg > 0),
    -- Um mesmo material aparece uma única vez por coleta
    CONSTRAINT uq_itens_coleta_material
        UNIQUE (coleta_id, material_id)
);

-- ---------------------------------------------------------------------
-- AUDITORIA_COLETAS: histórico de alterações (preenchida por trigger)
-- ---------------------------------------------------------------------
CREATE TABLE auditoria_coletas (
    auditoria_id    SERIAL      PRIMARY KEY,
    coleta_id       INTEGER     NOT NULL,
    operacao        VARCHAR(10) NOT NULL,
    status_anterior VARCHAR(20),
    status_novo     VARCHAR(20),
    usuario_banco   TEXT        NOT NULL DEFAULT CURRENT_USER,
    alterado_em     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_auditoria_operacao
        CHECK (operacao IN ('INSERT', 'UPDATE', 'DELETE'))
);

COMMENT ON TABLE usuarios          IS 'Pessoas que operam o sistema ou realizam coletas';
COMMENT ON TABLE pontos_coleta     IS 'Locais de coleta de materiais recicláveis';
COMMENT ON TABLE materiais         IS 'Tipos de material reciclável';
COMMENT ON TABLE destinacoes       IS 'Organizações que recebem os materiais coletados';
COMMENT ON TABLE coletas           IS 'Eventos de coleta (cabeçalho)';
COMMENT ON TABLE itens_coleta      IS 'Materiais e quantidades (kg) de cada coleta';
COMMENT ON TABLE auditoria_coletas IS 'Histórico de alterações nas coletas';
