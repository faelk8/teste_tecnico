select
    transaction_id,
    client_id,
    asset_ticker,
    operation,
    quantity,
    unit_price,
    quantity * unit_price as gross_amount,
    transaction_date,
    {{ operation_sign('operation') }} as operation_sign,
    quantity * {{ operation_sign('operation') }} as signed_quantity,
    quantity * unit_price * {{ operation_sign('operation') }} as signed_amount
from {{ ref('stg_transactions') }}
