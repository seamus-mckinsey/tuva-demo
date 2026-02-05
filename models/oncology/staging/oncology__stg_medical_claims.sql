{{
  config(
    schema='oncology_staging',
    tags=['oncology', 'staging'],
  )
}}

select
  person_id
  , claim_id
  , encounter_type
  , paid_amount
from {{ ref('core__medical_claim') }}
where paid_amount is not null
  and paid_amount > 0
