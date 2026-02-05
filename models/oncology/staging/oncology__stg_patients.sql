{{
  config(
    schema='oncology_staging',
    tags=['oncology', 'staging'],
  )
}}

select
  person_id
  , birth_date
  , death_date
  , sex
  , race
from {{ ref('core__patient') }}
