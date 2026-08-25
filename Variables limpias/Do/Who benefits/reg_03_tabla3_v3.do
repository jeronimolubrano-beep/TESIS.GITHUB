*=========================================================
* TABLA 3 v3 — Regulación de entrada, digitalización e informalidad/ITPP
* Y1 = tasa_informal_independientes (informalidad independientes, EPH 3T2025)
* Y2 = itpp_2023 (ITPP, calidad institucional, CIPPEC DT245)
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   n_min, d2, pct_digital, ipsel_74
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
* Nota: d2 invertido (gen d2_inv = 3 - d2) antes de correr para que
*       mayor valor = mayor digitalización (consistente con pct_digital)
* NOTA: se agregó el bloque de ipsel_74 (IPSEL 2023, escala 0-74) como
* cuarta X a pedido del usuario. Cambia también la fuente de datos: el
* .do original usaba DRIL_v3_merged.dta, que no tiene ipsel_74; se pasó
* a DRIL_v3_merged_RILE_2.dta, que sí lo trae (además de n_min, d2 y
* pct_digital ya nativos, sin cambios de valores respecto al original).
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear
* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* PREPARACION DE VARIABLES
*---------------------------------------------------------
* Invertir D2: 0 = 100% presencial, 3 = 100% digital
gen d2_inv = 3 - d2
label variable d2_inv "D2 (invertido: 0=presencial, 3=digital)"

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min                        "N_min"
label variable d2_inv                       "D2 (digitalización)"
label variable pct_digital                  "% Trámites digitales"
label variable ipsel_74                     "IPSEL 2023 (0-74)"
label variable ln_vab_pc_2024              "Ln VAB per cápita 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable itpp_2023                    "ITPP 2023"
label variable rile_final                   "RILE"
label variable pct_anios_pj_total           "% Años PJ"

local outfile "Tabla3_v3_Informalidad_ITPP.rtf"

*=========================================================
* BLOQUE 1: n_min
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg tasa_informal_independientes n_min, robust
estimates store m1

reg tasa_informal_independientes n_min ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 n_min, robust
estimates store m3

reg itpp_2023 n_min ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min _cons) order(n_min _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Informalidad independientes" "Informalidad + VAB pc" "ITPP" "ITPP + VAB pc") ///
    title("Tabla 3 v3. Regulación de entrada, digitalización e informalidad / ITPP") ///
    nonotes label

*=========================================================
* BLOQUE 2: D2 (invertido)
*=========================================================
estimates clear

reg tasa_informal_independientes d2_inv, robust
estimates store m1

reg tasa_informal_independientes d2_inv ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 d2_inv, robust
estimates store m3

reg itpp_2023 d2_inv ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(d2_inv _cons) order(d2_inv _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: % Trámites digitales
*=========================================================
estimates clear

reg tasa_informal_independientes pct_digital, robust
estimates store m1

reg tasa_informal_independientes pct_digital ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_digital, robust
estimates store m3

reg itpp_2023 pct_digital ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_digital _cons) order(pct_digital _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 4: IPSEL 2023 (0-74)
* (último bloque: se agrega la nota final)
*=========================================================
estimates clear

reg tasa_informal_independientes ipsel_74, robust
estimates store m1

reg tasa_informal_independientes ipsel_74 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 ipsel_74, robust
estimates store m3

reg itpp_2023 ipsel_74 ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(ipsel_74 _cons) order(ipsel_74 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "D2 invertido: 0 = 100% presencial, 3 = 100% digital (gen d2_inv = 3 - d2). % Trámites digitales: pasos ejecutables online / N_min × 100. IPSEL 2023: Índice Provincial de Servicios en Línea, escala 0-74 (IDDP 2023, Fundación País Abierto y Digital)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 3 v3 exportada a: `outfile'"

*=========================================================
* ESTADISTICA DESCRIPTIVA n_min, d2_inv, pct_digital, ipsel_74, rile_final,
* pct_anios_pj_total
*=========================================================
eststo clear
estpost summarize n_min d2_inv pct_digital ipsel_74 rile_final pct_anios_pj_total
esttab using "Tabla_Descriptiva_v3.rtf", replace ///
    cells("count(fmt(%9.0f) label(N)) mean(fmt(%9.2f) label(Media)) sd(fmt(%9.2f) label(Desvío Est.)) min(fmt(%9.2f) label(Mín)) max(fmt(%9.2f) label(Máx))") ///
    nomtitle nonumber noobs label ///
    title("Estadísticas descriptivas: N\_min, D2, \% Digital, IPSEL, RILE y \% Años PJ")
*=========================================================
* FIN
*=========================================================
