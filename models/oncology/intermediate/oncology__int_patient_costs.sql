{{
  config(
    schema='oncology_intermediate',
    tags=['oncology', 'intermediate'],
  )
}}

/*
  Patient total cost preparation: medical and pharmacy costs separated for cost driver analysis.
*/

with medical_costs as (
  select
    person_id
    , sum(paid_amount) as total_medical_cost
  from {{ ref('oncology__stg_medical_claims') }}
  where person_id in (select person_id from {{ ref('oncology__int_active_cancer_patients') }})
  group by person_id
),

pharmacy_costs as (
  select
    person_id
    , sum(paid_amount) as total_pharmacy_cost
  from {{ ref('oncology__stg_pharmacy_claims') }}
  where person_id in (select person_id from {{ ref('oncology__int_active_cancer_patients') }})
  group by person_id
),

combined_costs as (
  select
    coalesce(m.person_id, p.person_id) as person_id
    , coalesce(m.total_medical_cost, 0) as medical_cost
    , coalesce(p.total_pharmacy_cost, 0) as pharmacy_cost
  from medical_costs m
  full outer join pharmacy_costs p
    on m.person_id = p.person_id
)

select
  person_id
  , medical_cost
  , pharmacy_cost
  , medical_cost + pharmacy_cost as total_cost
  , case
      when medical_cost + pharmacy_cost = 0 then 'No Cost'
      when pharmacy_cost / nullif(medical_cost + pharmacy_cost, 0) >= 0.6 then 'Pharmacy-Driven'
      when pharmacy_cost / nullif(medical_cost + pharmacy_cost, 0) between 0.2 and 0.6 then 'Mixed'
      else 'Medical-Driven'
    end as cost_driver
from combined_costs