*=========================================================
* TABLA 4 — Regulación de entrada, política y competitividad provincial (ESEADE)
* Y1 = pilar1_tamano_estado        (ICP Pilar 1, 0-10, mayor = Estado más chico)
* Y2 = pilar3_desarrollo_economico (ICP Pilar 3, 0-10, mayor = mejor desarrollo económico)
* Y3 = pilar4_capital_humano       (ICP Pilar 4, 0-10, mayor = mejor capital humano)
* Y4 = icp_total_2024              (ICP total, 0-10, año 2024)
* X (una regresión bivariada separada por fila, con y sin control VAB):
*   N_min, rile_prom, pct_anios_pj, pct_pj_2001_2026, pct_pj_2015_2026
* Fuente Y: ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_P_clean.dta (24 provincias)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Primeras tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Bases de datos/DRIL_P_clean.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

reg N_min mort_inf_prom_1990_2024 ln_vab_2024
*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable N_min                       "N_min"
label variable rile_prom                   "RILE"
label variable pct_anios_pj                "% Años PJ"
label variable pct_pj_2001_2026            "% PJ 2001-2026"
label variable pct_pj_2015_2026            "% PJ 2015-2026"
label variable ln_vab_2024                 "Ln VAB 2024"
label variable pilar1_tamano_estado        "Pilar 1: Tamaño del Estado"
label variable pilar3_desarrollo_economico "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano       "Pilar 4: Capital Humano"
label variable icp_total_2024              "ICP Total 2024"

local outfile "Tabla4_ESEADE.rtf"

*=========================================================
* BLOQUE 1: N_min
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg pilar1_tamano_estado N_min, robust
estimates store m1

reg pilar1_tamano_estado N_min ln_vab_2024, robust
estimates store m2

reg pilar3_desarrollo_economico N_min, robust
estimates store m3

reg pilar3_desarrollo_economico N_min ln_vab_2024, robust
estimates store m4

reg pilar4_capital_humano N_min, robust
estimates store m5

reg pilar4_capital_humano N_min ln_vab_2024, robust
estimates store m6

reg icp_total_2024 N_min, robust
estimates store m7

reg icp_total_2024 N_min ln_vab_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(N_min _cons) order(N_min _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Tam. Estado" "Tam. Estado+VAB" "Des. Económico" "Des. Económico+VAB" "Cap. Humano" "Cap. Humano+VAB" "ICP Total" "ICP Total+VAB") ///
    title("Tabla 4. Regulación de entrada, política y competitividad provincial (ESEADE)") ///
    nonotes label

*=========================================================
* BLOQUE 2: RILE
*=========================================================
estimates clear

reg pilar1_tamano_estado rile_prom, robust
estimates store m1

reg pilar1_tamano_estado rile_prom ln_vab_2024, robust
estimates store m2

reg pilar3_desarrollo_economico rile_prom, robust
estimates store m3

reg pilar3_desarrollo_economico rile_prom ln_vab_2024, robust
estimates store m4

reg pilar4_capital_humano rile_prom, robust
estimates store m5

reg pilar4_capital_humano rile_prom ln_vab_2024, robust
estimates store m6

reg icp_total_2024 rile_prom, robust
estimates store m7

reg icp_total_2024 rile_prom ln_vab_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(rile_prom _cons) order(rile_prom _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: % Años PJ
*=========================================================
estimates clear

reg pilar1_tamano_estado pct_anios_pj, robust
estimates store m1

reg pilar1_tamano_estado pct_anios_pj ln_vab_2024, robust
estimates store m2

reg pilar3_desarrollo_economico pct_anios_pj, robust
estimates store m3

reg pilar3_desarrollo_economico pct_anios_pj ln_vab_2024, robust
estimates store m4

reg pilar4_capital_humano pct_anios_pj, robust
estimates store m5

reg pilar4_capital_humano pct_anios_pj ln_vab_2024, robust
estimates store m6

reg icp_total_2024 pct_anios_pj, robust
estimates store m7

reg icp_total_2024 pct_anios_pj ln_vab_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_anios_pj _cons) order(pct_anios_pj _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 4: % PJ 2001-2026
*=========================================================
estimates clear

reg pilar1_tamano_estado pct_pj_2001_2026, robust
estimates store m1

reg pilar1_tamano_estado pct_pj_2001_2026 ln_vab_2024, robust
estimates store m2

reg pilar3_desarrollo_economico pct_pj_2001_2026, robust
estimates store m3

reg pilar3_desarrollo_economico pct_pj_2001_2026 ln_vab_2024, robust
estimates store m4

reg pilar4_capital_humano pct_pj_2001_2026, robust
estimates store m5

reg pilar4_capital_humano pct_pj_2001_2026 ln_vab_2024, robust
estimates store m6

reg icp_total_2024 pct_pj_2001_2026, robust
estimates store m7

reg icp_total_2024 pct_pj_2001_2026 ln_vab_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2001_2026 _cons) order(pct_pj_2001_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 5: % PJ 2015-2026
* (último bloque: se agrega la nota final con leyenda de significancia)
*=========================================================
estimates clear

reg pilar1_tamano_estado pct_pj_2015_2026, robust
estimates store m1

reg pilar1_tamano_estado pct_pj_2015_2026 ln_vab_2024, robust
estimates store m2

reg pilar3_desarrollo_economico pct_pj_2015_2026, robust
estimates store m3

reg pilar3_desarrollo_economico pct_pj_2015_2026 ln_vab_2024, robust
estimates store m4

reg pilar4_capital_humano pct_pj_2015_2026, robust
estimates store m5

reg pilar4_capital_humano pct_pj_2015_2026 ln_vab_2024, robust
estimates store m6

reg icp_total_2024 pct_pj_2015_2026, robust
estimates store m7

reg icp_total_2024 pct_pj_2015_2026 ln_vab_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2015_2026 _cons) order(pct_pj_2015_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB"" agregan Ln VAB 2024 como control (coeficiente omitido por brevedad)." ///
            "Y: pilar1_tamano_estado, pilar3_desarrollo_economico y pilar4_capital_humano (ESEADE ICP, escala 0-10, año 2024); icp_total_2024 (ICP total, mismo año)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 4 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
