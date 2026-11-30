-- =====================================================================
-- EcoRastreio | 06 - Dados de teste
-- Tudo dentro de uma transação: se algo falhar, nada é gravado.
-- =====================================================================

BEGIN;

INSERT INTO usuarios (nome, email, telefone, tipo_usuario) VALUES
    ('Ana Souza',      'ana.souza@ecorastreio.com',      '(11) 98888-1001', 'administrador'),
    ('Bruno Lima',     'bruno.lima@ecorastreio.com',     '(11) 98888-1002', 'operador'),
    ('Carla Mendes',   'carla.mendes@ecorastreio.com',   '(11) 98888-1003', 'coletor'),
    ('Diego Oliveira', 'diego.oliveira@ecorastreio.com', '(11) 98888-1004', 'coletor');

INSERT INTO pontos_coleta (nome, endereco, bairro, cidade, estado, responsavel_id) VALUES
    ('Ecoponto Centro',        'Rua da Estação, 100',       'Centro',        'Osasco',    'SP', 2),
    ('Ecoponto Jardim Bela',   'Av. das Flores, 450',       'Jardim Bela',   'Osasco',    'SP', 3),
    ('Escola Verde',           'Rua Projetada, 25',         'Vila Yara',     'Osasco',    'SP', 2),
    ('Condomínio Parque Sul',  'Rua dos Ipês, 800',         'Butantã',       'São Paulo', 'SP', 4);

INSERT INTO materiais (nome, categoria, reciclavel) VALUES
    ('Papel',     'Papel e papelão', TRUE),
    ('Papelão',   'Papel e papelão', TRUE),
    ('Plástico',  'Plástico',        TRUE),
    ('Vidro',     'Vidro',           TRUE),
    ('Metal',     'Metal',           TRUE),
    ('Eletrônico','Resíduo eletrônico', TRUE),
    ('Rejeito',   'Não reciclável',  FALSE);

INSERT INTO destinacoes (nome, tipo, documento, cidade, estado, contato) VALUES
    ('Cooperativa Recicla Osasco', 'cooperativa', '11.111.111/0001-11', 'Osasco',    'SP', 'contato@reciclaosasco.org'),
    ('Recicladora Vale Verde',     'recicladora', '22.222.222/0001-22', 'Barueri',   'SP', '(11) 4000-2000'),
    ('Coop. Mãos que Reciclam',    'cooperativa', '33.333.333/0001-33', 'São Paulo', 'SP', 'maos@reciclam.org');

-- Coletas (mesmos dados mostrados na apresentação)
INSERT INTO coletas (data_coleta, ponto_id, usuario_id, destinacao_id, status, observacao) VALUES
    ('2025-10-01', 1, 1, NULL, 'Em andamento', 'Coleta realizada pela equipe'),
    ('2025-10-05', 2, 3, NULL, 'Pendente',     'Aguardando destinação'),
    ('2025-10-10', 3, 2, 2,    'Em andamento', 'Materiais separados'),
    ('2025-10-12', 1, 1, NULL, 'Em andamento', 'Sem ocorrências'),
    ('2025-10-15', 4, 4, NULL, 'Em andamento', 'Coleta em progresso'),
    ('2025-11-03', 2, 3, NULL, 'Em andamento', 'Coleta de novembro'),
    ('2025-11-18', 3, 2, NULL, 'Pendente',     'Aguardando retirada');

-- Itens das coletas (registrados enquanto a coleta está aberta;
-- depois de concluída, o trigger bloqueia alterações)
INSERT INTO itens_coleta (coleta_id, material_id, quantidade_kg) VALUES
    (1, 1, 35.50), (1, 3, 22.00), (1, 5, 8.40),
    (2, 2, 60.00), (2, 4, 18.75),
    (3, 1, 12.30), (3, 3, 40.10), (3, 4, 25.00),
    (4, 3, 15.00), (4, 5, 6.20),
    (5, 1, 20.00), (5, 2, 45.00), (5, 6, 3.50),
    (6, 3, 28.40), (6, 4, 10.00),
    (7, 1, 18.00), (7, 5, 4.80);

COMMIT;

-- Finaliza coletas pelo procedimento (gera auditoria e timestamp)
CALL sp_finalizar_destinacao(1, 1);
CALL sp_finalizar_destinacao(3, 2);
CALL sp_finalizar_destinacao(4, 1);
CALL sp_finalizar_destinacao(6, 3);

-- Resultado esperado em coletas 1 a 5 (igual ao print do pgAdmin):
--   1 Concluída | 2 Pendente | 3 Concluída | 4 Concluída | 5 Em andamento
