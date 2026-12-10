*=========================================================
* LEAVE-ONE-OUT — Cuadro 10, versión reducida
* Se calculan las 6 especificaciones (tabla resumen, todas),
* pero solo se exporta la figura completa para N_min ~ RILE
* (la única mencionada en el cuerpo del texto, Sección 4.2).
*=========================================================
clear all
set more off

cd "/Users/jeron/Documents/TESIS/Dril final?/TABLAS"

local provvar provincia

cap which labmask
if _rc ssc install labutil, replace

* ---------------------------------------------------------
* Tabla resumen (una fila por especificación).
* ---------------------------------------------------------
tempname summaryH
tempfile summaryfile
postfile `summaryH' str20 yvar_label str12 xvar_label ///
    double(b_full min_b max_b) long(n_sig n_total) ///
    using "`summaryfile'", replace

* ---------------------------------------------------------
* Lista de especificaciones: yvar | ylabel | xvar | xlabel | fignum | hacer_figura
* hacer_figura = 1 solo para la que va en el cuerpo del apéndice.
* ---------------------------------------------------------
local specs ///
    "n_min N_min rile_final RILE 7 1" ///
    "ipsel_74 IPSEL rile_final RILE . 0" ///
    "n_min N_min pct_anios_pj_total PctPJ . 0" ///
    "ipsel_74 IPSEL pct_anios_pj_total PctPJ . 0" ///
    "indice_carga_regulatoria IndiceComb rile_final RILE . 0" ///
    "indice_carga_regulatoria IndiceComb pct_anios_pj_total PctPJ . 0"

foreach spec of local specs {

    tokenize `"`spec'"'
    local yvar_var    `1'
    local yvar_label  `2'
    local xvar_var    `3'
    local xvar_label  `4'
    local fignum      `5'
    local hacer_figura `6'
    local outname     "Figura`fignum'_LeaveOneOut_`yvar_label'_`xvar_label'"

    di as text "{hline 60}"
    di as text "Corriendo: `yvar_label' ~ `xvar_label' + Ln VAB"
    di as text "{hline 60}"

    use "/Users/jeron/Documents/TESIS/Dril final?/DRIL_v3_3_completa.dta", clear

    confirm variable `yvar_var'
    confirm variable `xvar_var'
    confirm variable `provvar'
    confirm variable ln_vab_pc_2024

    * --- Coeficiente y N con la muestra completa ---
    quietly reg `yvar_var' `xvar_var' ln_vab_pc_2024, robust
    scalar b_full  = _b[`xvar_var']
    local  N_full  = e(N)
    local  N_run   = `N_full' - 1
    local  bfull_fmt : display %5.3f b_full

    * --- Loop leave-one-out ---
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
    labmask orden, values(provincia)

    * --- Resumen numérico (siempre, para las 6 especificaciones) ---
    summarize b
    local minb = r(min)
    local maxb = r(max)
    count if ci_low > 0 | ci_high < 0
    local nsig = r(N)
    di as result "`yvar_label' ~ `xvar_label': coef. = " %6.3f b_full ///
        " | rango LOO: [" %6.3f `minb' ", " %6.3f `maxb' "]" ///
        " | corridas sig.: `nsig'/`N'"

    post `summaryH' ("`yvar_label'") ("`xvar_label'") (b_full) (`minb') (`maxb') (`nsig') (`N')

    * --- Gráfico: solo si hacer_figura == 1 ---
    if `hacer_figura' == 1 {

        list provincia b se ci_low ci_high, noobs sep(0)

        local notetext "Figura `fignum'. Línea sólida: coeficiente con la muestra completa (N=`N_full', b=`bfull_fmt'). Línea punteada: cero."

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
        di as result "Gráfico exportado: `outname'.png (y .gph)"
    }

    restore
}

postclose `summaryH'

*=========================================================
* TABLA RESUMEN — las 6 especificaciones, una fila cada una
*=========================================================
preserve
use "`summaryfile'", clear

gen str8 nsig_str = string(n_sig) + "/" + string(n_total)

di as text ""
di as text "{hline 70}"
di as text "TABLA RESUMEN — Leave-one-out, Cuadro 10 (control: Ln VAB per cápita)"
di as text "{hline 70}"
list yvar_label xvar_label b_full min_b max_b nsig_str, noobs sep(0) ///
    abbreviate(12)

export delimited using "LOO_resumen_Cuadro10.csv", replace
di as result "Tabla resumen exportada a: LOO_resumen_Cuadro10.csv"

restore

*=========================================================
* FIN — se genera 1 figura (Figura7, N_min~RILE) y 1 tabla
* resumen con las 6 especificaciones (LOO_resumen_Cuadro10.csv)
*=========================================================
