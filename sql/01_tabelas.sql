-- 01 - Tabelas
-- Modelo em 3FN: cada informação fica em uma tabela só,
-- e as outras tabelas guardam apenas o id (chave estrangeira).

CREATE TABLE usuarios (
    usuario_id  SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    telefone    VARCHAR(20)
);

CREATE TABLE pontos_coleta (
    ponto_id    SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    endereco    VARCHAR(150) NOT NULL,
    bairro      VARCHAR(80),
    cidade      VARCHAR(80)  NOT NULL
);

CREATE TABLE materiais (
    material_id SERIAL PRIMARY KEY,
    nome        VARCHAR(60) NOT NULL UNIQUE,
    categoria   VARCHAR(40) NOT NULL
);

CREATE TABLE destinacoes (
    destinacao_id SERIAL PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL,
    tipo          VARCHAR(30)  NOT NULL,
    cidade        VARCHAR(80)  NOT NULL
);

-- Cada coleta: onde foi, quem fez e para onde o material foi
CREATE TABLE coletas (
    coleta_id     SERIAL PRIMARY KEY,
    ponto_id      INTEGER NOT NULL REFERENCES pontos_coleta,
    usuario_id    INTEGER NOT NULL REFERENCES usuarios,
    destinacao_id INTEGER REFERENCES destinacoes,
    data_coleta   DATE NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'Pendente',
    observacao    TEXT,

    CHECK (status IN ('Pendente', 'Em andamento', 'Concluída', 'Cancelada')),
    -- regra de negócio: só pode concluir se tiver destino
    CONSTRAINT ck_coletas_concluida_com_destino
        CHECK (status <> 'Concluída' OR destinacao_id IS NOT NULL)
);

-- Materiais de cada coleta (resolve a relação N:N coleta x material)
CREATE TABLE itens_coleta (
    coleta_id     INTEGER REFERENCES coletas,
    material_id   INTEGER REFERENCES materiais,
    quantidade_kg NUMERIC(10,2) NOT NULL CHECK (quantidade_kg > 0),

    PRIMARY KEY (coleta_id, material_id)   -- o mesmo material não repete na coleta
);

-- Histórico de mudanças de status (preenchido pelo trigger)
CREATE TABLE auditoria_coletas (
    auditoria_id    SERIAL PRIMARY KEY,
    coleta_id       INTEGER NOT NULL,
    status_anterior VARCHAR(20),
    status_novo     VARCHAR(20),
    alterado_em     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
