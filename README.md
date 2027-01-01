# Educational Pathways, Cognitive Dispositions, and Extremist Attitudes in Khyber Pakhtunkhwa

**Author:** Naveed Ali, CECOS University of IT & Emerging Sciences, Peshawar, Pakistan  
**Fieldwork:** January–March 2025 ($N = 493$ undergraduates, five departments, Khyber Pakhtunkhwa, Pakistan)

Replication data, Stata 17 code, logs, figures, survey instruments, and manuscript files.

## Files

```
.
├── README.md
├── DATA DICTIONARY.md
├── data/
│   ├── survey data clean.dta
│   ├── survey data clean.csv
│   └── survey data clean.xlsx
├── scripts/
│   └── 02 run stata analysis.do
├── outputs/
│   ├── stata analysis results.log
│   ├── measurement Models.log
│   └── regression terms.csv
├── figures/
│   ├── Figure1_Schooling_Composition.png
│   ├── Figure2_Schooling_Associations.png
│   ├── Figure3_Department_Contrasts.png
│   ├── FIGURE S1.png
│   ├── FIGURE S1.svg
│   ├── FIGURE S2.png
│   └── FIGURE S2.svg
├── instruments/
│   ├── README.md
│   ├── Survey Booklet.docx
│   ├── extremism scale urdu.docx
│   └── original scales/
└── manuscript/
    ├── Final Manuscript.docx
    └── references.bib
```

## Data Notes

- 500 IDs recruited; 7 incomplete forms (IDs 337, 344, 353, 393, 439, 462, 488) excluded, leaving $N = 493$ (Islamic Studies = 101, English = 96, History = 95, International Relations = 100, Political Science = 101).
- Three single-item anomalies coded missing rather than imputed: `E8` (ID 109), `OE9` (ID 30), and `SD5` (ID 455).
- ID 330 (Year 1, age 29) and ID 95 (uniform 5s on `CT1`–`CT10`) retained; sensitivity check excluding all 5 flagged records ($n = 488$) is included in `scripts/02 run stata analysis.do`.
- Five-item factual quizzes dropped due to poor within-form reliability (KR-20 from `-.125` to `.187`).

## Replication (Stata 17)

```stata
cd "/path/to/repository"
do "scripts/02 run stata analysis.do"
```
