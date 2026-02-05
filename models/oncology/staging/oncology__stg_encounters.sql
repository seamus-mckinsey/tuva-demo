{{
  config(
    schema='oncology_staging',
    tags=['oncology', 'staging'],
  )
}}

select
  person_id
  , encounter_start_date
from {{ ref('core__encounter') }}
where paid_amount is not null
  and paid_amount > 0
