
# Oncology Cost Analysis

## Overview
This project identifies active cancer patients using claims data and analyzes their cost drivers to support Color's clinical and financial decision-making.

---

## Methodology

### Cancer Definition
**Active Cancer Patient Criteria:**
1. **Diagnosis**: Patients with ICD-10-CM codes beginning with "C" (malignant neoplasms, C00-C96)
2. **Active Treatment**: Must have at least one encounter with paid amount > $0 within the last 6 months (not using the time filter in this project because of data limitation)

**ICD-10-CM Code Selection:**
- Focused on the "C" prefix codes representing malignant neoplasms
- Excluded codes starting with "D" (benign/uncertain behavior neoplasms) to focus on active cancer treatment
- Reference: https://www.icd10data.com/ICD10CM/Codes/C00-D49

**Primary Cancer Type Assignment:**
- Determined by the most frequently occurring ICD-10 3-character category
- Mapped to human-readable categories
- Reference: https://www.icd10data.com/ICD10CM/Codes/C00-D49

### Cost Driver Classification
Patients are classified based on the proportion of pharmacy vs. medical costs:
- **Pharmacy-Driven**: ≥60% of total costs from pharmacy claims
- **Mixed**: 20-60% of total costs from pharmacy claims
- **Medical-Driven**: <20% of total costs from pharmacy claims

### Data Ambiguities
1. **Active Cancer Patient Criteria**: My definition is arbitary and probably nowhere close to what it should have been
2. **Multiple Cancer Diagnoses**: Assigned primary cancer type based on diagnosis frequency (mode)
3. **Care Setting Granularity**: Encounter group seemed too high level while encounter type seemed too granular, there is probably a good middle ground logic

---

## Key Findings
1. Oncology spend is highly concentrated in a few cancer types: Skin Cancer, Male Genital Cancer and Breast Caner; Top 3 cancer types ~69% of total oncology spend.
2. High-cost patients are not always the most common cancers: Metastatic/Unspecified, Avg Paid per Patient $80,851.
3. Inpatient care is the single largest cost setting, 33%.
4. Oncology costs are overwhelmingly medical, not pharmacy.
5. Pharmacy driven patients exist but are niche and expensive.


---

## Project Structure

```
oncology/
├── staging/
│   ├── oncology__stg_cancer_conditions.sql
│   ├── oncology__stg_encounters.sql
│   ├── oncology__stg_medical_claims.sql
│   ├── oncology__stg_pharmacy_claims.sql
│   └── oncology__stg_patients.sql
├── intermediate/
│   ├── oncology__int_active_cancer_patients.sql
│   └── oncology__int_patient_costs.sql
└── marts/
    ├── oncology__cost_by_cancer_type.sql
    ├── oncology__cost_by_care_setting.sql
    ├── oncology__cost_by_driver.sql
    └── oncology__cost_by_patient_demo.sql
```

### Model Descriptions

**Staging Models:**
- Filter source data to relevant records (cancer conditions, paid claims)
- Minimal transformations, preserve grain

**Intermediate Models:**
- `int_active_cancer_patients`: Cohort definition with 6-month active treatment logic
- `int_patient_costs`: Cost aggregation and driver classification

**Mart Models:**
- All payment amounts rounded to 2 decimal places
- `cost_by_cancer_type`: Patient counts and costs by cancer type
- `cost_by_care_setting`: Medical costs by encounter type
- `cost_by_driver`: Cost breakdown by pharmacy vs. medical driver and cancer type
- `cost_by_patient_demo`: Demographic profiles by cancer type

---

## AI Usage Log

### Tools Used
**Cursor** for doc parsing, generation and debugging

### How AI Accelerated the Build

1. **ICD-10 Code Mapping**
   - Mapped 3-character codes to human-readable cancer types

2. **Documentation**
   - Generated initial YAML schema documentation
   - Drafted README structure and content

3. **Debugging**
   - Fixed missing columns

### AI Corrections
1. **ICD-10 Code Mapping**
   - Source human-reable cancer types from somwhere which doesn't align with https://www.icd10data.com/ICD10CM/Codes/C00-D49, had to feed the mapping for it to parse correctly.
