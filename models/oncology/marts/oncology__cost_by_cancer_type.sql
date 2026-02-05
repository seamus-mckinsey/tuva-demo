{{
  config(
    schema='oncology_marts',
    tags=['oncology', 'marts'],
  )
}}

with cancer_type_costs as (
  select
    ap.cancer_type
    , count(distinct ap.person_id) as patient_count
    , round(sum(pc.total_cost),2) as total_paid
    , round(avg(pc.total_cost),2) as avg_paid_per_patient
  from {{ ref('oncology__int_active_cancer_patients') }} ap
  inner join {{ ref('oncology__int_patient_costs') }} pc
    on ap.person_id = pc.person_id
  group by ap.cancer_type
)

select
  cancer_type
  , patient_count
  , total_paid
  , avg_paid_per_patient
  , round((total_paid / sum(total_paid) over ()) * 100,2) as pct_total_oncology_spend
from cancer_type_costs
order by total_paid desc
