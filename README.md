# ARMDD_26-27_1260527_1211883

Data mart de vendas (faturação) da More Rhythm, SA — Armazéns de Dados, Mestrado em Engenharia Informática (ISEP), 2026-2027.

## Metodologia Kimball

### 1. Processo de negócio
Vendas (faturação) a clientes, efetuadas pela More Rhythm, SA .

### 2. Granularidade (grain)
Uma linha da tabela de factos por **linha de fatura** (produto vendido a um cliente, numa fatura emitida por um funcionário). 

### 3. Dimensões

| Dimensão | Atributos / hierarquias | Estratégia SCD |
|---|---|---|
| `DimCustomers` | cliente, tipo de cliente; cidade, zona, país | Misto (Tipo 1 e 2) |
| `DimEmployees` | funcionário, cargo | Misto (Tipo 1 e 2) |
| `DimProducts` | produto, família, categoria, fornecedor, zona do fornecedor | Misto (Tipo 1 e 2) |
| `DimDate` | dia, semana (ISO), mês, trimestre, quadrimestre, semestre, ano; estação, fim-de-semana, último dia do mês; etiquetas únicas `year_month`, `year_quarter`, `year_week` | Tipo 0 (estática) |
| `DimCurrency` | código da moeda (EUR, GBP), nome, símbolo | Tipo 0 (estática) |

#### Estratégia SCD por atributo

- **Tipo 0:** nunca altera.
- **Tipo 1:** sobrescreve o valor, sem histórico.
- **Tipo 2:** fecha a linha atual e cria uma nova versão com nova chave substituta.

| Dimensão | Atributo | SCD | Justificação |
|---|---|---|---|
| `DimCustomers` | `customer_id` (chave de negócio) | Tipo 0 | Identificador fixo; usado para detetar alterações |
| | `name` | Tipo 1 | Correções de escrita; não afeta as análises |
| | `address` | Tipo 1 | Não é usada em nenhuma análise |
| | `customer_type` | Tipo 2 | Análises por tipo de cliente devem manter o tipo da data da venda |
| | `city` | Tipo 2 | Análises por cidade do cliente |
| | `zone` | Tipo 2 | Análises por zona do cliente |
| | `country` | Tipo 2 | Vendas em Portugal e Espanha |
| `DimEmployees` | `employee_id` (chave de negócio) | Tipo 0 | Identificador fixo |
| | `name` | Tipo 1 | Correções de escrita |
| | `job_title` | Tipo 2 | Preserva o cargo do funcionário na data da venda |
| `DimProducts` | `product_id` (chave de negócio) | Tipo 0 | Identificador fixo |
| | `product_name` | Tipo 1 | Correções de escrita |
| | `stock` | Tipo 1 | Muda com frequência; só o valor atual interessa |
| | `family` | Tipo 2 | Reclassificação não deve alterar vendas antigas |
| | `category` | Tipo 2 | Reclassificação não deve alterar vendas antigas |
| | `supplier` | Tipo 2 | Preserva o fornecedor da data da venda |
| | `supplier_zone` | Tipo 2 | Análises por zona do fornecedor |
| `DimDate` | todos os atributos | Tipo 0 | Dimensão estática, gerada de uma vez |
| `DimCurrency` | todos os atributos | Tipo 0 | Lista fixa de moedas; novas moedas são inseridas sem alterar as existentes |

Duplicados de clientes (exatos ou aproximados) são resolvidos na limpeza, antes de aplicar o SCD, com uma tabela de correspondência `id_origem` para `id_mestre` na staging.

Colunas de auditoria e histórico:
- O sistema operacional regista a data e hora de inserção e de cada alteração de atributos. Estas datas são copiadas para `created_at` e `updated_at` em todas as dimensões (exceto `DimDate`) e nas tabelas de factos, e servem de critério para a carga incremental.
- As dimensões com SCD Tipo 2 têm ainda `valid_from`, `valid_to` e `is_current` para guardar as versões históricas de cada registo.

#### Hierarquias das dimensões

Na origem as hierarquias estão em tabelas normalizadas (ex.: zonas, famílias, categorias, fornecedores). No data mart são desnormalizadas (esquema em estrela): cada nível passa a ser um atributo da dimensão, o que permite *drill-down* e *roll-up* sem *joins* adicionais.

| Dimensão | Hierarquia (do nível mais alto para o mais baixo) | Tabelas da origem que se juntam |
|---|---|---|
| `DimCustomers` | Geográfica: `country` > `zone` > `city` > `name` (cliente) | `Customers` + `Zones` |
| | Por tipo: `customer_type` > `name` (cliente) | `Customers` |
| `DimEmployees` | `job_title` > `name` (funcionário) | `Employees` |
| `DimProducts` | Por produto: `family` > `category` > `product_name` | `Products` + `Families` + `Categories` |
| | Por fornecedor: `supplier_zone` > `supplier` > `product_name` | `Products` + `Suppliers` + `Zones` |
| `DimDate` | Calendário: `year` > `semester` > `four_month_period` > `quarter` > `month` > `day` | Gerada (sem origem) |
| | Semanal (ISO): `year` > `week` > `day` | Gerada |
| | Estação: `year` > `season` > `month` > `day` | Gerada |
| `DimCurrency` | Sem hierarquia (um só nível: `currency_code`) | Ficheiro CSV |

- A semana ISO não se agrega em meses (uma semana pode ter dias de dois meses). Por isso há as etiquetas `year_week`, `year_month` e `year_quarter`, que evitam juntar períodos de anos diferentes.
- Os níveis com SCD Tipo 2 (`customer_type`, `city`, `zone`, `country`, `job_title`, `family`, `category`, `supplier`, `supplier_zone`) guardam o valor da data da venda. Numa hierarquia, a análise histórica usa o nível tal como estava nessa data.
- A ordem dos níveis (ex.: `family` > `category`) e a origem de `city` (em `Customers` ou em `Zones`) dependem do esquema real da origem e têm de ser confirmadas.

### 4. Factos / Medidas

Tabelas de factos:
- `FactInvoices` (registos do dia) e `FactInvoicesHistory` (registos anteriores): transacionais, ao nível da linha de fatura, com os valores monetários em Euro (`_eur`) e na moeda original da fatura (`_local`).
- `FactCurrencyConversion`: taxas de câmbio entre pares de moedas, por data, nos dois sentidos (origem para destino e destino para origem), porque as taxas simétricas entre duas moedas não são iguais. Permite apresentar os valores em outras moedas além do Euro.

| Medida | Aditividade |
|---|---|
| `quantity` | Aditiva |
| `total_without_vat_eur`, `vat_amount_eur`, `total_with_vat_eur`, `freight_eur` (rateado por linha) | Aditivas |
| `unit_price_eur`, `discount_eur` | Não aditivas (usar médias ou valores calculados) |
| Medidas `_local` | Aditivas apenas dentro da mesma moeda (filtrar por `currency_key`) |
| `source_destination_rate`, `destination_source_rate` (`FactCurrencyConversion`) | Não aditivas |

Dimensões degeneradas: `invoice_id`, `invoice_line_id`.

Definição dos valores: `total_without_vat` = `quantity` x `unit_price` - `discount`, sem IVA e sem frete; `total_with_vat` = `total_without_vat` + `vat_amount`; o `freight` é guardado à parte e não entra nos totais.

## Modelo dimensional

![Modelo dimensional](modelo_dimensional.png)

## Notas de desenho
- **Moeda:** cada linha de fatura guarda os valores monetários em Euro (`_eur`) e na moeda original (`_local`), como no padrão de Kimball (valor local e valor na moeda padrão). A `currency_key` indica a moeda original, definida na limpeza a partir da zona/país do cliente (Portugal e Espanha em EUR, Reino Unido em GBP). Os valores `_eur` são calculados na carga com a taxa da data da fatura. A `FactCurrencyConversion` guarda as taxas por data e par de moedas, e permite reportar em qualquer outra moeda. A origem das taxas está por definir.
- `FactInvoices` guarda apenas os registos do dia; no início de cada carga, as linhas de dias anteriores são movidas para `FactInvoicesHistory` (numa só transação).
- As análises devem ler uma view `vwFactInvoicesAll` (`UNION ALL` das duas tabelas), para manter a granularidade mais elementar.
- A carga incremental verifica o `invoice_line_id` nas duas tabelas.
- Os atributos apresentados são uma proposta e devem ser ajustados ao esquema da base de dados operacional.


## Validação do modelo face às análises do enunciado

Para cada uma das 10 análises indicadas no enunciado, as colunas necessárias existem no modelo. As medidas estão em `FactInvoices` (lidas pela view `vwFactInvoicesAll`) e os restantes atributos nas dimensões. Os valores monetários usam as colunas `_eur`.

| # | Medidas (facto) | Filtros e níveis de análise (dimensão.atributo) | Cobertura |
|---|---|---|---|
| 1 | `total_with_vat_eur` | `DimDate.year` = 2025 e `DimDate.semester` = 1; `DimCustomers.zone`; `DimProducts.category` | Sim |
| 2 | `freight_eur` | `DimDate.year_month` = 2025-02; `DimCustomers.city`; `DimProducts.family` | Sim (o frete está rateado por linha) |
| 3 | `quantity` | `DimDate.year` = 2025 e `DimDate.quarter` = 1; `DimProducts.supplier`; `DimEmployees.name` | Sim |
| 4 | `total_without_vat_eur`, `vat_amount_eur` | `DimDate.year` = 2025; `DimCustomers.name`; `DimEmployees.name` | Sim |
| 5 | `total_with_vat_eur` | `DimDate.year` = 2025 e `DimDate.is_last_day_of_month` = 1; hierarquia `DimProducts.category` > `product_name` | Sim |
| 6 | `total_with_vat_eur` | `DimDate.year_week` = 2025-S06; `DimCustomers.zone` = Norte; hierarquia `DimProducts.family` > `product_name` | Sim |
| 7 | `quantity` | `DimDate.year` = 2025 e `DimDate.four_month_period` = 1; `DimCustomers.name`; `DimProducts.product_name`; roll up em `DimCustomers.customer_type` | Sim, se existir `customer_type` na origem |
| 8 | `vat_amount_eur` | `DimDate.year` = 2025 e `DimDate.season` = primavera; `DimCustomers.city`; `DimProducts.family` | Sim |
| 9 | `total_without_vat_eur` (sem `freight_eur`, que é uma coluna à parte) | `DimCustomers.name` com roll up em `DimCustomers.zone`; `DimDate.month` com roll up em `DimDate.quarter` (2025); `DimProducts.category` em Ar, Cordas, Membranas | Sim |
| 10 | `total_with_vat_eur`, `quantity` | `DimDate.is_weekend` = 1, `DimDate.year` = 2025 e `DimDate.quarter` = 2; `DimProducts.family` em Acessórios, Amplificadores, Teclados; hierarquia `DimProducts.supplier_zone` > `supplier`; hierarquia `DimCustomers.zone` > `name` | Sim |

Pontos que dependem de definições do modelo:
- **Sem IVA e sem frete (análises 4 e 9):** `total_without_vat` = `quantity` x `unit_price` - `discount`, sem IVA e sem frete. Por isso responde diretamente a estas análises.
- **Semana 6 (análise 6):** `year_week` junta o ano à semana ISO, para não misturar semanas de anos diferentes.
- **Último dia do mês (análise 5):** `is_last_day_of_month` evita calcular a data na consulta.
- **Primavera (análise 8):** `season` usa as datas astronómicas (20 de março a 20 de junho).
- **Roll up apenas ao nível do tipo de cliente (análise 7) ou da zona (análise 9):** são níveis das hierarquias de `DimCustomers`. Como `customer_type`, `zone` e `city` são SCD Tipo 2, agrupa-se pela chave de negócio `customer_id` para um cliente contar uma só vez, mesmo com várias versões.
- **Cliente e funcionário (análises 3, 4, 7, 9 e 10):** usam o nome (Tipo 1) e a chave de negócio, não a chave substituta.
- **Moedas:** as análises usam `_eur`, por isso somam valores de moedas diferentes. Os valores `_local` só se somam filtrando por `currency_key`.

As 10 análises à escolha ainda não estão definidas. Devem incidir sobre as hierarquias da secção 3 e ter graus de dificuldade diferentes.

## Arquitetura do armazém de dados

Tecnologias: SQL Server (gerido em SSMS), SQL Server Integration Services (*Integration Services Project* no Visual Studio, SSDT) e Power BI. A organização do projeto segue a dos tutoriais das aulas: um projeto SSIS `DataMart` com uma *staging area* e um *data mart* criados por pacote, scripts SQL em ficheiros e parâmetros do projeto.

```
 Sistema operacional     SSIS: Extract to Staging    Staging Area            SSIS: limpeza e carga        Data Mart            Power BI
 (SourceServerName,  --> 1 Data Flow por tabela  --> ARMDD_StagingArea  -->  Lookups, SCD, DQP,      -->  ARMDD_DataMart  -->  20 análises
  SourceDBName)          (carga incremental)         tabelas da origem       conversão para EUR           Dim*  Fact*
                                                     *DQP  *_Lookup  ControlLoad
```

- A staging area e o data mart estão no mesmo servidor, em bases de dados separadas: `ARMDD_StagingArea` e `ARMDD_DataMart`. O sistema operacional pode estar noutro servidor.
- O projeto tem um único pacote, `DataMart.dtsx`, organizado em *Sequence Containers*. A execução diária é agendada com um *job* do SQL Server Agent (criado em SSMS) que executa o pacote.
- Nenhum caminho nem nome fica fixo nos componentes. O ficheiro de parâmetros do projeto (`Project.params`) tem:

| Parâmetro | Conteúdo |
|---|---|
| `ServerName` | Servidor da staging area e do data mart (`localhost` por omissão) |
| `StagingAreaDBName` | `ARMDD_StagingArea` |
| `DataMartDBName` | `ARMDD_DataMart` |
| `SourceServerName` | Servidor do sistema operacional |
| `SourceDBName` | Base de dados do sistema operacional |
| `PackagePath` | Pasta do projeto (onde está a solução); dela derivam os caminhos das pastas `Files` e `SQL Scripts` |

- *Connection managers*, todos configurados por expressões (*Expressions*) com estes parâmetros:

| Connection manager | Tipo | Propriedades parametrizadas |
|---|---|---|
| `master` | ADO.NET | `ServerName`. Usado só para criar as bases de dados (o OLE DB não executa SQL construído a partir de texto) |
| `StagingArea` | OLE DB | `ServerName`, `InitialCatalog` = `StagingAreaDBName` |
| `DataMart` | OLE DB | `ServerName`, `InitialCatalog` = `DataMartDBName` |
| `Source` | OLE DB | `ServerName` = `SourceServerName`, `InitialCatalog` = `SourceDBName` |
| `CSVDimDate`, `CSVDimCurrency`, `CSVExchangeRates` | *Flat File* | `ConnectionString` = `@[$Project::PackagePath] + "\\Files\\<ficheiro>.csv"` |

- Estrutura de pastas do projeto: `Files` (CSV de `DimDate`, `DimCurrency` e taxas de câmbio), `SQL Scripts\StagingArea` e `SQL Scripts\DataMart` (um ficheiro `.sql` por tabela, ex.: `CreateStageTableCustomers.sql`, `CreateDimCustomers.sql`). Os scripts verificam se a tabela existe (`IF OBJECT_ID(...) IS NULL`), por isso o pacote pode correr várias vezes.
- Os *Data Flow Tasks* têm `DelayValidation` = `True`, porque as tabelas só passam a existir durante a execução (criadas pelo próprio pacote).

### Fluxo de controlo do pacote

| # | Componente | Tipo | Função |
|---|---|---|---|
| 1 | `Create StagingArea Database` | Execute SQL Task (ADO.NET `master`) | `IF DB_ID(@DBName) IS NULL EXEC('CREATE DATABASE ' + @DBName)`, com `@DBName` ligado ao parâmetro `StagingAreaDBName` (*Parameter Mapping*) |
| 2 | `Create DataMart Database` | Execute SQL Task | Igual, com `DataMartDBName` |
| 3 | `Foreach SA Create Table Script` | Foreach Loop (File enumerator) + Execute SQL Task | Percorre `PackagePath\SQL Scripts\StagingArea\*.sql` e executa cada script na `StagingArea` |
| 4 | `Foreach DM Create Table Script` | Foreach Loop + Execute SQL Task | O mesmo para `SQL Scripts\DataMart` na `DataMart` |
| 5 | `Extract to Staging` | Sequence Container | `Read LastLoad` (Execute SQL sobre `ControlLoad`, resultado para a variável `LastLoadDateTime`); `TRUNCATE` das tabelas da staging; um *Data Flow* por tabela de origem (secção seguinte) |
| 6 | `Load Static Dimensions` | Sequence Container | `LoadDimDate` e `LoadDimCurrency`, cada uma precedida de `Is DimXxx Empty?` |
| 7 | `Load Business Dimensions` | Sequence Container | `Deduplicate Customers`, `LoadDimCustomers`, `LoadDimEmployees`, `LoadDimProducts` |
| 8 | `Load Facts` | Sequence Container | `Load ExchangeRates`, `Archive FactInvoices` (numa transação), `LoadFactInvoices`, `LoadFactCurrencyConversion` |
| 9 | `Update LastLoad` | Execute SQL Task | Atualiza `ControlLoad` só se tudo correu bem |

Os contentores 6, 7 e 8 ligam-se por precedência (*Success*), para as dimensões estarem carregadas antes dos factos.

## Modelo dimensional: tipos de dados (SQL Server)

Convenções: chaves substitutas `INT IDENTITY(1,1)`; datas de auditoria `DATETIME2(0)`; valores monetários `DECIMAL(18,4)`; textos `NVARCHAR(n)`. `valid_to` fica a `NULL` na versão atual.

```
DimCustomers  (customer_key INT PK, customer_id INT, name NVARCHAR(100), customer_type NVARCHAR(50),
               address NVARCHAR(200), city NVARCHAR(100), zone NVARCHAR(100), country NVARCHAR(50),
               created_at DATETIME2(0), updated_at DATETIME2(0),
               valid_from DATETIME2(0), valid_to DATETIME2(0), is_current BIT)
DimEmployees  (employee_key INT PK, employee_id INT, name NVARCHAR(100), job_title NVARCHAR(100),
               created_at, updated_at, valid_from, valid_to, is_current)
DimProducts   (product_key INT PK, product_id INT, product_name NVARCHAR(150), stock INT,
               family NVARCHAR(100), category NVARCHAR(100), supplier NVARCHAR(100),
               supplier_zone NVARCHAR(100), created_at, updated_at, valid_from, valid_to, is_current)
DimDate       (date_key INT PK yyyymmdd, full_date DATE, day TINYINT, week TINYINT, month TINYINT,
               quarter TINYINT, year_month CHAR(7), year_quarter CHAR(7), year_week CHAR(8),
               month_name NVARCHAR(20), four_month_period TINYINT, semester TINYINT, year SMALLINT,
               season NVARCHAR(15), is_weekend BIT, is_last_day_of_month BIT)
DimCurrency   (currency_key INT PK, currency_code CHAR(3), currency_name NVARCHAR(50), symbol NVARCHAR(5))
FactInvoices  (invoice_id INT, invoice_line_id INT, customer_key INT, employee_key INT, product_key INT,
               date_key INT, currency_key INT, quantity INT,
               unit_price_eur, discount_eur, vat_amount_eur, total_without_vat_eur,
               total_with_vat_eur, freight_eur  -- todos DECIMAL(18,4)
               unit_price_local, discount_local, vat_amount_local, total_without_vat_local,
               total_with_vat_local, freight_local  -- todos DECIMAL(18,4)
               created_at DATETIME2(0), updated_at DATETIME2(0))
FactInvoicesHistory = FactInvoices + archived_at DATETIME2(0)
FactCurrencyConversion (conversion_date_key INT, source_currency_key INT, destination_currency_key INT,
               source_destination_rate DECIMAL(18,8), destination_source_rate DECIMAL(18,8))
```

Chaves: `FactInvoices` e `FactInvoicesHistory` têm chave primária `invoice_line_id`; as `*_key` são FK para as dimensões; `FactCurrencyConversion` tem chave composta (data, moeda origem, moeda destino).

## Staging Area (`ARMDD_StagingArea`)

Convenções, como nas aulas: as tabelas copiadas da origem têm o mesmo nome e as mesmas colunas; os registos com problemas de qualidade vão para tabelas `<Tabela>DQP` (*Data Quality Problem*); as tabelas de apoio acabam em `_Lookup`. Cada tabela é criada por um script em `SQL Scripts\StagingArea`.

| Tabela | Colunas | Função |
|---|---|---|
| `Zones`, `Customers`, `Employees`, `Suppliers`, `Families`, `Categories`, `Products`, `Invoices`, `InvoicesLines` | As da origem, com os mesmos tipos | Cópia da origem. Truncadas no início de cada carga |
| `CustomersDQP`, `EmployeesDQP`, `ProductsDQP`, `InvoicesDQP`, `InvoicesLinesDQP` | As da tabela correspondente, mais `DQP NVARCHAR(200)` | Registos rejeitados, com a mensagem do problema. Não se apagam |
| `CustomerMaster_Lookup` | `id_origem INT`, `id_mestre INT`, `match_type NVARCHAR(20)`, `similarity FLOAT` | Resultado da deduplicação de clientes |
| `ZoneCurrency_Lookup` | `zone_id INT`, `country NVARCHAR(50)`, `currency_code CHAR(3)` | Moeda de cada zona (Portugal e Espanha em EUR, Reino Unido em GBP). O script cria a tabela e insere os dados, só se ainda não existirem |
| `ExchangeRates` | `rate_date DATE`, `source_currency CHAR(3)`, `destination_currency CHAR(3)`, `rate DECIMAL(18,8)` | Taxas de câmbio, carregadas de `Files\ExchangeRates.csv` |
| `ControlLoad` | `table_name NVARCHAR(50)`, `last_load_datetime DATETIME2(0)` | Data da última carga por tabela |

As tabelas da origem `purchases`, `purchases_lines` e `stocks_movements` não são usadas, porque o data mart só trata de vendas.

## Mapeamento origem para staging

Um *Data Flow Task* por tabela (`Extract Customers`, etc.), com `OLE DB Source` (ligação `Source`) e `OLE DB Destination` (ligação `StagingArea`, *fast load*). Nas extrações incrementais, a consulta da origem usa a variável `LastLoadDateTime`: `WHERE created_at > ? OR updated_at > ?`.

| Origem | Staging | Extração | Transformação |
|---|---|---|---|
| `zones` | `Zones` | Completa (tabela pequena) | Nenhuma |
| `customers` | `Customers` | Incremental (`created_at` ou `updated_at`) | Nenhuma (a limpeza é feita na fase seguinte) |
| `employees` | `Employees` | Incremental | Nenhuma |
| `suppliers` | `Suppliers` | Incremental | Nenhuma |
| `families`, `categories` | `Families`, `Categories` | Completa (tabelas pequenas) | Nenhuma |
| `products` | `Products` | Incremental | Nenhuma |
| `invoices` | `Invoices` | Incremental | Nenhuma |
| `invoices_lines` | `InvoicesLines` | Incremental | Nenhuma |
| `Files\ExchangeRates.csv` | `ExchangeRates` | Completa | `Flat File Source`; converter tipos; preencher os dias sem taxa (fins de semana e feriados) com a última taxa disponível |

Se a amostra de dados for entregue em ficheiros `.dat` em vez de uma base de dados, esta fase passa a ser como no tutorial 1: um *Foreach Loop* (File enumerator) sobre a pasta `Files` com um *Bulk Insert Task* que carrega cada ficheiro para a tabela com o mesmo nome.

## Mapeamento staging para data mart

Regras de limpeza comuns a todos os atributos de texto (*Derived Column* `Clean Text`): `LTRIM/RTRIM`, sem espaços duplicados, capitalização uniforme.

### Padrão de carga das dimensões com SCD

Aplica-se a `DimCustomers`, `DimEmployees` e `DimProducts`, tal como no tutorial 4 (`LoadDimCard`) e no tutorial 5 (`LoadDimItem`). Cada *Data Flow* tem:

1. `OLE DB Source` (ligação `StagingArea`) com uma consulta que junta as tabelas da staging necessárias (ex.: `Products` com `Families`, `Categories`, `Suppliers` e `Zones`).
2. `Derived Column` `Clean Text`.
3. `Conditional Split` (ex.: `Valid Customer?`), para validar domínios. A saída inválida passa por um `Derived Column` que acrescenta a coluna `DQP` com a mensagem, e vai para a tabela `<Tabela>DQP`.
4. `Lookup` para descodificações, com a saída *No Match* redirecionada para o mesmo caminho de erro (`Redirect row` + `Derived Column` `DQP`). Como um `OLE DB Destination` só tem uma entrada, as várias saídas de erro juntam-se com um `Union All`.
5. `Slowly Changing Dimension`, configurado no assistente: ligação `DataMart`, dimensão de destino, chave de negócio (`customer_id`, `employee_id`, `product_id`), atributos Tipo 1 como *Changing attribute* (atualiza todas as versões), atributos Tipo 2 como *Historical attribute*, atributos Tipo 0 como *Fixed attribute*, colunas `valid_from` e `valid_to`, sem suporte a *inferred members*.
6. Os componentes gerados pelo assistente: `Update <Dim>` (*OLE DB Command* para o Tipo 1), `Set New Record valid_from` (*Derived Column*: `valid_from` e `is_current` = 1), `Set Old Record valid_to` (*Derived Column*) e `Expire Old Record` (*OLE DB Command*: `UPDATE ... SET valid_to = ?, is_current = 0`), e `Insert into <Dim>`.

Datas das versões: a primeira versão de um registo usa `created_at` da origem como `valid_from`; as versões seguintes usam `updated_at`. `valid_to` fica a `NULL` na versão atual. Assim, uma fatura antiga encontra sempre a versão que existia na sua data.

Cada dimensão com SCD tem um índice não agrupado na chave de negócio (`NonClusteredIndex-CustomerID`, etc.), criado no script `CreateDim<Nome>.sql`. Sem este índice, o componente SCD pesquisa a dimensão inteira para cada linha e a carga é muito lenta.

### DimCustomers

Fonte: `Customers` com `Zones` (por `zone_id`) e `CustomerMaster_Lookup`. Só se carregam os clientes mestre (`id_origem` = `id_mestre`).

| Atributo DW | Origem (staging) | Transformação / limpeza | SCD |
|---|---|---|---|
| `customer_id` | `Customers.customer_id` (mestre) | Só passam os registos mestre da deduplicação | Tipo 0 |
| `name` | `Customers.name` | Limpeza de texto; vazio ou nulo vai para `CustomersDQP` | Tipo 1 |
| `customer_type` | `Customers.customer_type` | `Conditional Split` valida o domínio; inválido vai para `CustomersDQP` | Tipo 2 |
| `address` | `Customers.address` | Limpeza de texto | Tipo 1 |
| `city` | `Customers.city` | Limpeza de texto | Tipo 2 |
| `zone` | `Zones.name` | Junção na consulta; zona inexistente vai para `CustomersDQP` | Tipo 2 |
| `country` | `Zones.country` | Normalizar nome (Portugal, Espanha) | Tipo 2 |
| `created_at`, `updated_at` | idem | Copiados da origem | n/a |
| `valid_from`, `valid_to`, `is_current` | Calculados | Como descrito acima | n/a |

### DimEmployees

| Atributo DW | Origem (staging) | Transformação / limpeza | SCD |
|---|---|---|---|
| `employee_id` | `Employees.employee_id` | Nenhuma | Tipo 0 |
| `name` | `Employees.name` | Limpeza de texto; nulo vai para `EmployeesDQP` | Tipo 1 |
| `job_title` | `Employees.job_title` | Limpeza de texto | Tipo 2 |
| auditoria e SCD | | Como em `DimCustomers` | n/a |

### DimProducts

Fonte: `Products` com `Families`, `Categories`, `Suppliers` e `Zones` (zona do fornecedor), como o `DimItem` do tutorial 5.

| Atributo DW | Origem (staging) | Transformação / limpeza | SCD |
|---|---|---|---|
| `product_id` | `Products.product_id` | Nenhuma | Tipo 0 |
| `product_name` | `Products.name` | Limpeza de texto; nulo vai para `ProductsDQP` | Tipo 1 |
| `stock` | `Products.stock` | Valor negativo vai para `ProductsDQP` | Tipo 1 |
| `family` | `Families.name` | Junção por `family_id` | Tipo 2 |
| `category` | `Categories.name` | Junção por `category_id` | Tipo 2 |
| `supplier` | `Suppliers.name` | Junção por `supplier_id` | Tipo 2 |
| `supplier_zone` | `Zones.name` | Junção pela zona do fornecedor | Tipo 2 |
| auditoria e SCD | | Como em `DimCustomers` | n/a |

### DimDate e DimCurrency

- **`DimDate`:** gerada como no tutorial 3. Cria-se um projeto *Analysis Services Multidimensional* com o assistente de dimensão de tempo (calendário normal mais atributos ISO 8601, de 2020-01-01 a 2035-12-31; o intervalo deve cobrir as datas das faturas), gravada na staging. Um projeto SSIS exporta-a para `Files\DimDate.csv` (separador `;`). No Excel acrescentam-se os atributos que o assistente não gera (`year_month`, `year_quarter`, `year_week`, `four_month_period`, `season`, `is_last_day_of_month`, `is_weekend`) por fórmulas, e ajustam-se formatos (ex.: `month_name` sem o ano). A semana segue a norma ISO. A estação segue as datas astronómicas (primavera de 20 de março a 20 de junho). O `LoadDimDate` lê o CSV (`Flat File Source` `CSVDimDate`, `OLE DB Destination` `DimDate`) e só corre se a tabela estiver vazia (`Is DimDate Empty?`: *Row Count* para a variável `DimDateNrOfRecords` e restrição de precedência com a expressão `@[User::DimDateNrOfRecords] == 0`). Sem SCD (Tipo 0).
- **`DimCurrency`:** carregada da mesma forma, a partir de `Files\DimCurrency.csv` (EUR e GBP), com `Is DimCurrency Empty?`. Sem SCD (Tipo 0).
- Não existe `DimTime` (como a do tutorial 2): as análises pedidas são ao dia e a granularidade não precisa da hora.

### FactInvoices

`Data Flow` `LoadFactInvoices`. A consulta de origem junta `InvoicesLines` e `Invoices`, e calcula o rateio do frete com funções de janela (`SUM(...) OVER (PARTITION BY invoice_id)` e `ROW_NUMBER()`).

| Atributo DW | Origem (staging) | Transformação / limpeza |
|---|---|---|
| `invoice_id`, `invoice_line_id` | `InvoicesLines` | Copiados (dimensões degeneradas) |
| `customer_key` | `Invoices.customer_id` | Passa por `CustomerMaster_Lookup`; `Lookup` `LookupCustomerKey` à versão de `DimCustomers` válida na data da fatura (`valid_from` <= data e `valid_to` nulo ou > data); sem correspondência vai para `InvoicesLinesDQP` |
| `employee_key`, `product_key` | `Invoices`, `InvoicesLines` | Igual, com `LookupEmployeeKey` e `LookupProductKey` |
| `date_key` | `Invoices.invoice_date` | `Lookup` `LookupDateKey` a `DimDate` pelo dia (`full_date`) |
| `currency_key` | Zona do cliente | `ZoneCurrency_Lookup`, depois `Lookup` a `DimCurrency` |
| `quantity` | `InvoicesLines.quantity` | Menor ou igual a 0 vai para `InvoicesLinesDQP` |
| `unit_price_local`, `discount_local` | `InvoicesLines` | Preço negativo vai para `InvoicesLinesDQP`; se o desconto vier em percentagem, converte-se em valor |
| `total_without_vat_local` | Calculado | `quantity` x `unit_price` - `discount` |
| `vat_amount_local` | Calculado | `total_without_vat_local` x taxa de IVA da linha |
| `total_with_vat_local` | Calculado | `total_without_vat_local` + `vat_amount_local` |
| `freight_local` | `Invoices.freight` | Rateio por linha, proporcional a `total_without_vat_local`; a última linha da fatura leva o resto do arredondamento, para a soma ser igual ao frete da fatura |
| Valores `_eur` | Valores `_local` | `Lookup` `LookupExchangeRate` a `ExchangeRates` (moeda da fatura para EUR, na data da fatura; EUR vale 1) e multiplicação por essa taxa |
| `created_at`, `updated_at` | `InvoicesLines` | Copiados da origem |
| `archived_at` | (só `FactInvoicesHistory`) | `GETDATE()` no momento do arquivo |

### FactCurrencyConversion

Carregada a partir de `ExchangeRates`: uma linha por data e par de moedas, com a taxa direta e a inversa (`1/taxa`), usando `Lookup` às chaves de `DimDate` e `DimCurrency`. Se a taxa de uma moeda vier só num sentido, a outra calcula-se por inversão.

## Limpeza e qualidade dos dados

| Problema | Tratamento | Componente SSIS |
|---|---|---|
| Espaços, maiúsculas e minúsculas | Corrigir automaticamente | *Derived Column* |
| Valores nulos (ex.: estado civil, no tutorial) com descrição conhecida | Descodificar | *Lookup* a uma tabela `_Lookup` |
| Valores em falta em atributos obrigatórios | Rejeitar (`<Tabela>DQP`) | *Conditional Split* |
| Valores fora do domínio (quantidade, preço, desconto, tipo de cliente) | Rejeitar (`<Tabela>DQP`) | *Conditional Split* |
| Violação de integridade (linha sem fatura, cliente, produto ou funcionário inexistente) | Rejeitar (`<Tabela>DQP`) | *Lookup* com a saída *No Match* redirecionada |
| Duplicados exatos | Eliminar | *Sort* com "remove rows with duplicate sort values" |
| Duplicados aproximados de clientes | Agrupar por semelhança; o registo mestre é o mais antigo e completo | *Fuzzy Grouping* (limiar de semelhança 0.8 sobre nome, morada e cidade) |

Os registos rejeitados seguem o caminho do tutorial 4: saída de erro (*Redirect row*), `Derived Column` que acrescenta a coluna `DQP` com a mensagem, `Union All` das várias saídas de erro e `OLE DB Destination` para `<Tabela>DQP`. O pacote `Deduplicate Customers` grava o resultado em `CustomerMaster_Lookup`, e as faturas apontam sempre para o `id_mestre`. Os grupos com semelhança entre 0.8 e 0.9 devem ser revistos à mão na primeira execução.

## Carga incremental

- **Extração:** só se copiam para a staging os registos com `created_at` ou `updated_at` posterior à última carga (`ControlLoad`). Como a staging é truncada, as dimensões só vêem registos novos ou alterados.
- **Dimensões com SCD:** o componente *Slowly Changing Dimension* compara cada registo com a dimensão pela chave de negócio: insere os novos, atualiza os atributos Tipo 1 e, nos de Tipo 2, expira a versão atual e insere uma nova (como nos tutoriais 4 e 5). Executar o pacote duas vezes sem alterações na origem não carrega nenhum registo.
- **Dimensões estáticas:** só se carregam quando a tabela está vazia.
- **Factos:** só se inserem linhas cujo `invoice_line_id` não exista em `FactInvoices` nem em `FactInvoicesHistory` (*Lookup* com a saída *No Match*, como em `Store Already Exists?` do tutorial 5). Linhas alteradas na origem (`updated_at` posterior à última carga) atualizam-se no sítio onde estão.
- **Controlo:** `ControlLoad` só se atualiza no fim de uma execução bem sucedida, para uma falha a meio não perder registos.

## Justificação das opções do modelo

- **Granularidade:** a linha de fatura é o nível mais elementar, como pede o enunciado, e permite agregar por qualquer dimensão.
- **Esquema em estrela:** as dimensões são desnormalizadas (cidade, zona e país em `DimCustomers`; família, categoria, fornecedor e zona do fornecedor em `DimProducts`), o que reduz *joins* e serve as hierarquias das análises.
- **Dimensões degeneradas:** `invoice_id` e `invoice_line_id` não têm atributos próprios.
- **SCD:** Tipo 2 só onde a análise tem de manter o valor da data da venda (cargo, categoria, tipo e zona de cliente). Tipo 1 nas correções e em atributos sem uso analítico. Tipo 0 nas chaves de negócio e nas dimensões estáticas.
- **Chaves substitutas:** isolam o data mart de mudanças nas chaves da origem e suportam o Tipo 2.
- **Frete rateado por linha:** o enunciado indica que o frete está ao nível da fatura. Para manter a granularidade da linha de fatura, ratear permite analisar o frete por produto, cliente ou família.
- **Valores em Euro e na moeda original:** o enunciado pede o Euro como moeda de uniformização. Guardar `_eur` evita converter em consulta, e `_local` mantém o valor da fatura.
- **`DimCurrency` e `FactCurrencyConversion`:** preparam a expansão para o Reino Unido. Seguem o padrão *Currency Conversion Fact Table* de Kimball: as taxas ficam numa tabela de factos própria, nos dois sentidos.
- **`FactInvoices` e `FactInvoicesHistory`:** só os registos do dia ficam na tabela principal, o que acelera a carga diária. A view `vwFactInvoicesAll` junta as duas para as análises.
- **Colunas de auditoria:** `created_at` e `updated_at` vêm da origem e servem a carga incremental.
- **SSIS:** o enunciado exige Integration Services, e o projeto segue as técnicas das aulas (parâmetros do projeto, scripts idempotentes, *Lookup*, *Slowly Changing Dimension*, tabelas `DQP`). A eficiência vem da extração incremental, do *fast load*, de um índice não agrupado na chave de negócio de cada dimensão com SCD e de `Lookup` em vez de junções linha a linha.
- **Sem `DimTime`:** as análises são ao dia e a hora da fatura não é usada, por isso a granularidade temporal fica só em `DimDate`.
- **Tabelas `DQP`:** os registos com problemas ficam na staging, com a mensagem do problema, como pede o enunciado.

## Data profiling (plano)

Antes de implementar a limpeza, executa-se o *Data Profiling Task* do SSIS sobre as tabelas da origem e analisam-se os resultados no *Data Profile Viewer*:

| Perfil | Aplicado a | Objetivo |
|---|---|---|
| Column Null Ratio | Atributos obrigatórios de clientes, produtos, faturas e linhas | Valores em falta |
| Column Value Distribution | `customer_type`, `job_title`, famílias, categorias | Valores fora do domínio |
| Column Length Distribution e Column Pattern | Nome e morada de clientes | Duplicados aproximados e formatos inconsistentes |
| Candidate Key | Chaves de negócio | Duplicados exatos |
| Value Inclusion | FK de faturas, linhas e produtos | Violações de integridade |
| Column Statistics | `quantity`, `unit_price`, `discount`, `freight`, `invoice_date` | Valores negativos, nulos ou datas inválidas |

Os resultados (nº de registos afetados por problema) devem ser acrescentados aqui depois de correr o perfil sobre a amostra de dados.

## Pressupostos a confirmar com o esquema real da origem

- Nomes e tipos das colunas das tabelas de origem (o enunciado só mostra as tabelas e as relações).
- Se existe um atributo de tipo de cliente em `customers`, e se a cidade pertence a `customers` ou a `zones`.
- Se o IVA é guardado como taxa ou como valor, e se incide sobre o frete.
- Se o desconto é um valor ou uma percentagem.
- Origem das taxas de câmbio (proposta: taxas de referência do BCE, em CSV).
- Se a amostra vem numa base de dados ou em ficheiros `.dat` (muda só a fase de extração).
- Se o assistente de dimensão de tempo do SSAS está disponível na instalação do Visual Studio.
