{{
  config(
    schema='oncology_staging',
    tags=['oncology', 'staging'],
  )
}}

/*
  Identify conditions that represent cancer/neoplasm using ICD-10-CM.
  https://www.icd10data.com/ICD10CM/Codes/C00-D49
  Neoplasms C00-D49
  but since we are looking at active Cancer, im narrowing the focus down to
  condition_code like 'C%'
*/

select
  person_id
  , normalized_code
from {{ ref('core__condition') }}
where normalized_code_type = 'icd-10-cm'
  and normalized_code like 'C%'
