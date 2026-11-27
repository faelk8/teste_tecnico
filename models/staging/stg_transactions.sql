with source as (
    select
        trim(cast(transaction_id as varchar)) as transaction_id,
        trim(cast(client_id as varchar)) as client_id,
        upper(trim(cast(asset_ticker as varchar))) as asset_ticker,
        upper(trim(cast(operation as varchar))) as operation,
        try_cast(quantity as decimal(18, 4)) as quantity,
        try_cast(unit_price as decimal(18, 4)) as unit_price,
        try_cast(transaction_date as date) as transaction_date
    from {{ source('raw', 'transactions') }}
)
select transaction_id, client_id, asset_ticker, operation, quantity,
       unit_price, transaction_date
from source
where transaction_id is not null and transaction_id <> ''
  and client_id is not null and client_id <> ''
  and asset_ticker is not null and asset_ticker <> ''
  and operation in ('BUY', 'SELL')
  and quantity > 0 and unit_price > 0
  and transaction_date is not null
