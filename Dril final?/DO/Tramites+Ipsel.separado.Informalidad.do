*********** TRAMITES + IPSEL en 1 regresión ***


cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/TABLAS"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/DRIL_v3_3_completa.dta", clear

*=========================================================
* TABLA X — N_min + IPSEL como determinantes conjuntos de
*           la tasa de informalidad de independientes,
*           con controles acumulados (VAB, %PJ)
* Y: tasa_informal_independientes
* X: n_min, ipsel_74 (fijas en las 3 columnas)
*    + ln_vab_pc_2024 (col. 2-3), + pct_anios_pj (col. 3)
* Fuente datos: DRIL_v3_3_completa.dta (24 provincias)
*=========================================================
cap which esttab
if _rc ssc install estout, replace

label variable n_min           "Trámites"
label variable ipsel_74        "IPSEL"
label variable ln_vab_pc_2024  "Ln VAB per cápita"
label variable pct_anios_pj    "% Años PJ"

local outfile "TablaX_TramitesIPSEL_Informalidad.tex"

estimates clear

reg tasa_informal_independientes n_min ipsel_74, robust
estimates store m1

reg tasa_informal_independientes n_min ipsel_74 ln_vab_pc_2024, robust
estimates store m2

reg tasa_informal_independientes n_min ipsel_74 ln_vab_pc_2024 pct_anios_pj, robust
estimates store m3

esttab m1 m2 m3 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min ipsel_74 ln_vab_pc_2024 pct_anios_pj _cons) ///
    order(n_min ipsel_74 ln_vab_pc_2024 pct_anios_pj _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Informalidad (independientes)", pattern(1 0 0) span) ///
    nomtitles ///
    title("Tabla X. Trámites e IPSEL como determinantes de la informalidad, con controles acumulados") ///
    addnote("Columna (1): Trámites + IPSEL. Columna (2): + Ln VAB per cápita 2024. Columna (3): + % Años PJ." ///
            "Trámites = número mínimo de trámites. IPSEL 2023 = Índice Provincial de Servicios en Línea (0-74)." ///
            "Errores estándar robustos entre paréntesis. N=24." ///
            "* p<0.10, ** p<0.05, *** p<0.01.") ///
    nonotes label
	
estimates clear
di "Tabla exportada a: `outfile'"
