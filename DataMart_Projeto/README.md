## Configuração do projeto SSIS

Antes de executar o projeto, abrir o ficheiro `Project.params` no Visual Studio e configurar os seguintes parâmetros:

| Parâmetro | Valor |
|---|---|
| ServerName | Instância SQL Server de destino |
| SourceServerName | Instância SQL Server de origem |
| SourceDBName | MoreRhythm |
| StagingAreaDBName | MR_StagingArea |
| DataMartDBName | MR_DataMart |
| PackagePath | Caminho local da raiz do repositório |

Após a configuração dos parâmetros, executar o pacote `main.dtsx`, responsável pela orquestração do processo ETL.