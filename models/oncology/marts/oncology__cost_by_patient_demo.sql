{{
  config(
    schema='oncology_marts',
    tags=['oncology', 'marts'],
  )
}}

select
  ap.cancer_type
  , ap.sex
  , ap.race
  , count(distinct ap.person_id) as patient_count
  , round(avg(extract(year from current_date) - extract(year from ap.birth_date)),0) as avg_age
  , sum(case when ap.death_date is not null then 1 else 0 end) as deceased_count
  , round(sum(pc.total_cost),2) as total_cost
  , round(avg(pc.total_cost),2) as avg_cost_per_patient
  , round(sum(pc.medical_cost),2) as total_medical_cost
  , round(sum(pc.pharmacy_cost),2) as total_pharmacy_cost
from {{ ref('oncology__int_active_cancer_patients') }} ap
inner join {{ ref('oncology__int_patient_costs') }} pc
  on ap.person_id = pc.person_id
group by ap.cancer_type, ap.sex, ap.race
order by ap.cancer_type, total_cost desc