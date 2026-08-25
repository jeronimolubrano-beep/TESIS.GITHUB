*=========================================================
* TABLA 4 — ROBUSTEZ "LEAVE-ONE-OUT": EXCLUYENDO FORMOSA
* Regulación de entrada, política y competitividad provincial (ESEADE)
* Y1 = pilar1_tamano_estado          (ICP Pilar 1, 0-10, mayor = Estado más chico)
* Y2 = pilar2_autonomia_financiera   (ICP Pilar 2, 0-10, mayor = mayor autonomía financiera)
* Y3 = pilar3_desarrollo_economico   (ICP Pilar 3, 0-10, mayor = mejor desarrollo económico)
* Y4 = pilar4_capital_humano         (ICP Pilar 4, 0-10, mayor = mejor capital humano)
* Y5 = icp_total_2024                (ICP total, 0-10, año 2024)
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   N_min, rile_prom, pct_anios_pj, pct_pj_2001_2026, pct_pj_2015_2026
* Fuente Y: ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_P_clean.dta (24 provincias)
*
* MODIFICACIÓN RESPECTO AL ORIGINAL (reg_04_tabla4_eseade.do):
*   Se excluye a Formosa de la muestra (test de robustez leave-one-out, N=23).
*   Motivo habitual para este tipo de test: verificar que los resultados no estén
*   impulsados por una observación específica con datos de cobertura "Media" o
*   con desempeño atípico en algún pilar (ver DRIL_Sources.md: Formosa tiene
*   cobertura de fuentes "Suficiente/Media", y en el Informe ESEADE 2025 muestra
*   un patrón muy disperso entre pilares: 5° en Pilar 1 pero 24° en Pilar 4).
*
*   *** IMPORTANTE: verificá el nombre exacto de la variable de provincia en
*   DRIL_P_clean.dta antes de correr esto. Abajo se asume "provincia" (string,
*   con "Formosa" como valor). Si el dataset usa otro nombre (p. ej. "Provincia",
*   "nombre_provincia", "prov") o un código numérico, ajustá la línea marcada
*   con "<<< AJUSTAR >>>" más abajo. Podés chequear con:
*       describe
*       list provincia if strpos(provincia, "orm")
*   (o el equivalente para tu variable) inmediatamente después del `use`.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Primeras tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Bases de datos/DRIL_P_clean.dta", clear

* --- Excluir Formosa (leave-one-out) --- <<< AJUSTAR >>>
drop if provincia == "Formosa"

* Chequeo rápido de N remanente (debería ser 23)
count
di "N tras excluir Formosa: " r(N)

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace
*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable N_min                        "N_min"
label variable rile_prom                    "RILE"
label variable pct_anios_pj                 "% Años PJ"
label variable pct_pj_2001_2026             "% PJ 2001-2026"
label variable pct_pj_2015_2026             "% PJ 2015-2026"
label variable ln_vab_pc_2024                  "Ln VAB per cápita 2024"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"

local outfile "Tabla4_ESEADE_robustez_sinFormosa.rtf"

*=========================================================
* BLOQUE 1: N_min
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg pilar1_tamano_estado N_min, robust
estimates store m1

reg pilar1_tamano_estado N_min ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera N_min, robust
estimates store m3

reg pilar2_autonomia_financiera N_min ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico N_min, robust
estimates store m5

reg pilar3_desarrollo_economico N_min ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano N_min, robust
estimates store m7

reg pilar4_capital_humano N_min ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 N_min, robust
estimates store m9

reg icp_total_2024 N_min ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(N_min _cons) order(N_min _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Tam. Estado" "Tam. Estado+VAB pc" "Aut. Financiera" "Aut. Financiera+VAB pc" "Des. Económico" "Des. Económico+VAB pc" "Cap. Humano" "Cap. Humano+VAB pc" "ICP Total" "ICP Total+VAB pc") ///
    title("Tabla 4 (Robustez, sin Formosa). Regulación de entrada, política y competitividad provincial (ESEADE)") ///
    nonotes label

*=========================================================
* BLOQUE 2: RILE
*=========================================================
estimates clear

reg pilar1_tamano_estado rile_prom, robust
estimates store m1

reg pilar1_tamano_estado rile_prom ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera rile_prom, robust
estimates store m3

reg pilar2_autonomia_financiera rile_prom ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico rile_prom, robust
estimates store m5

reg pilar3_desarrollo_economico rile_prom ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano rile_prom, robust
estimates store m7

reg pilar4_capital_humano rile_prom ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 rile_prom, robust
estimates store m9

reg icp_total_2024 rile_prom ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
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

reg pilar1_tamano_estado pct_anios_pj ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera pct_anios_pj, robust
estimates store m3

reg pilar2_autonomia_financiera pct_anios_pj ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico pct_anios_pj, robust
estimates store m5

reg pilar3_desarrollo_economico pct_anios_pj ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano pct_anios_pj, robust
estimates store m7

reg pilar4_capital_humano pct_anios_pj ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 pct_anios_pj, robust
estimates store m9

reg icp_total_2024 pct_anios_pj ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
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

reg pilar1_tamano_estado pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera pct_pj_2001_2026, robust
estimates store m3

reg pilar2_autonomia_financiera pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico pct_pj_2001_2026, robust
estimates store m5

reg pilar3_desarrollo_economico pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano pct_pj_2001_2026, robust
estimates store m7

reg pilar4_capital_humano pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 pct_pj_2001_2026, robust
estimates store m9

reg icp_total_2024 pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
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

reg pilar1_tamano_estado pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera pct_pj_2015_2026, robust
estimates store m3

reg pilar2_autonomia_financiera pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico pct_pj_2015_2026, robust
estimates store m5

reg pilar3_desarrollo_economico pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano pct_pj_2015_2026, robust
estimates store m7

reg pilar4_capital_humano pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 pct_pj_2015_2026, robust
estimates store m9

reg icp_total_2024 pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2015_2026 _cons) order(pct_pj_2015_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Test de robustez leave-one-out: se excluye a Formosa de la muestra (N=23 en todas las especificaciones, vs. N=24 en la Tabla 4 original)." ///
            "Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "Y: pilar1_tamano_estado, pilar2_autonomia_financiera, pilar3_desarrollo_economico y pilar4_capital_humano (ESEADE ICP, escala 0-10, año 2024); icp_total_2024 (ICP total, mismo año)." ///
            "Errores estándar robustos entre paréntesis." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 4 (robustez, sin Formosa) exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
