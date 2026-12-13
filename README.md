# Data Mart de Vendas da More Rhythm, SA

Projeto de **Armazéns de Dados** (ARMDD), Mestrado em Engenharia Informática, ISEP, 2026-2027.
Autoras: Gabriela Ribeiro (1260527) e Mariana Correia (1211883).

O projeto constrói, de ponta a ponta, um data mart de vendas (faturação) a partir da base de dados operacional `MoreRhythm`: análise exploratória, ETL em SSIS (staging area e data mart em SQL Server) e análise multidimensional em Power BI.

O relatório final está em [`Relatorio_ARMDD_1260527_1211883.pdf`](Relatorio_ARMDD_1260527_1211883.pdf) (versão editável em [`.docx`](Relatorio_ARMDD_1260527_1211883.docx)).

## Arquitetura

```
MoreRhythm (OLTP)  -->  MR_StagingArea  -->  MR_DataMart  -->  Power BI
  SQL Server           9 tabelas + DQP       5 dimensões       20 análises
                       (extração integral)   2 tabelas de      (armdd-analysis.pbix)
                                             factos
        Ficheiros CSV (calendário, moedas, taxas de câmbio) -->  carregados no data mart
```

| Tecnologia | Função |
|---|---|
| SQL Server 2025 e SSMS | Bases de dados, consultas, profiling e validação |
| Visual Studio / SSIS | Desenvolvimento e execução do ETL |
| Python | Geração do ficheiro de taxas de câmbio (`GenerateExchangeRates.py`) |
| Power BI | Análise multidimensional |

## Modelo dimensional

![Modelo dimensional](modelo_dimensional.png)

- **Processo de negócio:** vendas (faturação) a clientes.
- **Granularidade:** uma linha de `FactInvoices` por **linha de fatura**; `invoice_id` e `invoice_line_id` são dimensões degeneradas. Uma linha de `FactCurrencyConversion` por data e par ordenado de moedas.
- **Valores monetários:** guardados em euros (`_eur`) e na moeda original da fatura (`_local`). Os valores `_eur` somam-se; os `_local` só dentro da mesma moeda. O frete é rateado por linha, proporcionalmente ao total das linhas de cada fatura.
- **Chaves:** chaves substitutas `INT IDENTITY` nas dimensões de negócio; `DimDate` usa a chave `YYYYMMDD`.

### Dimensões e hierarquias

| Dimensão | Hierarquias | SCD |
|---|---|---|
| `DimCustomers` | País > zona > cidade > cliente; tipo > cliente; segmento > cliente | Tipo 1 (`name`, `updated_at`), Tipo 2 (`customer_type`, `segment`, `address`, `city`, `zone`, `country`), fixo (`created_at`) |
| `DimEmployees` | Departamento > funcionário; cargo > funcionário | Tipo 1 (`name`, `updated_at`), Tipo 2 (`job_title`, `department`), fixo (`created_at`) |
| `DimProducts` | Família > produto; categoria > produto; país do fornecedor > zona > fornecedor > produto | Tipo 1 (`product_name`, `stock`, `updated_at`), Tipo 2 (`family`, `category`, `classification`, `supplier`, `supplier_zone`, `supplier_country`), fixo (`created_at`) |
| `DimDate` | Ano > trimestre > mês > dia; ano > semestre > mês > dia; ano ISO > semana > data | Tipo 0 |
| `DimCurrency` | Código da moeda (EUR, GBP) | Tipo 0 |

- **Tipo 0 / fixo:** nunca altera (uma alteração interrompe a carga). **Tipo 1:** sobrescreve. **Tipo 2:** fecha a versão atual (`valid_to`, `is_current = 0`) e cria uma nova com nova chave substituta.
- As dimensões Tipo 2 têm `valid_from`, `valid_to` e `is_current`. Os factos associam-se à versão válida à data da venda.
- Atributos acrescentados face à primeira parte: `segment`, `department`, `classification`, `supplier_country` e, em `DimDate`, `day_of_week`, `day_name`, `iso_year`, `is_holiday` e `is_business_day`.
- `DimDate` cobre 01/01/2020 a 31/12/2035 (5 844 dias).

### Tabelas de factos

| Facto | Dimensões | Medidas |
|---|---|---|
| `FactInvoices` | `DimCustomers`, `DimEmployees`, `DimProducts`, `DimDate`, `DimCurrency` | `quantity`; `unit_price`, `discount`, `vat_amount`, `total_without_vat`, `total_with_vat`, `freight`, `invoice_total` em `_eur` e `_local` |
| `FactCurrencyConversion` | `DimDate`, `DimCurrency` (origem), `DimCurrency` (destino) | `source_destination_rate`, `destination_source_rate` (não aditivas) |

## ETL (SSIS)

Projeto em [`DataMart_Projeto/`](DataMart_Projeto). Os pacotes partilham parâmetros e *connection managers* do projeto e são coordenados pelo `main.dtsx`:

| Pacote | Responsabilidade |
|---|---|
| `Create SA Database and Tables` | Cria `MR_StagingArea` e as tabelas (scripts em `SQL Scripts/Staging Area`) |
| `Create DM Database and Tables` | Cria `MR_DataMart`, dimensões e factos (scripts em `SQL Scripts/Data Mart`) |
| `Load Staging Area` | `TRUNCATE` e extração integral de 9 tabelas da origem (276 registos) |
| `Load Temporal Dimensions` | `DimDate` e `DimCurrency`, a partir de CSV |
| `Load Business Dimensions` | `DimCustomers`, `DimEmployees` e `DimProducts` com *Slowly Changing Dimension* |
| `Load Fact Dimensions` | `FactCurrencyConversion` e `FactInvoices`, com *Lookups* de chaves e conversão para EUR |
| `main` | Executa os seis pacotes por ordem de precedência |

- A criação dos pacotes é feita com *Foreach Loop Container* sobre os scripts SQL, que usam `IF NOT EXISTS`. Os scripts em `SQL Scripts/Migrations` acrescentam os atributos novos a tabelas já criadas.
- `Load Business Dimensions` só corre depois de `Load Staging Area` e `Load Temporal Dimensions`; `Load Fact Dimensions` depende das dimensões de negócio.
- Linhas de faturação sem correspondência nas dimensões são encaminhadas para `FactInvoicesDQP` (staging).
- `FactCurrencyConversion` usa as taxas históricas do BCE (2025), preparadas por `Files/GenerateExchangeRates.py`; as cargas repetidas não geram duplicados.

### Resultados da validação

| Tabela | Registos |
|---|---|
| `DimDate` | 5 844 |
| `DimCurrency` | 2 |
| `DimCustomers` | 26 |
| `DimEmployees` | 6 |
| `DimProducts` | 65 |
| `FactCurrencyConversion` | 1 460 |
| `FactInvoices` | 93 |
| `FactInvoicesDQP` (final) | 0 |

Os testes SCD (Tipo 1, Tipo 2 e atributo fixo) e a idempotência das cargas estão documentados no relatório.

## Como executar

1. **Origem:** copiar `BD/MoreRhythm.mdf` e `BD/MoreRhythm_log.ldf` para a pasta de dados do SQL Server e fazer *Attach* da base `MoreRhythm` (ver [`BD/Instruções.txt`](BD/Instruções.txt)).
2. Abrir `DataMart_Projeto/DataMart_Projeto.slnx` no Visual Studio.
3. Configurar os parâmetros em `Project.params`:

   | Parâmetro | Valor |
   |---|---|
   | `ServerName` | Instância SQL Server de destino |
   | `SourceServerName` | Instância SQL Server da origem |
   | `SourceDBName` | `MoreRhythm` |
   | `StagingAreaDBName` | `MR_StagingArea` |
   | `DataMartDBName` | `MR_DataMart` |
   | `PackagePath` | Caminho local da raiz do projeto SSIS (`DataMart_Projeto`) |

4. Executar o pacote `main.dtsx`.

## Power BI

O relatório [`PowerBI/armdd-analysis.pbix`](PowerBI/armdd-analysis.pbix) liga ao data mart e reúne **20 análises** em quatro páginas: as 10 do enunciado e 10 à escolha. As medidas (DAX) e os resultados de cada análise estão descritos na secção 13 do relatório.

> Todas as vendas existem em cinco datas de 2025 (31/01, 28/02, 31/03, 30/04 e 01/05). Por isso as análises 6 (semana ISO 6, zona Norte) e 10 (fins de semana do 2.º trimestre) não têm dados.

## Estrutura do repositório

| Pasta / ficheiro | Conteúdo |
|---|---|
| `BD/` | Ficheiros da base de dados operacional `MoreRhythm` |
| `MoreRhythm_AnaliseExploratoria/` | Consultas SQL do *data profiling* |
| `Create Date Dimension/`, `Create CSV Date Dimension/` | Projetos de apoio à geração do calendário (tutoriais) |
| `DataMart_Projeto/` | Projeto SSIS, scripts SQL e ficheiros CSV (`Files/`) |
| `PowerBI/` | Relatório Power BI |
| `Relatorio_ARMDD_1260527_1211883.pdf` / `.docx` | Relatório final da segunda parte |
| `modelo_dimensional.png` | Diagrama do modelo dimensional |
