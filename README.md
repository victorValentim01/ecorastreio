# EcoRastreio

Projeto da A3 de Banco de Dados (Anhembi Morumbi), tema **Soluções em Banco de Dados para Sustentabilidade**. Escolhi o escopo de *Smart Reciclagem*.

Feito por **Victor Valentim Castro**.

## A ideia

Quem trabalha com coleta seletiva normalmente anota tudo em planilha, caderno ou mensagem de WhatsApp. Funciona no dia a dia, mas na hora de responder perguntas simples, tipo "quanto de plástico a gente coletou esse mês?" ou "pra qual cooperativa foi aquele lote?", ninguém sabe ao certo.

O EcoRastreio é um banco de dados em PostgreSQL pra organizar isso. Cada coleta fica registrada com o ponto onde aconteceu, quem fez, quais materiais e quantos kg de cada um, e pra onde o material foi depois. A partir disso dá pra tirar relatórios por material, por ponto e por mês.

## Como o banco ficou

![DER](docs/der.png)

São 6 tabelas principais e 1 de auditoria:

- `usuarios`: quem usa o sistema ou faz as coletas
- `pontos_coleta`: os locais de coleta (ecopontos, escolas, condomínios...)
- `materiais`: papel, plástico, vidro, metal etc.
- `destinacoes`: cooperativas e recicladoras que recebem o material
- `coletas`: cada coleta feita
- `itens_coleta`: o que veio em cada coleta e quantos kg
- `auditoria_coletas`: histórico de mudanças, preenchido sozinho por trigger

A parte que deu mais trabalho foi a relação entre coleta e material. Uma coleta tem vários materiais e um material aparece em várias coletas, então criei a `itens_coleta` no meio, que guarda a quantidade.

### Normalização

Deixei o modelo na 3ª forma normal:

- **1FN:** guardar os materiais numa coluna só ("papel 10kg, plástico 5kg") não seria atômico. Por isso cada material virou uma linha em `itens_coleta`.
- **2FN:** `itens_coleta` só guarda o que depende da coleta + material juntos, que é a quantidade. Nome do material e data da coleta ficam nas tabelas deles.
- **3FN:** endereço do ponto, dados do usuário e da cooperativa não se repetem na coleta. A coleta só guarda os ids.

### Regras que o próprio banco garante

Preferi colocar as regras no banco em vez de deixar pra aplicação, assim não importa quem vai inserir os dados:

- quantidade tem que ser maior que zero (`CHECK`)
- o mesmo material não pode aparecer duas vezes na mesma coleta (`UNIQUE`)
- coleta só pode ser marcada como **Concluída** se tiver destino informado
- status só aceita Pendente, Em andamento, Concluída ou Cancelada
- data da coleta não pode ser no futuro
- e-mail de usuário não repete
- depois que a coleta é concluída, os itens dela não podem mais ser alterados (trigger)

## Arquivos

```
sql/
  00_criar_banco.sql            cria o banco
  01_tabelas.sql                tabelas, chaves e constraints
  02_indices.sql                índices
  03_views.sql                  views dos relatórios
  04_triggers.sql               triggers (data de atualização, auditoria e bloqueio)
  05_procedures.sql             procedure que finaliza a coleta
  06_dados_teste.sql            dados pra testar
  07_consultas_relatorios.sql   consultas dos indicadores + testes de erro
  08_seguranca.sql              usuários/perfis de acesso e backup
executar_tudo.sql               roda do 01 ao 08 de uma vez (pelo psql)
docs/                           DER, prints do pgAdmin, apresentação (pptx e pdf) e relatório
```

## Como rodar

Precisa do PostgreSQL 16 ou mais novo (o meu é o 18).

**No pgAdmin:** abre o Query Tool no banco `postgres`, roda o `00_criar_banco.sql`, dá refresh, abre um Query Tool novo no banco `ecorastreio` e roda os arquivos do 01 ao 08, nessa ordem.

**No psql (SQL Shell):**

```
\i 'caminho/para/sql/00_criar_banco.sql'
\c ecorastreio
\cd 'caminho/para/ecorastreio'
\i executar_tudo.sql
```

No final dos testes do arquivo 07 deixei comentados alguns comandos que **devem dar erro** (quantidade negativa, concluir sem destino etc.). É só descomentar pra ver as regras funcionando.

## Relatórios

As consultas estão no `07_consultas_relatorios.sql`. As principais:

- total de kg registrado
- kg por material (`vw_total_por_material`)
- coletas e kg por mês (`vw_resumo_mensal`)
- coletas e kg por ponto (`vw_coletas_por_ponto`)
- porcentagem de coletas que já têm destino

Com os dados de teste dá 372,95 kg no total, e o número bate somando por material, por ponto ou por mês.

Uma decisão que tomei: não calculei "CO₂ evitado". Pra isso precisaria de fatores de emissão confiáveis pra cada material, e eu não queria colocar número inventado. Os relatórios mostram só o que foi registrado.

### Rodando no pgAdmin

Prints do banco rodando no meu PostgreSQL 18, pelo pgAdmin:

![Tabela coletas no pgAdmin](docs/prints_pgadmin/01_tabela_coletas.jpg)

![JOIN entre as tabelas](docs/prints_pgadmin/02_join.jpg)

![Regra barrando coleta concluída sem destino](docs/prints_pgadmin/03_regra_sem_destino.jpg)

![Auditoria preenchida pelo trigger](docs/prints_pgadmin/04_auditoria.jpg)

## Segurança e backup

No `08_seguranca.sql` criei três perfis:

- `eco_leitura`: só vê as views de relatório
- `eco_operacao`: registra e atualiza coletas, mas não apaga nada
- `eco_admin`: acesso total

As senhas que estão no script são só de exemplo, tem que trocar.

Pra backup usei o `pg_dump`, e testei restaurar num banco novo:

```
pg_dump -U postgres -F c -f ecorastreio.backup ecorastreio
createdb -U postgres ecorastreio_teste
pg_restore -U postgres -d ecorastreio_teste ecorastreio.backup
```

## O que dá pra fazer depois

- testar com dados reais de uma cooperativa ou ecoponto
- fazer uma API e uma tela simples pra registrar coleta pelo celular
- colocar metas por ponto nos relatórios
