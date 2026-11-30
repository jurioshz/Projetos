# Ecommerce - Melhoria - Parametrização de Estoque Fictício

Chamado **GLPI 781309**.

| Parte | Período | Autor |
|---|---|---|
| 1 — Histórico | até 26/11/2026 | Giuliano |
| 2 — Desenvolvimento e versão final | 27/11 a 30/11/2026 | Julio |

## Parte 1 — Histórico (criada por Giuliano)

### Visão Geral

Projeto para melhorar o fluxo de parametrização de itens com estoque fictício nas integrações com Ecommerce (iFood, Instaleap e Salesforce/Backlogs).

Hoje, as solicitações de ajuste de estoque fictício chegam por e-mail e são tratadas manualmente pela TI em cada integração — um trabalho grande, delicado e muitas vezes demorado, dependente do volume de outras prioridades do time.

O objetivo é remover a dependência da TI para esses ajustes, permitindo que o próprio time responsável parametrize os itens.

#### Origem

Chamado GLPI 781309 — parametrização de itens com estoques fictícios nas integrações de Ecommerce.
Relacionado à pendência em Pendencias > 🛠️ Desenvolvimento / Sistema.

### Regra Importante

#### Abrangência

O ajuste de estoque fictício reflete para todas as lojas.
Criar regra loja a loja geraria uma quantidade exorbitante de regras — não é o ideal e está fora de escopo.

### Status Atual

- [x] E-mail enviado propondo duas abordagens (04/11/2026)
- [x] Retorno recebido — definição da abordagem
- [x] Definido o Cenário 2 — Parametrização via Query View (19/11/2026)
- [x] Especificação técnica das 4 queries
- [x] Início do desenvolvimento (26/11/2026) — tabelas + procedure NAGP_ALT_PRODFICTICIO
- [x] Continuação do desenvolvimento (27/11 a 30/11/2026) — ver seção **Desenvolvimento — Continuação**

#### Decisão (19/11/2026)

Foi definido o Cenário 2 — Parametrização via Query View. O time de Ecommerce fará os ajustes item a item (por PLU) diretamente pelas 4 queries, sem dependência da TI nem do time de Cadastros. O ajuste não reflete no cadastro do ERP, apenas nos relatórios/queries de listagem.

### Abordagens Propostas

Foram propostos dois cenários. ✅ Definido o Cenário 2 (Query View).

#### Cenário 1 — Parametrização direta no ERP (Cadastro do Produto)

O ajuste fica explicitamente no cadastro do produto, dentro do ERP, como um atributo do item.

| Aspecto | Detalhe |
|---|---|
| Responsável pelo ajuste | Time de Cadastros (responsáveis por alterações no ERP) |
| Dependência da TI | ❌ Não depende mais da TI |
| Logs | ✅ A própria aplicação grava logs de alteração |
| Visibilidade | ✅ Visualmente fácil de identificar o atributo no cadastro |
| Ponto de atenção | Passa a depender de solicitação ao time de Cadastros |

#### Cenário 2 — Parametrização via Query View (DEFINIDO)

Seriam disponibilizadas 4 queries para ajustes pontuais item a item, utilizadas pelo próprio time de Ecommerce.

| # | Query | Função |
|---|---|---|
| 1 | Adicionar Item | Inclui item na regra de estoque fictício, por PLU |
| 2 | Remover Item | Remove item da regra de estoque fictício, por PLU |
| 3 | Listar Itens | Lista todos os itens dentro da regra |
| 4 | Log de Alterações | Histórico de alterações |

| Aspecto | Detalhe |
|---|---|
| Responsável pelo ajuste | Próprio time de Ecommerce |
| Dependência da TI | ❌ Não depende da TI nem do time de Cadastros |
| Reflexo no ERP | ❌ Não reflete no cadastro do ERP, nem visualmente |
| Visibilidade | Apenas nos relatórios (query de listagem) |

#### Comparativo Rápido

| Critério | Cenário 1 (ERP) | Cenário 2 (Query View) |
|---|---|---|
| Independe da TI | ✅ | ✅ |
| Independe do time de Cadastros | ❌ | ✅ |
| Visível no cadastro do produto | ✅ | ❌ |
| Logs de alteração | ✅ | ✅ |
| Executado por | Time de Cadastros | Time de Ecommerce |

### E-mail Enviado (04/11/2026)

Conteúdo do e-mail

### Mecanismo Atual do Estoque Fictício

#### Campo/estrutura que dirige o estoque fictício

O estoque fictício não é um campo único no cadastro — hoje é controlado pela tabela de-para NAGT_DEPARA_STOCK_IEAP. Itens presentes nessa tabela têm o estoque mascarado nas views de catálogo das integrações. As 4 queries do Cenário 2 vão operar (incluir/remover/listar/logar) sobre essa tabela, por PLU.

Como cada integração consome a tabela hoje:

| Integração | Objeto que lê NAGT_DEPARA_STOCK_IEAP | Efeito do item estar na tabela |
|---|---|---|
| Instaleap | NAGV_IEAP_CATALOGO_BASE / _ALTERADOS / _NOVOS | Estoque enviado = 1000 (BASE) ou NULL (ALTERADOS) — mascara estoque real |
| Backlgrs / Salesforce | NAGV_BKLGRS_CATALOGO / _FULL | Campo PERPETUO = 1 — CRM ignora estoque p/ disponibilidade |
| iFood | (sem nota técnica no Vault — confirmar objeto/view de catálogo) | A confirmar — validar se também lê a mesma tabela |

#### Ponto de atenção — iFood

As integrações Instaleap e Backlgrs/Salesforce estão mapeadas e leem a NAGT_DEPARA_STOCK_IEAP. A integração iFood é citada no escopo do chamado, mas não há objeto documentado no Vault. Antes de fechar a especificação, confirmar se o iFood consome a mesma tabela/de-para ou tem mecanismo próprio — isso define se as 4 queries cobrem as 3 integrações ou se há trabalho adicional.

### Integrações Dependentes (resumo)

- 2 integrações confirmadas compartilham a mesma origem (NAGT_DEPARA_STOCK_IEAP): Instaleap e Backlgrs/Salesforce. Como as views dessas integrações já leem a tabela, as 4 queries propagam automaticamente para ambas, sem alteração nas views de catálogo existentes.
- 1 integração a confirmar: iFood.
- Abrangência: o ajuste reflete para todas as lojas (regra de escopo já definida).

### Estimativa de Tempo — Criação das Views/Queries

#### Premissa

A tabela base NAGT_DEPARA_STOCK_IEAP já existe e já é consumida pelas integrações, o que reduz bastante o esforço. O log de alterações é o item de maior esforço (exige tabela de histórico + trigger/auditoria).

| # | Query | Objeto | Complexidade | Estimativa |
|---|---|---|---|---|
| 3 | Listar Itens | View SELECT sobre a tabela (PLU, descrição, data) | Baixa | ~0,5 dia |
| 1 | Adicionar Item (por PLU) | DML INSERT + validação de PLU existente / duplicidade | Média | ~0,5 dia |
| 2 | Remover Item (por PLU) | DML DELETE + validação de existência | Baixa | ~0,5 dia |
| 4 | Log de Alterações | Tabela de histórico + trigger/auditoria na tabela base + query de leitura | Alta | ~1,5 dia |
| — | Testes e homologação (Instaleap + Backlgrs) | Validar reflexo do mascaramento nas views de catálogo | — | ~1 dia |

#### Resumo da estimativa

≈ 4 dias úteis de desenvolvimento + homologação para as 4 queries, considerando a tabela base já existente e cobrindo Instaleap e Backlgrs/Salesforce.
+1 a 2 dias caso a integração iFood precise de objeto próprio (a confirmar).

### Desenvolvimento — Iniciado (26/11/2026)

#### O que foi feito nesta sessão

Iniciamos o desenvolvimento do Cenário 2. Em vez de manipular a NAGT_DEPARA_STOCK_IEAP diretamente, a solução ganhou uma camada própria: uma tabela base de-para (NAGT_BASE_PRODFICTICIO), uma tabela de log (NAGT_LOG_BASE_PRODFICTICIO), uma tabela de integrações (NAGT_INTEGRACOES) e uma procedure única (NAGP_ALT_PRODFICTICIO) que faz Inserir/Deletar e grava o log, respeitando cada integração.

Arquitetura decidida — 4 funções do Cenário 2:

| # | Função | Como é atendida |
|---|---|---|
| 1 | Adicionar Item (por PLU) | NAGP_ALT_PRODFICTICIO(seqproduto, integracao, 'Inserir') |
| 2 | Remover Item (por PLU) | NAGP_ALT_PRODFICTICIO(seqproduto, integracao, 'Deletar') |
| 3 | Listar Itens | SELECT sobre NAGT_BASE_PRODFICTICIO |
| 4 | Log de Alterações | SELECT sobre NAGT_LOG_BASE_PRODFICTICIO |

#### Tabelas criadas

```sql
-- Tabela de-para (base): item x integração
CREATE TABLE NAGT_BASE_PRODFICTICIO (
  SEQPRODUTO NUMBER(14),
  INTEGRACAO VARCHAR2(100)
);

-- Tabela de log: histórico de alterações
CREATE TABLE NAGT_LOG_BASE_PRODFICTICIO (
  DTALOG     DATE,
  USUARIO    VARCHAR2(1000),
  INTEGRACAO VARCHAR2(100),
  OPERACAO   VARCHAR2(100),
  SEQPRODUTO NUMBER(14)
);

-- Tabela de integrações (lista de destinos: iFood, Instaleap, Salesforce/Backlgrs)
CREATE TABLE NAGT_INTEGRACOES (
  INTEGRACAO VARCHAR2(100)
);
-- Popular manualmente:
-- SELECT * FROM NAGT_INTEGRACOES FOR UPDATE;
```

#### Procedure NAGP_ALT_PRODFICTICIO

Recebe (seqproduto, tipoIntegracao, operacao). O parâmetro de integração é opcional: via NVL, se vier NULL aplica a todas as integrações da NAGT_INTEGRACOES; se vier preenchido, aplica só àquela. Captura o usuário via SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER') e grava o log a cada iteração.

```sql
CREATE OR REPLACE PROCEDURE NAGP_ALT_PRODFICTICIO (
  psSeqproduto     NUMBER,
  psTipoIntegracao VARCHAR2,
  psOperacao       VARCHAR2
) IS
  psUsuario VARCHAR2(1000);
BEGIN
  FOR i IN (SELECT * FROM NAGT_INTEGRACOES X
            WHERE X.INTEGRACAO = NVL(psTipoIntegracao, X.INTEGRACAO))
  LOOP
    IF psOperacao = 'Inserir' THEN
      INSERT INTO NAGT_BASE_PRODFICTICIO VALUES (psSeqproduto, i.integracao);
    ELSE
      DELETE FROM NAGT_BASE_PRODFICTICIO X
      WHERE X.SEQPRODUTO = psSeqproduto
        AND X.INTEGRACAO = i.integracao;
    END IF;

    -- Captura o usuário logado na sessão
    SELECT SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER')
      INTO psUsuario
      FROM DUAL;

    -- Grava o log
    INSERT INTO NAGT_LOG_BASE_PRODFICTICIO
    VALUES (SYSDATE, psUsuario, i.integracao, psOperacao, psSeqproduto);

    COMMIT;
  END LOOP;
END;
```

#### Como chamar

```sql
-- No PL/SQL (bloco anônimo)
BEGIN
  NAGP_ALT_PRODFICTICIO(5500, 'IFood', 'Deletar');
END;

-- Direto na view/console
EXECUTE NAGP_ALT_PRODFICTICIO(5500, 'IFood', 'Deletar');
```

#### Pendente — ajuste nas integrações

##### Ajustar as 3 integrações

Cada integração (iFood, Instaleap, Salesforce/Backlgrs) deve passar a respeitar o campo INTEGRACAO da nova base NAGT_BASE_PRODFICTICIO, olhando a respectiva integração — e não mais só a presença genérica na NAGT_DEPARA_STOCK_IEAP. Isso permite mascarar o estoque por integração em vez de tudo-ou-nada.

##### Teste da view no ERP

Para validar o bind na view do ERP: SELECT :LS1 AA FROM DUAL. Se retornar NULL, a proc já está OK para chamada pela view.

#### Pontos de atenção resolvidos (26/11/2026)

- ✅ OPERACAO ampliada para VARCHAR2(100) — não trunca mais 'Inserir' / 'Deletar'.
- ✅ SEQPRODUTO no log — coluna adicionada como última da NAGT_LOG_BASE_PRODFICTICIO e incluída no INSERT da proc.

#### Pontos de atenção ainda abertos

- Validações ausentes — a proc não valida se o PLU/seqproduto existe nem duplicidade no Inserir. Avaliar IF NOT EXISTS/constraint única. → ✅ resolvido na Parte 2
- COMMIT dentro do loop — commit por iteração; se uma integração falhar no meio, as anteriores já estão confirmadas (sem atomicidade). Avaliar commit único ao final. → ✅ resolvido na Parte 2

---

## Parte 2 — Desenvolvimento e versão final (criada por Julio)

> Versão final do desenvolvimento (30/11/2026). Chamado **GLPI 781309**.

### Visão geral

O time de Ecommerce passa a ligar e desligar o estoque fictício sozinho, por PLU e por integração, pelo Consinco (Query View), sem depender da TI nem do time de Cadastros.

- **Estoque fictício:** produtos (açougue, padaria, frios...) que são enviados aos apps como "sempre disponíveis", independente do estoque real.
- **Antes:** a lista ficava na tabela `NAGT_DEPARA_STOCK_IEAP` (286 produtos), mantida pela TI por e-mail, "tudo ou nada" para todas as integrações.
- **Agora:** tabela própria `NAGT_BASE_PRODFICTICIO` (PLU × integração), alimentada pela Query View.
- **Abrangência:** vale para todas as lojas (regra loja a loja fora de escopo).

### Escopo final

| Integração | Situação | Views alteradas |
|---|---|---|
| Salesforce (Backlgrs) | Migrada para a base nova | `NAGV_BKLGRS_CATALOGO` |
| 99Food | Migrada para a base nova | `NAGV_99FOOD_CATALOGO`, `NAGV_99FOOD_MIXTER_CATALOGO` |
| iFood | Regra nova criada nas views do iFood | `NAGV_INTEGRACAOECOMM_V4`, `NAGV_INTEGRACAOMIXTERECOMM_V3` |
| Instaleap | **Fora do escopo** — continua lendo a DEPARA, mantida pela TI | nenhuma |

- `NAGT_INTEGRACOES` contém: **IFood, 99Food, Backlgrs**.
- `NAGV_BKLGRS_CATALOGO_FULL` não usa a DEPARA (não precisou alterar).
- A DEPARA continua sendo lida pelas 3 views da Instaleap e pela `NAGV_TESTE_CIPOLLA`.

### Arquitetura

```mermaid
flowchart TD
    T([Time de Ecommerce])
    T --> Q1[Query 1 · Adicionar/Remover]
    T --> Q2[Query 2 · Log de Alterações]
    T --> Q3[Query 3 · Itens na Regra]
    Q1 --> P[NAGP_ALT_PRODFICTICIO]
    I[(NAGT_INTEGRACOES)] --> P
    P --> B[(NAGT_BASE_PRODFICTICIO)]
    P --> L[(NAGT_LOG_BASE_PRODFICTICIO)]
    L --> Q2
    B --> Q3
    B --> S[Salesforce · PERPETUO = 1]
    B --> N[99Food · estoque 1000]
    B --> F[iFood · estoque 10000 hora par / 5000 hora ímpar + data SYSDATE]
```

### Tabelas

```sql
-- de-para: item x integracao
NAGT_BASE_PRODFICTICIO (SEQPRODUTO NUMBER(14), INTEGRACAO VARCHAR2(100))

-- log
NAGT_LOG_BASE_PRODFICTICIO (DTALOG DATE, USUARIO VARCHAR2(1000), INTEGRACAO VARCHAR2(100), OPERACAO VARCHAR2(20), SEQPRODUTO NUMBER(14))

-- integracoes (IFood, 99Food, Backlgrs)
NAGT_INTEGRACOES (INTEGRACAO VARCHAR2(100))
```

- `OPERACAO` ampliada de `VARCHAR2(1)` para `VARCHAR2(20)` ('Inserir'/'Deletar' davam ORA-12899).

### Procedure final — NAGP_ALT_PRODFICTICIO

```sql
CREATE OR REPLACE PROCEDURE NAGP_ALT_PRODFICTICIO (psSeqproduto NUMBER, psTipoIntegracao VARCHAR2, psOperacao VARCHAR2) IS

 psUsuario VARCHAR2(1000);
 vnExiste NUMBER;

BEGIN

  -- Valida se o PLU existe no cadastro (Inserir e Deletar)
  select count(1)
  into vnExiste
  from MAP_PRODUTO X
  where X.SEQPRODUTO = psSeqproduto;
  
  -- PLU nao existe: nao faz nada
  IF vnExiste = 0 THEN
  NULL;
  
  ELSE
  
  FOR i IN (SELECT * FROM NAGT_INTEGRACOES X WHERE X.INTEGRACAO = NVL(psTipoIntegracao, X.INTEGRACAO) )
    
  LOOP
  
  IF psOperacao = 'Inserir' THEN
  -- Insere na tabela depara (so se ainda nao existir)
  INSERT INTO NAGT_BASE_PRODFICTICIO (SEQPRODUTO, INTEGRACAO)
  select psSeqproduto, i.integracao
  from dual
  where not exists (select 1
  from NAGT_BASE_PRODFICTICIO X
  where X.SEQPRODUTO = psSeqproduto
  and X.INTEGRACAO = i.integracao);
  
  ELSE
    DELETE FROM NAGT_BASE_PRODFICTICIO X WHERE X.SEQPRODUTO = psSeqproduto AND X.INTEGRACAO = i.integracao;
  
  END IF;
  
  
  -- Captura o usuario
  
    SELECT SYS_CONTEXT ('USERENV','CLIENT_IDENTIFIER')
    INTO psUsuario
    FROM DUAL;

  -- Insere na tabela de log
  
  INSERT INTO NAGT_LOG_BASE_PRODFICTICIO VALUES (SYSDATE, psUsuario , i.integracao, psOperacao, psSeqProduto);
  
  END LOOP;
  
  -- Commit unico no final
  COMMIT;
  
  END IF;
  
END;
```

**O que mudou em relação à versão de 26/11:**

| Mudança | Motivo |
|---|---|
| Validação do PLU (Inserir e Deletar), sem erro ORA: se não existe, cai no `NULL` | Mensagem amigável na Query View em vez de erro |
| `NOT EXISTS` no insert | Não duplicar o PLU na mesma integração |
| `COMMIT` único fora do loop | Não gravar alteração pela metade |
| Log grava toda execução | Registrar quantas vezes e quem mexeu, mesmo sem mudança na base |

### Query Views (Consinco)

3 consultas em vez de 4 (Adicionar e Remover viraram uma só).

| # | Nome | Parâmetros |
|---|---|---|
| 1 | Ecommerce - Estoque Fictício - Adicionar/Remover Item | NR1 = PLU, LS1 = Integração, LS2 = Operação |
| 2 | Ecommerce - Estoque Fictício - Log de Alterações | DT1, DT2 |
| 3 | Ecommerce - Estoque Fictício - Itens na Regra | LS1 = Integração |

**Parâmetros:**

```sql
-- LS1 = integracao (Literal, Tipo IN): uma integracao retorna o nome; "Tudo" retorna NULL e a proc aplica a todas
select X.INTEGRACAO
from NAGT_INTEGRACOES X
order by X.INTEGRACAO

-- LS2 = operacao (Literal, SEM Tipo IN: NULL cairia no Deletar)
select 'Inserir' from dual
union all
select 'Deletar' from dual

-- NR1 = PLU (Numerico)
```

> Não dá para selecionar duas integrações: ou é uma, ou é Tudo.

#### Query 1 — Adicionar/Remover

A TOTVS só aceita consulta que termina com SELECT: executa a proc e termina com um select que devolve a mensagem.

C5
```sql
EXECUTE NAGP_ALT_PRODFICTICIO(:NR1, :LS1, :LS2);
select case when (select count(1) from MAP_PRODUTO X where X.SEQPRODUTO = :NR1) = 1
then 'Produto ' || case when :LS2 = 'Inserir' then 'inserido' else 'removido' end || ' com sucesso'
else 'Codigo nao existe' end RESULTADO
from dual
```

Oracle
```sql
BEGIN
NAGP_ALT_PRODFICTICIO(5500, 'IFood', 'Inserir');
END;
/
select case when (select count(1) from MAP_PRODUTO X where X.SEQPRODUTO = 5500) = 1
then 'Produto ' || case when 'Inserir' = 'Inserir' then 'inserido' else 'removido' end || ' com sucesso'
else 'Codigo nao existe' end RESULTADO
from dual
```

#### Query 2 — Log de Alterações

C5
```sql
select X.DTALOG,
X.USUARIO,
X.SEQPRODUTO PLU,
Y.DESCCOMPLETA DESCRICAO,
X.INTEGRACAO,
X.OPERACAO
from NAGT_LOG_BASE_PRODFICTICIO X, MAP_PRODUTO Y
where Y.SEQPRODUTO(+) = X.SEQPRODUTO
and trunc(X.DTALOG) between :DT1 and :DT2
order by X.DTALOG desc
```

Oracle
```sql
select X.DTALOG,
X.USUARIO,
X.SEQPRODUTO PLU,
Y.DESCCOMPLETA DESCRICAO,
X.INTEGRACAO,
X.OPERACAO
from NAGT_LOG_BASE_PRODFICTICIO X, MAP_PRODUTO Y
where Y.SEQPRODUTO(+) = X.SEQPRODUTO
and trunc(X.DTALOG) between to_date('01/11/2026', 'dd/mm/yyyy') and to_date('30/11/2026', 'dd/mm/yyyy')
order by X.DTALOG desc
```

#### Query 3 — Itens na Regra

C5
```sql
select X.SEQPRODUTO PLU,
Y.DESCCOMPLETA DESCRICAO,
X.INTEGRACAO
from NAGT_BASE_PRODFICTICIO X, MAP_PRODUTO Y
where Y.SEQPRODUTO(+) = X.SEQPRODUTO
and X.INTEGRACAO = NVL(:LS1, X.INTEGRACAO)
order by X.SEQPRODUTO, X.INTEGRACAO
```

Oracle
```sql
select X.SEQPRODUTO PLU,
Y.DESCCOMPLETA DESCRICAO,
X.INTEGRACAO
from NAGT_BASE_PRODFICTICIO X, MAP_PRODUTO Y
where Y.SEQPRODUTO(+) = X.SEQPRODUTO
and X.INTEGRACAO = NVL(NULL, X.INTEGRACAO)
order by X.SEQPRODUTO, X.INTEGRACAO
```

### Migração — carga inicial

Antes de trocar as views, os 286 itens da DEPARA foram copiados para a base nova (Backlgrs e 99Food), senão perderiam o fictício na hora da troca. Feito direto na tabela, sem a proc, para não gerar 286 logs.

```sql
INSERT INTO NAGT_BASE_PRODFICTICIO (SEQPRODUTO, INTEGRACAO)
select distinct X.SEQPRODUTO, 'Backlgrs'
from NAGT_DEPARA_STOCK_IEAP X
where not exists (select 1
from NAGT_BASE_PRODFICTICIO Y
where Y.SEQPRODUTO = X.SEQPRODUTO
and Y.INTEGRACAO = 'Backlgrs');
-- mesma carga para '99Food'
```

- iFood **não** recebeu carga: nunca leu a DEPARA (carga mudaria o comportamento).
- Conferência: a base nova ficou igual à DEPARA, então a troca foi invisível para o cliente.

```sql
select 'So na base nova' ONDE, X.SEQPRODUTO
from NAGT_BASE_PRODFICTICIO X
where X.INTEGRACAO = 'Backlgrs'
and not exists (select 1
from NAGT_DEPARA_STOCK_IEAP Y
where Y.SEQPRODUTO = X.SEQPRODUTO)
union all
select 'So na DEPARA' ONDE, Y.SEQPRODUTO
from NAGT_DEPARA_STOCK_IEAP Y
where not exists (select 1
from NAGT_BASE_PRODFICTICIO X
where X.SEQPRODUTO = Y.SEQPRODUTO
and X.INTEGRACAO = 'Backlgrs')
```

### Alterações nas views (de / para)

Mudou só a origem da lista. Regras de categoria e de loja (ex.: Rotisserie só na loja 57, pedido Giovanna 11/09/26) ficaram como estavam.

#### NAGV_BKLGRS_CATALOGO — PERPETUO = 1 (2 linhas)

De:
```sql
WHEN C.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA')   AND EXISTS (SELECT 1 FROM NAGT_DEPARA_STOCK_IEAP DP WHERE DP.SEQPRODUTO = S.SEQPRODUTO) THEN 1
WHEN C.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA', 'ROTISSERIE') AND EXISTS (SELECT 1 FROM NAGT_DEPARA_STOCK_IEAP DP WHERE DP.SEQPRODUTO = S.SEQPRODUTO) AND S.NROEMPRESA = 57 THEN 1
```

Para:
```sql
WHEN C.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA')   AND EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = S.SEQPRODUTO AND DP.INTEGRACAO = 'Backlgrs') THEN 1
WHEN C.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA', 'ROTISSERIE') AND EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = S.SEQPRODUTO AND DP.INTEGRACAO = 'Backlgrs') AND S.NROEMPRESA = 57 THEN 1
```

#### NAGV_99FOOD_CATALOGO — estoque 1000 (2 linhas)

De:
```sql
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA')   AND EXISTS (SELECT 1 FROM NAGT_DEPARA_STOCK_IEAP DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO) OR X.SEQPRODUTO IN (24655, 260221) THEN 1000
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA', 'ROTISSERIE') AND EXISTS (SELECT 1 FROM NAGT_DEPARA_STOCK_IEAP DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO) AND X.NROEMPRESA = 57 THEN 1000
```

Para:
```sql
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA')   AND EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = '99Food') OR X.SEQPRODUTO IN (24655, 260221) THEN 1000
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS', 'PEIXARIA', 'ROTISSERIE') AND EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = '99Food') AND X.NROEMPRESA = 57 THEN 1000
```

#### NAGV_99FOOD_MIXTER_CATALOGO — estoque 1000 (1 linha)

De:
```sql
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS')   AND EXISTS (SELECT 1 FROM NAGT_DEPARA_STOCK_IEAP DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO) THEN 1000
```

Para:
```sql
WHEN Z.CATEGORIAN1 IN ('AÇOUGUE', 'PADARIA', 'FRIOS E LATICINIOS')   AND EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = '99Food') THEN 1000
```

#### iFood

O iFood não lia a DEPARA. O fictício dele fica na `MADV_ESTOQUE_ECM_V2` (hora par 10000 / ímpar 5000, por produtos relacionados, loja 57 e figurinhas). Não foi alterada porque também alimenta o 99Food (o item vazaria). A regra foi colocada direto nas views do iFood, com a mesma lógica, sem restrição de categoria.

##### NAGV_INTEGRACAOECOMM_V4 — estoque

De:
```sql
CASE WHEN E.QTDESTOQUE < 0 THEN 0 ELSE E.QTDESTOQUE END AS QTD_ESTOQUE_ATUAL,
```

Para:
```sql
CASE WHEN EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = 'IFood')
THEN CASE WHEN MOD(TO_NUMBER(TO_CHAR(SYSDATE, 'HH')),2) = 0 THEN 10000 ELSE 5000 END
ELSE CASE WHEN E.QTDESTOQUE < 0 THEN 0 ELSE E.QTDESTOQUE END END AS QTD_ESTOQUE_ATUAL,
```

##### NAGV_INTEGRACAOECOMM_V4 — data

De:
```sql
GREATEST(E.DTAHORULTMOVTOESTQ,
Y.DTAHORALTERACAO,
CONSINCO.NAGF_BUSCAULTALTPRECO(X.SEQPRODUTO, X.NROEMPRESA, X.NROSEGMENTO, X.QTDEMBALAGEM)
) DT_ULTIMA_ALTERACAO,
```

Para:
```sql
CASE WHEN EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = 'IFood') THEN SYSDATE
ELSE GREATEST(E.DTAHORULTMOVTOESTQ,
Y.DTAHORALTERACAO,
CONSINCO.NAGF_BUSCAULTALTPRECO(X.SEQPRODUTO, X.NROEMPRESA, X.NROSEGMENTO, X.QTDEMBALAGEM)
) END DT_ULTIMA_ALTERACAO,
```

##### NAGV_INTEGRACAOMIXTERECOMM_V3 — estoque

De:
```sql
CASE WHEN E.QTDESTOQUE < 0 THEN 0 ELSE E.QTDESTOQUE END AS QTD_ESTOQUE_ATUAL,
```

Para:
```sql
CASE WHEN EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = 'IFood')
THEN CASE WHEN MOD(TO_NUMBER(TO_CHAR(SYSDATE, 'HH')),2) = 0 THEN 10000 ELSE 5000 END
ELSE CASE WHEN E.QTDESTOQUE < 0 THEN 0 ELSE E.QTDESTOQUE END END AS QTD_ESTOQUE_ATUAL,
```

##### NAGV_INTEGRACAOMIXTERECOMM_V3 — data

De:
```sql
TO_DATE(GREATEST(E.DTAHORULTMOVTOESTQ,
Y.DTAHORALTERACAO,
CONSINCO.NAGF_BUSCAULTALTPRECO(X.SEQPRODUTO, X.NROEMPRESA, X.NROSEGMENTO, X.QTDEMBALAGEM)
), 'DD/MM/RRRR') DT_ULTIMA_ALTERACAO,
```

Para:
```sql
TO_DATE(CASE WHEN EXISTS (SELECT 1 FROM NAGT_BASE_PRODFICTICIO DP WHERE DP.SEQPRODUTO = X.SEQPRODUTO AND DP.INTEGRACAO = 'IFood') THEN SYSDATE
ELSE GREATEST(E.DTAHORULTMOVTOESTQ,
Y.DTAHORALTERACAO,
CONSINCO.NAGF_BUSCAULTALTPRECO(X.SEQPRODUTO, X.NROEMPRESA, X.NROSEGMENTO, X.QTDEMBALAGEM)
) END, 'DD/MM/RRRR') DT_ULTIMA_ALTERACAO,
```

### Testes

| Teste | Resultado |
|---|---|
| Inserir 2x o mesmo PLU | 1 linha só (NOT EXISTS) |
| Tudo (NULL) | gravou em todas as integrações sem duplicar |
| LS1 uma integração / Tudo | nome / NULL |
| PLU 999999999 | "Codigo nao existe", nada gravado |
| Inserir / Deletar pela Query 1 | "Produto inserido/removido com sucesso" |
| Salesforce, PLU 79 (açougue) | PERPETUO 0 → 1 → 0 |
| 99Food normal e Mixter, PLU 254462 | estoque real → 1000 → real |
| iFood V4 e Mixter V3, PLU 254462 | estoque real → 10000 com data atual → real |

PLUs de teste (5500 etc.) removidos da base ao final.

### Pendências

- [ ] Liberar as 3 Query Views para o time de Ecommerce
- [ ] Confirmar que o USUARIO aparece no log com o login do Ecommerce (nos testes veio vazio no login da Consinco)
- [ ] Avisar: a DEPARA continua valendo só para a Instaleap (com a TI); Salesforce, 99Food e iFood pela Query View
- [ ] Alinhar regra de categorias com o Ecommerce (Salesforce e 99Food: só Açougue, Padaria, Frios, Peixaria; iFood: qualquer categoria)

### Links

- Chamado: GLPI 781309
- Integrações: iFood · 99Food · Salesforce/Backlogs

---

## Notas da revisão

> **Observações feitas ao organizar, não aplicadas no código**
>
> - Na procedure, qualquer operação diferente de `'Inserir'`, inclusive vazia, **apaga** o item. Um `ELSIF psOperacao = 'Deletar'` evita isso.
> - A coluna `OPERACAO` aparece como `VARCHAR2(100)` na Parte 1 e `VARCHAR2(20)` na Parte 2. Vale conferir no banco.
