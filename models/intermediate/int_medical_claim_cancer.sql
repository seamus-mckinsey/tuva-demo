with stg_medical_claim as (
    
    select * from {{ ref('stg_medical_claim') }}

),

revenue_center_ref as (
    
    select * from terminology.revenue_center

),

cancer_medical_claims as (

    select
        -- identifiers
        s.claim_id,
        s.claim_line_number,
        s.person_id,
        s.member_id,

        -- dates
        s.claim_start_date,
        s.claim_end_date,
        s.paid_date,
                
        -- financial amounts
	s.paid_amount,
	s.allowed_amount,
	s.charge_amount,
	s.coinsurance_amount,
	s.copayment_amount,
	s.deductible_amount,
	s.total_cost_amount,

        -- Collapse all 25 diagnosis_codes
        COALESCE(
        s.diagnosis_code_1,
        s.diagnosis_code_2,
        s.diagnosis_code_3,
        s.diagnosis_code_4,
        s.diagnosis_code_5,
        s.diagnosis_code_6,
        s.diagnosis_code_7,
        s.diagnosis_code_8,
        s.diagnosis_code_9,
        s.diagnosis_code_10,
        s.diagnosis_code_11,
        s.diagnosis_code_12,
        s.diagnosis_code_13,
        s.diagnosis_code_14,
        s.diagnosis_code_15,
        s.diagnosis_code_16,
        s.diagnosis_code_17,
        s.diagnosis_code_18,
        s.diagnosis_code_19,
        s.diagnosis_code_20,
        s.diagnosis_code_21,
        s.diagnosis_code_22,
        s.diagnosis_code_23,
        s.diagnosis_code_24,
        s.diagnosis_code_25
        ) AS diagnosis_code,

        
        -- REVENUE CENTER DETAILS (from reference table)
        r.revenue_center_description,    

        -- CANCER_TYPE
	case
    	when diagnosis_code like 'C50%' then 'breast'
    	when diagnosis_code like 'C33%' or diagnosis_code like 'C34%' then 'lung'
    	when diagnosis_code like 'C18%' or diagnosis_code like 'C19%' or diagnosis_code like 'C20%' then 'colorectal'
    	when diagnosis_code like 'C61%' then 'prostate'
    	when diagnosis_code like 'C25%' then 'pancreatic'
    	when diagnosis_code like 'C22%' then 'liver'
    	when diagnosis_code like 'C16%' then 'gastric'
    	when diagnosis_code like 'C15%' then 'esophageal'
    	when diagnosis_code like 'C00%' or diagnosis_code like 'C01%' or diagnosis_code like 'C02%'
         or diagnosis_code like 'C03%' or diagnosis_code like 'C04%' or diagnosis_code like 'C05%'
         or diagnosis_code like 'C06%' or diagnosis_code like 'C07%' or diagnosis_code like 'C08%'
         or diagnosis_code like 'C09%' or diagnosis_code like 'C10%' or diagnosis_code like 'C11%'
         or diagnosis_code like 'C12%' or diagnosis_code like 'C13%' or diagnosis_code like 'C14%'
         or diagnosis_code like 'C30%' or diagnosis_code like 'C31%' or diagnosis_code like 'C32%'
        	then 'head_and_neck'
    	when diagnosis_code like 'C51%' or diagnosis_code like 'C52%' or diagnosis_code like 'C53%'
         or diagnosis_code like 'C54%' or diagnosis_code like 'C55%' or diagnosis_code like 'C56%'
         or diagnosis_code like 'C57%' or diagnosis_code like 'C58%'
        	then 'gynecologic'
    	when diagnosis_code like 'C64%' or diagnosis_code like 'C65%' or diagnosis_code like 'C66%'
         or diagnosis_code like 'C67%' or diagnosis_code like 'C68%'
        	then 'genitourinary'
    	when diagnosis_code like 'C70%' or diagnosis_code like 'C71%' or diagnosis_code like 'C72%'
        	then 'brain_cns'
    	when diagnosis_code like 'C43%' then 'melanoma'
    	when diagnosis_code like 'C44%' then 'non_melanoma_skin'
    	when diagnosis_code like 'C47%' or diagnosis_code like 'C48%' or diagnosis_code like 'C49%'
        	then 'sarcoma'
    	when diagnosis_code like 'C73%' or diagnosis_code like 'C74%' or diagnosis_code like 'C75%'
        	then 'endocrine'
    	when diagnosis_code like 'C90%' then 'multiple_myeloma'
    	when diagnosis_code like 'C91%' or diagnosis_code like 'C92%' or diagnosis_code like 'C93%'
         or diagnosis_code like 'C94%' or diagnosis_code like 'C95%'
        	then 'leukemia'
    	when diagnosis_code like 'C81%' or diagnosis_code like 'C82%' or diagnosis_code like 'C83%'
         or diagnosis_code like 'C84%' or diagnosis_code like 'C85%' or diagnosis_code like 'C86%'
         or diagnosis_code like 'C96%'
        	then 'lymphoma'
    	when diagnosis_code like 'C%'
        	then 'other_solid_tumor'
    	else 'non_cancer'
	end as cancer_type,
    
        
        -- CARE SETTING
	case
    		when s.revenue_center_code BETWEEN '0450' AND '0459'
        	then 'emergency'
   		when s.revenue_center_code BETWEEN '0100' AND '0199'
        		OR s.revenue_center_code BETWEEN '0200' AND '0209'
        	then 'inpatient'
    		when s.revenue_center_code IS NOT NULL
        	then 'outpatient'
    		else 'other'
	end as care_setting
     
    from stg_medical_claim s
    left join revenue_center_ref r
        on s.revenue_center_code = r.revenue_center_code
    where s.diagnosis_code_type like 'icd-10%' 
    and diagnosis_code like 'C%' 
)

select * from cancer_medical_claims 