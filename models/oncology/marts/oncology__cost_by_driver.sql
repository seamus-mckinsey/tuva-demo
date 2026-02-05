{{
  config(
    schema='oncology_marts',
    tags=['oncology', 'marts'],
  )
}}

select
  pc.cost_driver
  , ap.cancer_type
  , count(distinct ap.person_id) as patient_count
  , round(sum(pc.total_cost),2) as total_cost
  , round(sum(pc.pharmacy_cost),2) as pharmacy_cost
  , round(sum(pc.medical_cost),2) as medical_cost
from {{ ref('oncology__int_active_cancer_patients') }} ap
inner join {{ ref('oncology__int_patient_costs') }} pc
  on ap.person_id = pc.person_id
group by pc.cost_driver, ap.cancer_type
order by pc.cost_driver, total_cost desc
