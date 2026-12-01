-- 06 - Dados de teste
-- Fica tudo entre BEGIN e COMMIT: se der erro em algum, nada é gravado.

BEGIN;

INSERT INTO usuarios (nome, email, telefone) VALUES
    ('Ana Souza',      'ana.souza@ecorastreio.com',      '(11) 98888-1001'),
    ('Bruno Lima',     'bruno.lima@ecorastreio.com',     '(11) 98888-1002'),
    ('Carla Mendes',   'carla.mendes@ecorastreio.com',   '(11) 98888-1003'),
    ('Diego Oliveira', 'diego.oliveira@ecorastreio.com', '(11) 98888-1004');

INSERT INTO pontos_coleta (nome, endereco, bairro, cidade) VALUES
    ('Ecoponto Centro',       'Rua da Estação, 100', 'Centro',      'Osasco'),
    ('Ecoponto Jardim Bela',  'Av. das Flores, 450', 'Jardim Bela', 'Osasco'),
    ('Escola Verde',          'Rua Projetada, 25',   'Vila Yara',   'Osasco'),
    ('Condomínio Parque Sul', 'Rua dos Ipês, 800',   'Butantã',     'São Paulo');

INSERT INTO materiais (nome, categoria) VALUES
    ('Papel',      'Papel e papelão'),
    ('Papelão',    'Papel e papelão'),
    ('Plástico',   'Plástico'),
    ('Vidro',      'Vidro'),
    ('Metal',      'Metal'),
    ('Eletrônico', 'Resíduo eletrônico'),
    ('Rejeito',    'Não reciclável');

INSERT INTO destinacoes (nome, tipo, cidade) VALUES
    ('Cooperativa Recicla Osasco', 'cooperativa', 'Osasco'),
    ('Recicladora Vale Verde',     'recicladora', 'Barueri'),
    ('Coop. Mãos que Reciclam',    'cooperativa', 'São Paulo');

INSERT INTO coletas (ponto_id, usuario_id, destinacao_id, data_coleta, status, observacao) VALUES
    (1, 1, NULL, '2025-10-01', 'Em andamento', 'Coleta realizada pela equipe'),
    (2, 3, NULL, '2025-10-05', 'Pendente',     'Aguardando destinação'),
    (3, 2, 2,    '2025-10-10', 'Em andamento', 'Materiais separados'),
    (1, 1, NULL, '2025-10-12', 'Em andamento', 'Sem ocorrências'),
    (4, 4, NULL, '2025-10-15', 'Em andamento', 'Coleta em progresso'),
    (2, 3, NULL, '2025-11-03', 'Em andamento', 'Coleta de novembro'),
    (3, 2, NULL, '2025-11-18', 'Pendente',     'Aguardando retirada');

INSERT INTO itens_coleta (coleta_id, material_id, quantidade_kg) VALUES
    (1, 1, 35.50), (1, 3, 22.00), (1, 5, 8.40),
    (2, 2, 60.00), (2, 4, 18.75),
    (3, 1, 12.30), (3, 3, 40.10), (3, 4, 25.00),
    (4, 3, 15.00), (4, 5, 6.20),
    (5, 1, 20.00), (5, 2, 45.00), (5, 6, 3.50),
    (6, 3, 28.40), (6, 4, 10.00),
    (7, 1, 18.00), (7, 5, 4.80);

COMMIT;

-- Concluindo algumas coletas pela procedure (o trigger grava a auditoria)
CALL sp_finalizar_destinacao(1, 1);
CALL sp_finalizar_destinacao(3, 2);
CALL sp_finalizar_destinacao(4, 1);
CALL sp_finalizar_destinacao(6, 3);
