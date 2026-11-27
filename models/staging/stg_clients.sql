with source as (
    select
        cast(client_id as varchar) as client_id,
        trim(cast(name as varchar)) as client_name,
        trim(cast(city as varchar)) as city,
        upper(trim(cast(state as varchar))) as state,
        try_cast(created_at as date) as created_at
    from {{ source('raw', 'clients') }}
),
valid_clients as (
    select *
    from source
    where client_id is not null and client_id <> ''
      and client_name is not null and client_name <> ''
      and city is not null and city <> ''
      and state is not null and state <> ''
      and created_at is not null
),  
deduplicated as (
    select *, row_number() over (
        partition by client_id
        order by created_at desc, client_name, city, state
    ) as row_num
    from valid_clients
)
select client_id, client_name, city, state, created_at
from deduplicated
where row_num = 1
