# Data Dictionary

Dataset: `data/survey_data_clean.dta` (mirror files: `survey_data_clean.csv`, `survey_data_clean.xlsx`)
Observations: 493 undergraduates
Variables: 72 (all knowledge quiz items removed)

## 1. Identifiers and Background Variables

| Variable | Description | Type | Coding / Observed Summary |
| :--- | :--- | :--- | :--- |
| `ID` | Participant identifier | Integer | Unique ID from initial recruitment pool (1 to 500; 7 incomplete IDs removed) |
| `institution_id` | Higher education institution | Integer | 3 public institutions in the Mardan area (1 = n = 320; 2 = n = 96; 3 = n = 77) |
| `department_unit_id` | Departmental unit identifier | Integer | 15 institution-by-discipline units (101-105, 201-205, 301-305) |
| `Dept` | Academic discipline | Integer | 1 = Islamic Studies (101); 2 = English (96); 3 = History (95); 4 = International Relations (100); 5 = Political Science (101) |
| `Year` | Academic year of study | Integer | 1 = Year 1 (121); 2 = Year 2 (138); 3 = Year 3 (117); 4 = Year 4 (117) |
| `Age` | Age in completed years | Integer | Range 18 to 29 (M = 21.00, SD = 2.24; includes one mature Year 1 student aged 29, ID 330) |
| `Gender` | Recorded gender | Integer | 1 = Male (269, 54.6%); 2 = Female (224, 45.4%) |
| `Edu` | Degree program | Integer | 1 = BS 4-Year undergraduate degree (493, 100%) |
| `Marital` | Marital status | Integer | 1 = Married (43, 8.7%); 2 = Unmarried (450, 91.3%) |
| `Income` | Household monthly income tier | Integer | 1 = Lower (<30,000 PKR; 139, 28.2%); 2 = Middle (30,000-70,000 PKR; 245, 49.7%); 3 = Upper (>70,000 PKR; 109, 22.1%) |
| `Location` | Residential locality | Integer | 1 = Rural (190, 38.5%); 2 = Urban (303, 61.5%) |
| `Madrassa` | Recorded prior madrassa schooling | Integer | 0 = No prior attendance recorded (319, 64.7%); 1 = Prior attendance recorded (174, 35.3%) |
| `POLORI` | Political orientation self-placement | Integer | Single item from 1 (very liberal/progressive) to 7 (very conservative/traditional); M = 3.77, SD = 1.21 |

## 2. Scale Items and Composite Scores

All stored item columns are in already-keyed scoring direction. Negatively worded items from the original instruments (`OE7`, `OE9`, `CT4`, `CT6`, `SD2`, `SD5`, `SD6`, `SD8`, and `SD10`) were reversed prior to archiving; do not reverse them again when computing composites.

| Scale | Item Columns | Theoretical Range | Scoring Formula | Observed M (SD) | Cronbach's Alpha |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `EXM` (Extremist attitudes) | `E1` to `E14` | 1 to 7 | Mean of available items | 3.437 (0.882) | 0.893 |
| `OPM` (Openness to experience) | `OE1` to `OE10` | 1 to 5 | Mean of available items | 3.263 (0.604) | 0.726 |
| `CT` (Critical thinking disposition) | `CT1` to `CT10` | 1 to 5 | Mean of available items | 3.311 (0.578) | 0.760 |
| `REL` (Religiosity) | `R1` to `R10` | 1 to 5 | Mean of available items | 3.235 (0.595) | 0.798 |
| `SDA` (Social desirability) | `SD1` to `SD10` | 0 to 10 | Sum of available binary items | 5.268 (2.523) | 0.680 |

## 3. Missing Values and Documented Anomalies

Only three cells across the entire 493 x 72 matrix are missing:

- `ID 109` (`E8`): Blank item response retained as missing; `EXM` equals the mean of the remaining 13 items (2.615).
- `ID 30` (`OE9`): Original entry was 0 (outside the valid 1 to 5 scale) and was recoded to missing; `OPM` equals the mean of the remaining 9 items (3.778).
- `ID 455` (`SD5`): Original entry was a non-numeric character and was recoded to missing; `SDA` equals the sum of the remaining 9 items (2).

Two additional records flagged during screening were retained as authentic responses and tested via exclusion sensitivity analysis (`n = 488`): `ID 330` (Year 1 student aged 29) and `ID 95` (uniform score of 5 across `CT1` to `CT10`).

Individual classroom and section identifiers were not collected during fieldwork and are not present in this dataset.
