# EcoRastreio

Projeto da A3 de Banco de Dados (Anhembi Morumbi), tema **Soluções em Banco de Dados para Sustentabilidade**. Escopo: *Smart Reciclagem*.

Feito por **Victor Valentim Castro**.

## A ideia

Quem trabalha com coleta seletiva costuma anotar tudo em planilha, caderno ou WhatsApp. Aí fica difícil responder coisas simples, tipo "quanto de plástico a gente coletou esse mês?" ou "pra onde foi aquele lote?".

O EcoRastreio é um banco em PostgreSQL que guarda cada coleta: onde foi, quem fez, quais materiais, quantos kg e pra onde o material foi.

## O banco

![DER](docs/der.png)

| Tabela | O que guarda |
|---|---|
| `usuarios` | quem faz as coletas |
| `pontos_coleta` | ecopontos, escolas, condomínios |
| `materiais` | papel, plástico, vidro, metal... |
| `destinacoes` | cooperativas e recicladoras |
| `coletas` | cada coleta feita |
| `itens_coleta` | os materiais de cada coleta e o peso em kg |
| `auditoria_coletas` | histórico de mudança de status (o trigger preenche) |

**Normalização (3FN):** cada material da coleta fica numa linha de `itens_coleta` (1FN), essa tabela só guarda o peso (2FN) e os dados de ponto, usuário e destino ficam nas tabelas deles, a coleta só guarda o id (3FN).

**Regras que o banco garante sozinho:**

- peso tem que ser maior que zero (`CHECK`)
- coleta só pode ser **Concluída** se tiver destino (`CHECK`)
- o mesmo material não repete na mesma coleta (`PRIMARY KEY`)
- e-mail não repete (`UNIQUE`)
- não dá pra usar ponto ou usuário que não existe (`FOREIGN KEY`)
- coleta concluída não aceita mais itens (trigger)

## Arquivos

```
sql/
  00_criar_banco.sql            cria o banco
  01_tabelas.sql                tabelas e regras
  02_indices.sql                índices
  03_views.sql                  views dos relatórios
  04_triggers.sql               trigger de auditoria e de bloqueio
  05_procedures.sql             procedure que conclui a coleta
  06_dados_teste.sql            dados de teste
  07_consultas_relatorios.sql   consultas + testes de erro
  08_seguranca.sql              perfis de acesso e backup
executar_tudo.sql               roda do 01 ao 08 de uma vez
docs/                           DER, resultados, apresentação e relatório
```

## Como rodar

**No pgAdmin:** roda o `00_criar_banco.sql` no banco `postgres`. Depois abre o Query Tool no banco `ecorastreio` e roda os arquivos do 01 ao 08, em ordem.

**No psql:**

```
\i caminho/sql/00_criar_banco.sql
\c ecorastreio
\cd caminho/ecorastreio
\i executar_tudo.sql
```

No fim do `07` tem uns comandos comentados que **devem dar erro**. É só tirar o `--` pra ver as regras funcionando.

## Resultados

Com os dados de teste: **372,95 kg** registrados, 7 coletas, 4 concluídas e 57,1% com destino.

![Consultas](docs/resultados/resultado_relatorios.png)

![Regras](docs/resultados/resultado_regras.png)

## Segurança e backup

- `eco_leitura`: só vê as views de relatório
- `eco_operacao`: registra e atualiza coletas, mas não apaga nada
- a senha do `08_seguranca.sql` é só exemplo, tem que trocar

Backup com `pg_dump` e restauração num banco novo:

```
pg_dump -U postgres -F c -f ecorastreio.backup ecorastreio
createdb -U postgres ecorastreio_teste
pg_restore -U postgres -d ecorastreio_teste ecorastreio.backup
```

## Próximos passos

- testar com dados reais de uma cooperativa
- fazer uma tela simples pra registrar a coleta pelo celular
