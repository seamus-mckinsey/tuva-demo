with cancer_claims as (
    
    select * from {{ ref('int_medical_claim_cancer') }}

),

cancer_cohort as (

    select
        -- grouping dimensions
        person_id,
        cancer_type,
        care_setting,
        min(claim_start_date) as claim_start_date,
        max(claim_end_date) as claim_end_date,
        
        count(distinct claim_id) as total_claims,
        count(*) as total_claim_lines,
       
        -- financial aggregations
        round(cast(sum(total_cost_amount) as decimal(18,2)), 2) as total_cost_amount,
        round(cast(sum(paid_amount) as decimal(18,2)), 2) as total_paid_amount,
        round(cast(sum(allowed_amount) as decimal(18,2)), 2) as total_allowed_amount,
        round(cast(sum(charge_amount) as decimal(18,2)), 2) as total_charge_amount,
        round(cast(sum(coinsurance_amount) as decimal(18,2)), 2) as total_coinsurance_amount,
        round(cast(sum(copayment_amount) as decimal(18,2)), 2) as total_copayment_amount,
        round(cast(sum(deductible_amount) as decimal(18,2)), 2) as total_deductible_amount,

        -- amount by spend bucket
        case
            when sum(total_cost_amount) > 100000 then 'Very High Spend (>$100K)'
            when sum(total_cost_amount) > 50000 then 'High Spend ($50K-$100K)'
            when sum(total_cost_amount) > 10000 then 'Medium Spend ($10K-$50K)'
            else 'Low Spend (<$10K)'
        end as spend_bucket,
        
    from cancer_claims
    group by 
        person_id,
        cancer_type,
        care_setting,

)

select * from cancer_cohort 