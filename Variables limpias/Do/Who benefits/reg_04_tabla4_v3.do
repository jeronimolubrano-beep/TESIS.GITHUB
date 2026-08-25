*=========================================================
* TABLA 4 v3 — Regulación de entrada, digitalización y competitividad provincial (ESEADE)
* Y1 = pilar1_tamano_estado          (ICP Pilar 1, 0-10, mayor = Estado más chico)
* Y2 = pilar2_autonomia_financiera   (ICP Pilar 2, 0-10, mayor = mayor autonomía financiera)
* Y3 = pilar3_desarrollo_economico   (ICP Pilar 3, 0-10, mayor = mejor desarrollo económico)
* Y4 = pilar4_capital_humano         (ICP Pilar 4, 0-10, mayor = mejor capital humano)
* Y5 = icp_total_2024                (ICP total, 0-10, año 2024)
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   n_min, digital_proc, pct_digital, ipsel_74
* Fuente Y: ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_v3_merged_RILE_2.dta (24 provincias)
* Nota: digital_proc (D2) ya viene nativa en el dataset, escala 0-1,
*       0=100% presencial, 1=100% digital. Se usa esta en vez de generar
*       d2_inv (0-3, sin normalizar) para mantener consistencia con
*       Tabla 8, que usa digital_proc como D2.
* NOTA: se agregó el bloque de ipsel_74 (IPSEL 2023, escala 0-74) como
* cuarta X a pedido del usuario. Cambia también la fuente de datos: el
* .do original usaba DRIL_v3_merged.dta, que no tiene ipsel_74; se pasó
* a DRIL_v3_merged_RILE_2.dta, que sí lo trae (además de n_min, digital_proc
* y pct_digital ya nativos, sin cambios de valores respecto al original).
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear
* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min                        "N_min"
label variable digital_proc                 "D2 (digitalización)"
label variable pct_digital                  "% Trámites digitales"
label variable ipsel_74                     "IPSEL 2023 (0-74)"
label variable ln_vab_pc_2024              "Ln VAB per cápita 2024"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"

local outfile "Tabla4_v3_ESEADE.rtf"

*=========================================================
* BLOQUE 1: n_min
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg pilar1_tamano_estado n_min, robust
estimates store m1

reg pilar1_tamano_estado n_min ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera n_min, robust
estimates store m3

reg pilar2_autonomia_financiera n_min ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico n_min, robust
estimates store m5

reg pilar3_desarrollo_economico n_min ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano n_min, robust
estimates store m7

reg pilar4_capital_humano n_min ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 n_min, robust
estimates store m9

reg icp_total_2024 n_min ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min _cons) order(n_min _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Tam. Estado" "Tam. Estado+VAB pc" "Aut. Financiera" "Aut. Financiera+VAB pc" "Des. Económico" "Des. Económico+VAB pc" "Cap. Humano" "Cap. Humano+VAB pc" "ICP Total" "ICP Total+VAB pc") ///
    title("Tabla 4 v3. Regulación de entrada, digitalización y competitividad provincial (ESEADE)") ///
    nonotes label

*=========================================================
* BLOQUE 2: D2 (digital_proc)
*=========================================================
estimates clear

reg pilar1_tamano_estado digital_proc, robust
estimates store m1

reg pilar1_tamano_estado digital_proc ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera digital_proc, robust
estimates store m3

reg pilar2_autonomia_financiera digital_proc ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico digital_proc, robust
estimates store m5

reg pilar3_desarrollo_economico digital_proc ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano digital_proc, robust
estimates store m7

reg pilar4_capital_humano digital_proc ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 digital_proc, robust
estimates store m9

reg icp_total_2024 digital_proc ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(digital_proc _cons) order(digital_proc _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: % Trámites digitales
*=========================================================
estimates clear

reg pilar1_tamano_estado pct_digital, robust
estimates store m1

reg pilar1_tamano_estado pct_digital ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera pct_digital, robust
estimates store m3

reg pilar2_autonomia_financiera pct_digital ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico pct_digital, robust
estimates store m5

reg pilar3_desarrollo_economico pct_digital ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano pct_digital, robust
estimates store m7

reg pilar4_capital_humano pct_digital ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 pct_digital, robust
estimates store m9

reg icp_total_2024 pct_digital ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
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

reg pilar1_tamano_estado ipsel_74, robust
estimates store m1

reg pilar1_tamano_estado ipsel_74 ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera ipsel_74, robust
estimates store m3

reg pilar2_autonomia_financiera ipsel_74 ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico ipsel_74, robust
estimates store m5

reg pilar3_desarrollo_economico ipsel_74 ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano ipsel_74, robust
estimates store m7

reg pilar4_capital_humano ipsel_74 ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 ipsel_74, robust
estimates store m9

reg icp_total_2024 ipsel_74 ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(ipsel_74 _cons) order(ipsel_74 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "D2 (digital_proc): escala 0-1, 0 = 100% presencial, 1 = 100% digital (variable nativa del dataset). % Trámites digitales: pasos ejecutables online / N_min × 100. IPSEL 2023: Índice Provincial de Servicios en Línea, escala 0-74 (IDDP 2023, Fundación País Abierto y Digital)." ///
            "Y: pilares ICP (ESEADE, Informe Provincial 2025, Cachanosky); icp_total_2024. Escala 0-10." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 4 v3 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
