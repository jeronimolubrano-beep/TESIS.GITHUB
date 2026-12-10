*=========================================================
* FIGURA 6 — Leave-one-out: Informalidad ~ N_min
*=========================================================
clear all
set more off

local yvar_var    tasa_informal_independientes
local yvar_label  "Informalidad"
local xvar_var    n_min
local xvar_label  "N_min"
local provvar     provincia   // <-- ajustar si tu variable de provincia tiene otro nombre

local fignum      6
local outname     "Figura`fignum'_LeaveOneOut_`yvar_label'_`xvar_label'"

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas/Robustez tabla 3"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

confirm variable `yvar_var'
confirm variable `xvar_var'
confirm variable `provvar'

* --- Coeficiente y N con la muestra completa (referencia para el gráfico) ---
quietly reg `yvar_var' `xvar_var', robust
scalar b_full  = _b[`xvar_var']
local  N_full  = e(N)
local  bfull_fmt : display %4.2f b_full

*---------------------------------------------------------
* LOOP LEAVE-ONE-OUT
*---------------------------------------------------------
levelsof `provvar', local(provincias)

tempname postH
tempfile resfile
postfile `postH' str40 provincia double(b se n) using "`resfile'", replace

foreach p of local provincias {
    quietly reg `yvar_var' `xvar_var' if `provvar' != "`p'", robust
    post `postH' ("`p'") (_b[`xvar_var']) (_se[`xvar_var']) (e(N))
}
postclose `postH'

preserve
use "`resfile'", clear

gen df   = n - 2
gen t90  = invttail(df, 0.05)
gen ci_low  = b - t90*se
gen ci_high = b + t90*se

sort provincia
gen orden = _N - _n + 1
local N = _N

cap which labmask
if _rc ssc install labutil, replace
labmask orden, values(provincia)

local notetext "Figura `fignum'. Línea sólida: coeficiente con la muestra completa (N=`N_full', b=`bfull_fmt'). Línea punteada: cero. CABA es la única provincia cuya exclusión altera sustancialmente el coeficiente."

*---------------------------------------------------------
* GRAFICO
*---------------------------------------------------------
twoway ///
    (rcap ci_low ci_high orden, horizontal lcolor(navy) lwidth(medthick)) ///
    (scatter orden b, msymbol(O) mcolor(orange) msize(medium)) ///
    , ///
    xline(0, lcolor(gs10) lpattern(dash)) ///
    xline(`=b_full', lcolor(black) lwidth(thin)) ///
    xlabel(0(2.5)10, labsize(small)) ///
    ylabel(1(1)`N', valuelabel angle(0) labsize(small)) ///
    ytitle("") ///
    xtitle("Efecto de `xvar_label' sobre `yvar_label' (coeficiente)", size(small)) ///
    title("Leave-one-out", size(large) justification(center)) ///
    subtitle("Regresión bivariada con errores robustos, N=23 por corrida", size(small) justification(center)) ///
    legend(off) ///
    graphregion(color(white)) plotregion(color(white)) ///
    ysize(9) xsize(7) ///
    note(`"`notetext'"', size(vsmall) justification(center))

graph export "`outname'.png", replace width(1600)
graph save   "`outname'.gph", replace

di as result "Gráfico exportado a: `outname'.png (y .gph) en la carpeta Robustez tabla 3"

restore

*=========================================================
* FIN
*=========================================================
