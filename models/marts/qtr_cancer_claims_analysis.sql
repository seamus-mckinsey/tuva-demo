with cancer_claims as (
    
    select * from {{ ref('int_medical_claim_cancer') }}

),

qtr_cancer_claims_breakdown as (

    select
        -- grouping dimensions
        cancer_type,
        care_setting,

        
        -- time dimensions
        DATE_PART('quarter', claim_start_date) as claim_quarter,
        
        -- aggregated metrics
        count(distinct person_id) as unique_patients,
        count(distinct claim_id) as total_claims,
        
        -- financial aggregations
        round(cast(sum(total_cost_amount) as decimal(18,2)), 2) as total_cost_amount,
        round(cast(sum(paid_amount) as decimal(18,2)), 2) as total_paid_amount,
        round(cast(sum(allowed_amount) as decimal(18,2)), 2) as total_allowed_amount,
        round(cast(sum(charge_amount) as decimal(18,2)), 2) as total_charge_amount,
        round(cast(sum(coinsurance_amount) as decimal(18,2)), 2) as total_coinsurance_amount,
        round(cast(sum(copayment_amount) as decimal(18,2)), 2) as total_copayment_amount,
        round(cast(sum(deductible_amount) as decimal(18,2)), 2) as total_deductible_amount,
        
    from cancer_claims
    group by 
        cancer_type,
        care_setting,
        DATE_PART('quarter', claim_start_date)
)

select * from qtr_cancer_claims_breakdown