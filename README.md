# ♻️ EcoRastreio

**Sistema de gestão de reciclagem com banco de dados relacional (PostgreSQL)**

Projeto A3 da disciplina de Banco de Dados – Universidade Anhembi Morumbi
Tema: *Soluções em Banco de Dados para Sustentabilidade* – escopo **Smart Reciclagem**

Autor: **Victor Valentim Castro**

---

## 📌 O problema

Informações de coleta de recicláveis costumam ficar espalhadas em planilhas, formulários e anotações. Sem padronização, é difícil saber **quanto foi coletado**, **quais materiais predominam** e **para onde foram encaminhados**, o que prejudica relatórios, planejamento e prestação de contas.

## 💡 A solução

O EcoRastreio centraliza esses dados em um banco relacional que:

- cadastra usuários, pontos de coleta, materiais e organizações de destinação;
- registra cada coleta com os materiais e as quantidades em **kg**;
- controla o status (Pendente → Em andamento → Concluída) e o destino;
- gera relatórios e indicadores mensuráveis para cooperativas e gestores.

## 🗂️ Modelo de dados

![DER do EcoRastreio](docs/der.png)

| Tabela | Descrição |
|---|---|
| `usuarios` | Pessoas que operam o sistema ou realizam coletas |
| `pontos_coleta` | Locais de coleta (FK para o usuário responsável) |
| `materiais` | Tipos de material (papel, plástico, vidro, metal...) |
| `destinacoes` | Cooperativas e recicladoras que recebem os materiais |
| `coletas` | Cada evento de coleta (ponto, responsável, destino, status) |
| `itens_coleta` | Materiais e quantidades de cada coleta (relação N:N) |
| `auditoria_coletas` | Histórico de alterações, preenchido por trigger |

### Normalização (até a 3ª FN)

- **1FN** – todos os campos são atômicos; cada material de uma coleta fica em uma linha de `itens_coleta`.
- **2FN** – `itens_coleta` guarda apenas o que depende do vínculo coleta + material (`quantidade_kg`).
- **3FN** – dados de usuários, pontos, materiais e destinos ficam em suas próprias tabelas e não se repetem nas coletas.

### Regras de integridade

| Regra | Como é garantida |
|---|---|
| Quantidade sempre maior que zero | `CHECK (quantidade_kg > 0)` |
| Um material aparece uma vez por coleta | `UNIQUE (coleta_id, material_id)` |
| E-mail de usuário não se repete | `UNIQUE (email)` |
| Status só aceita valores válidos | `CHECK (status IN (...))` |
| Coleta concluída precisa ter destino | `CHECK (status <> 'Concluída' OR destinacao_id IS NOT NULL)` |
| Coleta não aponta para ponto/usuário inexistente | `FOREIGN KEY` |
| Itens de coleta fechada não podem ser alterados | trigger `trg_itens_coleta_fechada` |

## 📁 Estrutura do repositório

```
ecorastreio/
├── README.md
├── executar_tudo.sql            # roda os scripts 01 a 08 em ordem (psql)
├── sql/
│   ├── 00_criar_banco.sql       # CREATE DATABASE
│   ├── 01_tabelas.sql           # tabelas, PK, FK, UNIQUE, CHECK, NOT NULL
│   ├── 02_indices.sql           # índices de FKs e filtros
│   ├── 03_views.sql             # views de relatório
│   ├── 04_triggers.sql          # timestamp, auditoria e bloqueio
│   ├── 05_procedures.sql        # sp_finalizar_destinacao + função de total
│   ├── 06_dados_teste.sql       # dados de exemplo
│   ├── 07_consultas_relatorios.sql  # indicadores + testes de integridade
│   └── 08_seguranca.sql         # perfis de acesso, backup e monitoramento
└── docs/
    ├── der.png
    ├── pgadmin_coletas.png
    ├── apresentacao_ecorastreio.pdf
    ├── tabelas/                 # print de cada tabela com dados
    └── resultados/              # relatórios e testes de integridade
```

## ▶️ Como executar

Requisito: **PostgreSQL 14 ou superior** (testado no 16 e no 18).

### Pelo pgAdmin

1. Conectado ao banco `postgres`, abra o **Query Tool** e execute `sql/00_criar_banco.sql`.
2. Clique com o botão direito em **Databases → Refresh** e selecione o banco `ecorastreio`.
3. Abra um novo **Query Tool** no `ecorastreio` e execute, **nesta ordem**, os arquivos `01` a `08`.

### Pelo terminal (psql)

```bash
psql -U postgres -f sql/00_criar_banco.sql
psql -U postgres -d ecorastreio -f executar_tudo.sql
```

## 🖼️ Banco em funcionamento

Resultados reais da execução dos scripts no PostgreSQL:

![Coletas](docs/tabelas/tabela_coletas.png)
![Itens da coleta](docs/tabelas/tabela_itens_coleta.png)
![Integridade em ação](docs/resultados/ecorastreio_resultado_4.png)

Demais tabelas e consultas em [`docs/tabelas`](docs/tabelas) e [`docs/resultados`](docs/resultados).

## 📊 Relatórios e indicadores

Disponíveis em `sql/07_consultas_relatorios.sql`:

- massa total registrada (kg);
- kg por material (`vw_total_por_material`);
- coletas e kg por mês (`vw_resumo_mensal`);
- coletas e kg por ponto (`vw_coletas_por_ponto`);
- % de coletas com destinação registrada;
- quanto cada destinação recebeu, ranking de coletores, coletas em aberto e histórico de auditoria.

> Os indicadores mostram apenas dados efetivamente registrados. O projeto não estima CO₂ evitado sem fatores de emissão adequados.

## 🔐 Segurança e administração

- **Menor privilégio** – três perfis (`eco_leitura`, `eco_operacao`, `eco_admin`): quem só consulta enxerga apenas as views; o operador registra coletas, mas não apaga nada.
- **Transações** – a carga de dados usa `BEGIN/COMMIT`; a procedure `sp_finalizar_destinacao` valida tudo e, em caso de erro, nada é gravado.
- **Auditoria** – toda inserção, mudança de status e exclusão de coleta fica registrada em `auditoria_coletas`.
- **Backup e recuperação**:
  ```bash
  pg_dump -U postgres -F c -f ecorastreio.backup ecorastreio
  createdb -U postgres ecorastreio_teste
  pg_restore -U postgres -d ecorastreio_teste ecorastreio.backup
  ```
- **Monitoramento** – tamanho do banco (`pg_database_size`) e conexões ativas (`pg_stat_activity`).

## 🚀 Próximos passos

- Validar o fluxo com uma cooperativa ou ponto de coleta real.
- Testar com dados reais e evoluir os indicadores.
- Criar uma API/interface para registrar coletas pelo celular.
