*=========================================================
* FIGURA 8 — Leave-one-out: IPSEL ~ RILE
* (Tabla 4 / Cuadro 10, columna (3): Y = ipsel_74, X = rile_final + Ln VAB)
*=========================================================
clear all
set more off

local yvar_var    ipsel_74
local yvar_label  "IPSEL"
local xvar_var    rile_final
local xvar_label  "RILE"
local provvar     provincia

local fignum      8   // <-- ajustar al número real de figura
local outname     "Figura`fignum'_LeaveOneOut_`yvar_label'_`xvar_label'"

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/TABLAS"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/DRIL_v3_3_completa_RILE7_1.dta", clear

confirm variable `yvar_var'
confirm variable `xvar_var'
confirm variable `provvar'
confirm variable ln_vab_pc_2024

* --- Coeficiente y N con la muestra completa (referencia para el gráfico) ---
* Especificación con control Ln VAB pc (replica columna (3) del Cuadro 10)
quietly reg `yvar_var' `xvar_var' ln_vab_pc_2024, robust
scalar b_full  = _b[`xvar_var']
local  N_full  = e(N)
local  N_run   = `N_full' - 1
local  bfull_fmt : display %5.3f b_full

*---------------------------------------------------------
* LOOP LEAVE-ONE-OUT
*---------------------------------------------------------
levelsof `provvar', local(provincias)

tempname postH
tempfile resfile
postfile `postH' str40 provincia double(b se n) using "`resfile'", replace

foreach p of local provincias {
    quietly reg `yvar_var' `xvar_var' ln_vab_pc_2024 if `provvar' != "`p'", robust
    post `postH' ("`p'") (_b[`xvar_var']) (_se[`xvar_var']) (e(N))
}
postclose `postH'

preserve
use "`resfile'", clear

gen df   = n - 3   // 3 parámetros: constante, X y Ln VAB
gen t90  = invttail(df, 0.05)
gen ci_low  = b - t90*se
gen ci_high = b + t90*se

sort provincia
gen orden = _N - _n + 1
local N = _N

cap which labmask
if _rc ssc install labutil, replace
labmask orden, values(provincia)

* Resumen numérico para leer antes de escribir la nota del gráfico
list provincia b se ci_low ci_high, noobs sep(0)
summarize b
di as result "Coef. muestra completa: " %6.3f b_full ///
    " | Rango leave-one-out: [" %6.3f r(min) ", " %6.3f r(max) "]"

local notetext "Figura `fignum'. Línea sólida: coeficiente con la muestra completa (N=`N_full', b=`bfull_fmt'). Línea punteada: cero."

*---------------------------------------------------------
* GRAFICO
*---------------------------------------------------------
twoway ///
    (rcap ci_low ci_high orden, horizontal lcolor(navy) lwidth(medthick)) ///
    (scatter orden b, msymbol(O) mcolor(orange) msize(medium)) ///
    , ///
    xline(0, lcolor(gs10) lpattern(dash)) ///
    xline(`=b_full', lcolor(black) lwidth(thin)) ///
    xlabel(, labsize(small)) ///
    ylabel(1(1)`N', valuelabel angle(0) labsize(small)) ///
    ytitle("") ///
    xtitle("Efecto de `xvar_label' sobre `yvar_label' (coeficiente)", size(small)) ///
    title("Leave-one-out", size(large) justification(center)) ///
    subtitle("Control: Ln VAB per cápita. Errores robustos, N=`N_run' por corrida", size(small) justification(center)) ///
    legend(off) ///
    graphregion(color(white)) plotregion(color(white)) ///
    ysize(9) xsize(7) ///
    note(`"`notetext'"', size(vsmall) justification(center))

graph export "`outname'.png", replace width(1600)
graph save   "`outname'.gph", replace

di as result "Gráfico exportado a: `outname'.png (y .gph)"

restore

*=========================================================
* FIN
*=========================================================
