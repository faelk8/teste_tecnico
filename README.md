# Clube do Valor — projeto dbt

Projeto do teste técnico para transformar os CSVs de clientes e transações em modelos analíticos. Usa dbt Core com DuckDB local, sem necessidade de servidor de banco de dados.

## Pré-requisitos e execução

Requer Python 3.10 ou superior e pip. Na raiz do repositório:

```bash
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
dbt seed
dbt run
dbt test
```

O `dbt seed` carrega os arquivos da pasta `seeds/`. O perfil local está em `profiles.yml`; o banco DuckDB e os artefatos dbt ficam em `target/`. Para reconstruir a fato incremental do zero, use `dbt run --full-refresh`.

## Documentação navegável do dbt

O site gerado está em [`relatorio/documentacao_dbt/index.html`](relatorio/documentacao_dbt/index.html). Para regenerá-lo após alterar modelos ou descrições:

```bash
dbt docs generate --target-path relatorio/documentacao_dbt
```

Para abrir o site via servidor local do dbt:

```bash
dbt docs serve --target-path relatorio/documentacao_dbt
```

## Organização

```text
docs/briefing.html
macros/operation_sign.sql
models/
  staging/       # tipagem, padronização e filtros
  intermediate/  # sinal e valores calculados por transação
  marts/         # dimensão, fato incremental e carteira
seeds/           # CSVs originais
tests/           # teste singular de posição negativa
```

### Decisões de modelagem

- Os CSVs fornecidos estão em `seeds/` sem edição manual dos dados.
- O staging converte tipos e descarta linhas sem campos obrigatórios ou com quantidade/preço inválidos. Clientes são deduplicados por `client_id`; registros sem cidade são descartados.
- A camada intermediate calcula quantidade e valor com sinal: compra positiva e venda negativa. A macro `operation_sign` centraliza essa regra.
- `fact_transactions` é incremental, usa `transaction_id` como chave de substituição e `transaction_date` como cursor. A estratégia padrão do adaptador DuckDB substitui linhas pela chave; o filtro inclui a data máxima já carregada para reprocessar outras transações do mesmo dia.
- `mart_client_portfolio` agrega posição líquida em quantidade e valor financeiro por cliente e ativo.

## Qualidade dos dados

O staging descarta a transação sem cliente (`T021`) e a transação com quantidade negativa (`T037`), além do cadastro de cliente com cidade ausente e duplicidades de `client_id`. Os testes genéricos verificam nulidade, unicidade e valores aceitos nas saídas tratadas.

O teste singular `assert_no_negative_position` retorna posições agregadas abaixo de zero. No conjunto fornecido, encontra seis pares cliente/ativo com saldo negativo, incluindo C5 em BBDC4, cuja venda excede as compras. Assim, o comando `dbt test` deve apontar essas falhas esperadas e terminar com código diferente de zero enquanto as posições negativas existirem; os demais testes devem passar. Depois de corrigir a fonte ou a regra de negócio, o singular deve retornar zero linhas.
