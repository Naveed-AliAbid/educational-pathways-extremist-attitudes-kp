* Analysis and publication figure script for undergraduate survey study (N = 493)
* Run from the project root directory in Stata 17.

version 17.0
clear all
set more off
capture log close

* Editorial serif typography for all exported figures
graph set window fontface "Georgia"

* ------------------------------------------------------------------------------
* 1. Load cleaned dataset and verify integrity
* ------------------------------------------------------------------------------
log using "outputs/stata analysis results.log", text replace

use "data/survey data clean.dta", clear
assert _N == 493
isid ID
assert inlist(Madrassa, 0, 1)
assert inrange(Dept, 1, 5)
assert inrange(Year, 1, 4)

* Verify exact composite-to-item agreement
egen double chk_exm = rowmean(E1-E14)
egen double chk_opm = rowmean(OE1-OE10)
egen double chk_ct  = rowmean(CT1-CT10)
egen double chk_rel = rowmean(R1-R10)
egen double chk_sda = rowtotal(SD1-SD10)
assert abs(EXM - chk_exm) < 1e-8
assert abs(OPM - chk_opm) < 1e-8
assert abs(CT  - chk_ct)  < 1e-8
assert abs(REL - chk_rel) < 1e-8
assert abs(SDA - chk_sda) < 1e-8
drop chk_*

* ------------------------------------------------------------------------------
* 2. Sample composition, descriptive statistics, reliability, and correlations
* ------------------------------------------------------------------------------
display _n "=== TABLE 1: DISCIPLINE BY PRIOR MADRASSA SCHOOLING ==="
tabulate Dept Madrassa, row col

display _n "=== BACKGROUND CHARACTERISTICS BY PRIOR MADRASSA SCHOOLING ==="
tabulate Income Madrassa, col
tabulate Location Madrassa, col
tabulate Gender Madrassa, col
tabulate Year Madrassa, col
tabstat Age, by(Year) statistics(n mean sd min max)

display _n "=== TABLE 2: PRINCIPAL MEASURES BY PRIOR MADRASSA SCHOOLING ==="
tabstat EXM OPM CT REL SDA, statistics(n mean sd min max)
tabstat EXM OPM CT REL SDA, by(Madrassa) statistics(n mean sd)

display _n "=== INTERNAL CONSISTENCY (CRONBACH'S ALPHA) ==="
alpha E1-E14, asis
alpha OE1-OE10, asis
alpha CT1-CT10, asis
alpha R1-R10, asis
alpha SD1-SD10, asis

display _n "=== BIVARIATE CORRELATIONS ==="
pwcorr EXM OPM CT REL POLORI SDA Age Madrassa, sig

display _n "=== DEPARTMENTAL DESCRIPTIVES AND ONE-WAY ANOVA ==="
tabstat EXM OPM CT REL, by(Dept) statistics(n mean sd)
oneway EXM Dept
oneway OPM Dept
oneway CT Dept
oneway REL Dept

display _n "=== WITHIN-DEPARTMENT UNADJUSTED SCHOOLING MEANS ==="
table (Dept) (Madrassa), statistic(count EXM) statistic(mean EXM) statistic(sd EXM)

* ------------------------------------------------------------------------------
* 3. Figure 1: Recorded Prior Madrassa Schooling across Academic Disciplines
* ------------------------------------------------------------------------------
preserve
quietly summarize Madrassa
local overall_pct = 100 * r(mean)
local overall_lbl : display %4.1f `overall_pct'

collapse (sum) yes=Madrassa (count) total=Madrassa, by(Dept)
gen percent = 100 * yes / total
gen y_pct = percent + 3.4
gen y_cnt = percent + 0.9
gen str12 lbl_pct = string(percent, "%4.1f") + "%"
gen str16 lbl_cnt = "(" + string(yes) + "/" + string(total) + ")"

twoway ///
    (bar percent Dept if Dept == 1, barwidth(0.56) fcolor("38 78 104") lcolor("28 58 78") lwidth(vthin)) ///
    (bar percent Dept if Dept > 1,  barwidth(0.56) fcolor("96 125 148") lcolor("72 96 116") lwidth(vthin)) ///
    (scatter y_pct Dept, msymbol(none) mlabel(lbl_pct) mlabposition(0) mlabsize(medsmall) mlabcolor("28 34 40")) ///
    (scatter y_cnt Dept, msymbol(none) mlabel(lbl_cnt) mlabposition(0) mlabsize(vsmall) mlabcolor("100 108 116")), ///
    yline(`overall_pct', lcolor("168 72 48") lpattern(shortdash) lwidth(thin)) ///
    text(37.6 3.55 "{it:Overall sample mean: `overall_lbl'%}", size(vsmall) color("150 62 42") place(e)) ///
    xlabel(1 `""Islamic" "Studies""' 2 "English" 3 "History" 4 `""International" "Relations""' 5 `""Political" "Science""', ///
        labsize(small) labcolor("38 44 50") tlength(1.2) tlcolor("90 98 106")) ///
    ylabel(0(10)50, angle(horizontal) labsize(small) labcolor("55 62 70") ///
        tlength(1.2) tlcolor("90 98 106") grid glcolor("236 239 242") glwidth(vthin)) ///
    ytitle("Recorded prior madrassa schooling (%)", size(medsmall) color("32 38 44") margin(0 3 0 0)) ///
    xtitle("") ///
    yscale(range(0 54) lcolor("75 82 90") lwidth(vthin)) ///
    xscale(range(0.45 5.55) lcolor("75 82 90") lwidth(vthin)) ///
    graphregion(color(white) lcolor(white) margin(3 4 3 3)) ///
    plotregion(color(white) lstyle(none) margin(2 2 0 2)) ///
    xsize(7.2) ysize(4.0) ///
    legend(off) scheme(s1color)
graph export "figures/Figure1_Schooling_Composition.png", width(3000) replace
restore

* ------------------------------------------------------------------------------
* 4. Regression sequence (HC3) and sensitivity models (Tables 3-6)
* ------------------------------------------------------------------------------
tempname results
postfile `results' str28 model str32 term double b se lo hi p n r2 using "outputs/regression_terms.dta", replace

* S0: Unadjusted schooling
regress EXM Madrassa, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S0") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* S1: Plus current background (income, locality, age, gender)
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S1") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* S2: Plus academic discipline
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S2") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* S3: Main full conditional model (plus OPM and CT)
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S3") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* D0-D3: Departmental contrasts (reference = Islamic Studies)
regress EXM ib1.Dept, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("D0") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

regress EXM ib1.Dept ib1.Income ib1.Location Age ib1.Gender, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("D1") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

regress EXM ib1.Dept ib1.Income ib1.Location Age ib1.Gender Madrassa, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("D2") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

regress EXM ib1.Dept ib1.Income ib1.Location Age ib1.Gender Madrassa OPM CT, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("D3") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* Sensitivity models (Table 6)
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT REL, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S4_religiosity") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT REL POLORI ib1.Year, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S5_political_year") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT REL POLORI ib1.Year SDA, vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S6_desirability") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* Sensitivity: Excluding the 5 documented anomaly/edge cases (IDs 30, 95, 109, 330, 455)
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT if !inlist(ID, 30, 95, 109, 330, 455), vce(hc3)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S3_no_anomalies") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

* Sensitivity: Clustered by department_unit_id (15 units)
regress EXM Madrassa ib1.Income ib1.Location Age ib1.Gender ib1.Dept OPM CT, vce(cluster department_unit_id)
matrix T = r(table)
local terms : colnames T
local j = 0
foreach term of local terms {
    local ++j
    if T[2,`j'] > 0 & T[2,`j'] < . post `results' ("S3_cluster_unit") ("`term'") (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j']) (T[4,`j']) (e(N)) (e(r2))
}

postclose `results'

* Exploratory interaction checks
display _n "=== SCHOOLING BY DEPARTMENT INTERACTION CHECK ==="
regress EXM i.Madrassa##ib1.Dept ib1.Income ib1.Location Age ib1.Gender OPM CT, vce(hc3)
testparm i.Madrassa#i.Dept

display _n "=== ACADEMIC YEAR SENSITIVITY WITHOUT AGE ==="
regress EXM Madrassa ib1.Income ib1.Location ib1.Gender ib1.Dept OPM CT REL POLORI ib1.Year, vce(hc3)

* Export regression terms to CSV
preserve
use "outputs/regression_terms.dta", clear
export delimited using "outputs/regression terms.csv", replace

* ------------------------------------------------------------------------------
* 5. Figure 2: Schooling Associations across Adjustment Sets (S0-S3)
* ------------------------------------------------------------------------------
keep if inlist(model, "S0", "S1", "S2", "S3") & term == "Madrassa"
gen y = 4 - real(substr(model, 2, 1))
gen y_lbl = y + 0.25
gen str32 est_lbl = string(b, "%5.3f") + "  [" + string(lo, "%5.3f") + ", " + string(hi, "%5.3f") + "]"

twoway ///
    (rcap lo hi y if model != "S3", horizontal lcolor("54 88 116") lwidth(medthin) msize(small)) ///
    (scatter y b if model != "S3", mcolor("38 78 104") mlcolor(white) mlwidth(vthin) msymbol(O) msize(medlarge)) ///
    (rcap lo hi y if model == "S3", horizontal lcolor("168 72 48") lwidth(medthick) msize(small)) ///
    (scatter y b if model == "S3", mcolor("168 72 48") mlcolor(white) mlwidth(vthin) msymbol(O) msize(medlarge)) ///
    (scatter y_lbl b if model != "S3", msymbol(none) mlabel(est_lbl) mlabposition(0) mlabsize(vsmall) mlabcolor("55 64 74")) ///
    (scatter y_lbl b if model == "S3", msymbol(none) mlabel(est_lbl) mlabposition(0) mlabsize(vsmall) mlabcolor("146 58 36")), ///
    yline(1.5 2.5 3.5, lcolor("240 242 245") lwidth(vthin)) ///
    xline(0, lcolor("128 136 144") lpattern(dash) lwidth(thin)) ///
    ylabel( ///
        1 "S3: Plus cognitive dispositions" ///
        2 "S2: Plus academic discipline" ///
        3 "S1: Current background" ///
        4 "S0: Unadjusted", ///
        angle(horizontal) labsize(small) labcolor("38 44 50") tlength(1.2) tlcolor("90 98 106") nogrid) ///
    xlabel(0(0.1)0.6, format(%3.1f) labsize(small) labcolor("55 62 70") ///
        tlength(1.2) tlcolor("90 98 106") grid glcolor("236 239 242") glwidth(vthin)) ///
    ytitle("") ///
    xtitle("Difference in extremist attitudes score (B, 95% HC3 CI)", size(medsmall) color("32 38 44") margin(0 0 0 3)) ///
    xscale(range(-0.02 0.63) lcolor("75 82 90") lwidth(vthin)) ///
    yscale(range(0.55 4.65) lcolor("75 82 90") lwidth(vthin)) ///
    graphregion(color(white) lcolor(white) margin(3 5 3 3)) ///
    plotregion(color(white) lstyle(none) margin(2 3 2 2)) ///
    xsize(7.2) ysize(3.9) ///
    legend(off) scheme(s1color)
graph export "figures/Figure2_Schooling_Associations.png", width(3000) replace
restore

* ------------------------------------------------------------------------------
* 6. Figure 3: Academic Discipline Contrasts (D0 Unadjusted vs D3 Conditional)
* ------------------------------------------------------------------------------
preserve
use "outputs/regression_terms.dta", clear
keep if inlist(model, "D0", "D3") & regexm(term, "^[2-5][.]Dept$")
gen y_base = 5 - real(substr(term, 1, 1))
gen y = y_base + cond(model == "D0", 0.16, -0.16)
gen y_lbl = y + cond(model == "D0", 0.19, -0.22)
gen str12 b_lbl = string(b, "%6.3f")

twoway ///
    (rcap lo hi y if model == "D0", horizontal lcolor("54 88 116") lwidth(medthin) msize(small)) ///
    (scatter y b if model == "D0", mcolor("38 78 104") mlcolor(white) mlwidth(vthin) msymbol(O) msize(medlarge)) ///
    (rcap lo hi y if model == "D3", horizontal lcolor("168 72 48") lwidth(medthin) msize(small)) ///
    (scatter y b if model == "D3", mcolor("168 72 48") mlcolor(white) mlwidth(vthin) msymbol(S) msize(medlarge)) ///
    (scatter y_lbl b if model == "D0", msymbol(none) mlabel(b_lbl) mlabposition(0) mlabsize(vsmall) mlabcolor("38 78 104")) ///
    (scatter y_lbl b if model == "D3", msymbol(none) mlabel(b_lbl) mlabposition(0) mlabsize(vsmall) mlabcolor("148 58 36")), ///
    yline(0.5 1.5 2.5, lcolor("236 239 242") lwidth(vthin)) ///
    xline(0, lcolor("128 136 144") lpattern(dash) lwidth(thin)) ///
    ylabel(0 "Political Science" 1 "International Relations" 2 "History" 3 "English", ///
        angle(horizontal) labsize(small) labcolor("38 44 50") tlength(1.2) tlcolor("90 98 106") nogrid) ///
    xlabel(-1.8(0.3)0.0, format(%4.1f) labsize(small) labcolor("55 62 70") ///
        tlength(1.2) tlcolor("90 98 106") grid glcolor("236 239 242") glwidth(vthin)) ///
    ytitle("") ///
    xtitle("Difference from Islamic Studies in extremist attitudes (B, 95% HC3 CI)", size(medsmall) color("32 38 44") margin(0 0 0 3)) ///
    xscale(range(-1.90 0.10) lcolor("75 82 90") lwidth(vthin)) ///
    yscale(range(-0.55 3.65) lcolor("75 82 90") lwidth(vthin)) ///
    graphregion(color(white) lcolor(white) margin(3 5 3 3)) ///
    plotregion(color(white) lstyle(none) margin(2 3 2 2)) ///
    xsize(7.2) ysize(4.2) ///
    legend(order(2 "Unadjusted (D0)" 4 "Fully conditional (D3)") rows(1) position(12) ///
        size(small) color("40 46 52") region(lstyle(none) fcolor(white)) symxsize(4)) ///
    scheme(s1color)
graph export "figures/Figure3_Department_Contrasts.png", width(3000) replace
restore

log close

* ------------------------------------------------------------------------------
* 7. Measurement Models (3-Factor vs 1-Factor CFA & 2-Group Invariance)
* ------------------------------------------------------------------------------
log using "outputs/measurement Models.log", text replace

use "data/survey data clean.dta", clear

display _n "=== THREE-FACTOR CFA (34 ITEMS, MLMV, N=493) ==="
sem (O -> OE1 OE2 OE3 OE4 OE5 OE6 OE7 OE8 OE9 OE10) ///
    (C -> CT1 CT2 CT3 CT4 CT5 CT6 CT7 CT8 CT9 CT10) ///
    (E -> E1 E2 E3 E4 E5 E6 E7 E8 E9 E10 E11 E12 E13 E14), ///
    latent(O C E) nocapslatent standardized method(mlmv)
estat gof, stats(all)

display _n "=== THREE-FACTOR CFA (34 ITEMS, COMPLETE-CASE ML FOR SRMR, N=491) ==="
sem (O -> OE1 OE2 OE3 OE4 OE5 OE6 OE7 OE8 OE9 OE10) ///
    (C -> CT1 CT2 CT3 CT4 CT5 CT6 CT7 CT8 CT9 CT10) ///
    (E -> E1 E2 E3 E4 E5 E6 E7 E8 E9 E10 E11 E12 E13 E14), ///
    latent(O C E) nocapslatent
estat gof, stats(all)

display _n "=== ONE-FACTOR CFA (34 ITEMS, MLMV, N=493) ==="
sem (G -> OE1 OE2 OE3 OE4 OE5 OE6 OE7 OE8 OE9 OE10 ///
          CT1 CT2 CT3 CT4 CT5 CT6 CT7 CT8 CT9 CT10 ///
          E1 E2 E3 E4 E5 E6 E7 E8 E9 E10 E11 E12 E13 E14), ///
    latent(G) nocapslatent standardized method(mlmv)
estat gof, stats(all)

display _n "=== ONE-FACTOR CFA (34 ITEMS, COMPLETE-CASE ML FOR SRMR, N=491) ==="
sem (G -> OE1 OE2 OE3 OE4 OE5 OE6 OE7 OE8 OE9 OE10 ///
          CT1 CT2 CT3 CT4 CT5 CT6 CT7 CT8 CT9 CT10 ///
          E1 E2 E3 E4 E5 E6 E7 E8 E9 E10 E11 E12 E13 E14), ///
    latent(G) nocapslatent
estat gof, stats(all)

* Two-group measurement invariance (Islamic Studies vs Other disciplines) on EXM & OPM
gen grp_isl = (Dept == 1)

display _n "=== 2-GROUP CONFIGURAL INVARIANCE (EXM & OPM, MLMV) ==="
sem (E -> E1-E14) (O -> OE1-OE10), ///
    latent(E O) nocapslatent group(grp_isl) ///
    ginvariant(none) mean(0: E@0 O@0) mean(1: E@0 O@0) method(mlmv)
estat gof, stats(all)

display _n "=== 2-GROUP METRIC INVARIANCE (EXM & OPM, MLMV) ==="
sem (E -> E1-E14) (O -> OE1-OE10), ///
    latent(E O) nocapslatent group(grp_isl) ///
    ginvariant(mcoef) mean(0: E@0 O@0) mean(1: E@0 O@0) method(mlmv)
estat gof, stats(all)

display _n "=== 2-GROUP SCALAR INVARIANCE (EXM & OPM, MLMV) ==="
sem (E -> E1-E14) (O -> OE1-OE10), ///
    latent(E O) nocapslatent group(grp_isl) ///
    ginvariant(mcoef mcons) mean(0: E@0 O@0) method(mlmv)
estat gof, stats(all)

log close
erase "outputs/regression_terms.dta"
