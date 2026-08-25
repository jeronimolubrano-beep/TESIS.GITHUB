*=========================================================
* TABLA 4 — ROBUSTEZ "LEAVE-ONE-OUT": EXCLUYENDO CÓRDOBA
* Regulación de entrada y competitividad provincial (ESEADE)
* Y1 = pilar1_tamano_estado          (ICP Pilar 1, 0-10, mayor = Estado más chico)
* Y2 = pilar2_autonomia_financiera   (ICP Pilar 2, 0-10, mayor = mayor autonomía financiera)
* Y3 = pilar3_desarrollo_economico   (ICP Pilar 3, 0-10, mayor = mejor desarrollo económico)
* Y4 = pilar4_capital_humano         (ICP Pilar 4, 0-10, mayor = mejor capital humano)
* Y5 = icp_total_2024                (ICP total, 0-10, año 2024)
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   n_min, d2, pct_digital, ipsel_100
* Fuente Y: ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_v3_merged_RILE_2.dta (24 provincias)
*
* MODIFICACIÓN RESPECTO A LA VERSIÓN ANTERIOR:
*   - Se actualizó la base de datos a DRIL_v3_merged_RILE_2.dta y se renombraron
*     las variables acorde a ese archivo (N_min->n_min, etc.).
*   - A pedido del usuario, se descartan las variables "políticas" (pct_anios_pj,
*     pct_pj_2001_2026, pct_pj_2015_2026) y rile_prom. Los regresores ahora son:
*     n_min, d2, pct_digital e ipsel_100.
*   Se excluye a Cordoba de la muestra (test de robustez leave-one-out, N=23).
*   Motivo habitual para este tipo de test: Cordoba es una de las provincias con
*   mejor digitalizacion / menor N_min del dataset, por lo que conviene chequear
*   que no este impulsando sola la relacion X->Y.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* --- Excluir Córdoba (leave-one-out) ---
drop if provincia == "Córdoba"

* Chequeo rápido de N remanente (debería ser 23)
count
di "N tras excluir Córdoba: " r(N)

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min                "N_min"
label variable d2                   "D2"
label variable pct_digital          "% Digital"
label variable ipsel_100            "IPSEL (0-100)"
label variable ln_vab_pc_2024       "Ln VAB per cápita 2024"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"

local outfile "Tabla4_ESEADE_robustez_sinCordoba.rtf"

*=========================================================
* BLOQUE 1: N_min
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
    title("Tabla 4 (Robustez, sin Córdoba). Regulación de entrada y competitividad provincial (ESEADE)") ///
    nonotes label

*=========================================================
* BLOQUE 2: D2
*=========================================================
estimates clear

reg pilar1_tamano_estado d2, robust
estimates store m1

reg pilar1_tamano_estado d2 ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera d2, robust
estimates store m3

reg pilar2_autonomia_financiera d2 ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico d2, robust
estimates store m5

reg pilar3_desarrollo_economico d2 ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano d2, robust
estimates store m7

reg pilar4_capital_humano d2 ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 d2, robust
estimates store m9

reg icp_total_2024 d2 ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(d2 _cons) order(d2 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: % Digital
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
* BLOQUE 4: IPSEL (0-100)
*=========================================================
estimates clear

reg pilar1_tamano_estado ipsel_100, robust
estimates store m1

reg pilar1_tamano_estado ipsel_100 ln_vab_pc_2024, robust
estimates store m2

reg pilar2_autonomia_financiera ipsel_100, robust
estimates store m3

reg pilar2_autonomia_financiera ipsel_100 ln_vab_pc_2024, robust
estimates store m4

reg pilar3_desarrollo_economico ipsel_100, robust
estimates store m5

reg pilar3_desarrollo_economico ipsel_100 ln_vab_pc_2024, robust
estimates store m6

reg pilar4_capital_humano ipsel_100, robust
estimates store m7

reg pilar4_capital_humano ipsel_100 ln_vab_pc_2024, robust
estimates store m8

reg icp_total_2024 ipsel_100, robust
estimates store m9

reg icp_total_2024 ipsel_100 ln_vab_pc_2024, robust
estimates store m10

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(ipsel_100 _cons) order(ipsel_100 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Test de robustez leave-one-out: se excluye a Córdoba de la muestra (N=23 en todas las especificaciones, vs. N=24 en la Tabla 4 original)." ///
            "Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "X: n_min, d2, pct_digital, ipsel_100 (se excluyen del análisis las variables político-partidarias por pedido del autor)." ///
            "Y: pilar1_tamano_estado, pilar2_autonomia_financiera, pilar3_desarrollo_economico y pilar4_capital_humano (ESEADE ICP, escala 0-10, año 2024); icp_total_2024 (ICP total, mismo año)." ///
            "Errores estándar robustos entre paréntesis." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 4 (robustez, sin Córdoba) exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
