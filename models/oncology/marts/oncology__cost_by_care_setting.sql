{{
  config(
    schema='oncology_marts',
    tags=['oncology', 'mart'],
  )
}}


with care_setting_summary as (
  select
    mc.encounter_type as care_setting
    , count(distinct mc.person_id) as patient_count
    , count(distinct mc.claim_id) as claim_count
    , round(sum(mc.paid_amount),2) as total_paid
  from {{ ref('oncology__stg_medical_claims') }} mc
  where mc.person_id in (select person_id from {{ ref('oncology__int_active_cancer_patients') }})
  group by mc.encounter_type
)

select
  care_setting
  , patient_count
  , claim_count
  , total_paid
  , round(round((total_paid / sum(total_paid) over ()),2) * 100,2) as pct_total_oncology_spend
from care_setting_summary
order by total_paid desc
