{{
  config(
    schema='oncology_intermediate',
    tags=['oncology', 'intermediate'],
  )
}}

/*
  defining:
  1. active cancer as at least 1 encounter in the last 6 months - this filters out everything so removed.
  2. condition with the most apparence as primary condition
*/

with cancer_conditions as (
  select
    person_id
    , left(normalized_code, 3) as icd10_category
  from {{ ref('oncology__stg_cancer_conditions') }}
),

latest_encounter as (
  select
    person_id
    , max(encounter_start_date) as last_encounter_date
  from {{ ref('oncology__stg_encounters') }}
  group by person_id
),

primary_cancer as (
  select
    person_id
    , icd10_category
    , count(*) as diagnosis_count
    , row_number() over (partition by person_id order by count(*) desc, icd10_category) as rn
  from cancer_conditions
  group by person_id, icd10_category
),

primary_cancer_type as (
  select
    person_id
    , icd10_category as primary_icd10_category
    , case
      -- C00-C14: Malignant neoplasms of lip, oral cavity and pharynx
      when icd10_category between 'C00' and 'C14' then 'Head and Neck Cancer'
      
      -- C15-C26: Malignant neoplasms of digestive organs
      when icd10_category between 'C15' and 'C26' then 'Digestive System Cancer'
      
      -- C30-C39: Malignant neoplasms of respiratory and intrathoracic organs
      when icd10_category between 'C30' and 'C39' then 'Respiratory Cancer'
      
      -- C40-C41: Malignant neoplasms of bone and articular cartilage
      when icd10_category between 'C40' and 'C41' then 'Bone Cancer'
      
      -- C43-C44: Melanoma and other malignant neoplasms of skin
      when icd10_category between 'C43' and 'C44' then 'Skin Cancer'
      
      -- C45-C49: Malignant neoplasms of mesothelial and soft tissue
      when icd10_category between 'C45' and 'C49' then 'Soft Tissue Cancer'
      
      -- C50: Malignant neoplasms of breast
      when icd10_category = 'C50' then 'Breast Cancer'
      
      -- C51-C58: Malignant neoplasms of female genital organs
      when icd10_category between 'C51' and 'C58' then 'Female Genital Cancer'
      
      -- C60-C63: Malignant neoplasms of male genital organs
      when icd10_category between 'C60' and 'C63' then 'Male Genital Cancer'
      
      -- C64-C68: Malignant neoplasms of urinary tract
      when icd10_category between 'C64' and 'C68' then 'Urinary Tract Cancer'
      
      -- C69-C72: Malignant neoplasms of eye, brain and other parts of CNS
      when icd10_category between 'C69' and 'C72' then 'Eye/Brain/CNS Cancer'
      
      -- C73-C75: Malignant neoplasms of thyroid and other endocrine glands
      when icd10_category between 'C73' and 'C75' then 'Endocrine Cancer'
      
      -- C76-C80: Malignant neoplasms of ill-defined, other secondary and unspecified sites
      when icd10_category between 'C76' and 'C80' then 'Metastatic/Unspecified Cancer'
      
      -- C7A: Malignant neuroendocrine tumors
      when icd10_category = 'C7A' then 'Neuroendocrine Tumor'
      
      -- C7B: Secondary neuroendocrine tumors
      when icd10_category = 'C7B' then 'Secondary Neuroendocrine Tumor'
      
      -- C81-C96: Malignant neoplasms of lymphoid, hematopoietic and related tissue
      when icd10_category between 'C81' and 'C96' then 'Hematologic Malignancy'
      
      else 'Other Cancer'
    end as cancer_type
  from primary_cancer
  where rn = 1
)

select
  p.person_id
  , p.birth_date
  , p.death_date
  , p.sex
  , p.race
  , pct.cancer_type
from {{ ref('oncology__stg_patients') }} p
inner join primary_cancer_type pct
  on p.person_id = pct.person_id
inner join latest_encounter le
  on p.person_id = le.person_id
-- where le.last_encounter_date >= current_date - interval '6 months'