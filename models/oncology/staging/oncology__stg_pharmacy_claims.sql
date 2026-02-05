{{
  config(
    schema='oncology_staging',
    tags=['oncology', 'staging'],
  )
}}

select
  person_id
  , paid_amount
from {{ ref('core__pharmacy_claim') }}
where paid_amount is not null
  and paid_amount > 0
