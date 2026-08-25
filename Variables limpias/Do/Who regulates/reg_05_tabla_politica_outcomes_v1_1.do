*=========================================================
* TABLA 4 (v4) — Variables políticas y resultados provinciales
*              (ESEADE, informalidad, ITPP)
* Y (una por columna, 7 en total, cada una con y sin control VAB
*    per cápita = 14 columnas). Orden de columnas (cuestión estética,
*    a pedido del usuario): primero informalidad e ITPP, después ICP:
*   tasa_informal_independientes  (EPH 3T2025)
*   itpp_2023  (ITPP, CIPPEC DT245)
*   pilar1_tamano_estado, pilar2_autonomia_financiera,
*   pilar3_desarrollo_economico, pilar4_capital_humano,
*   icp_total_2024  (ESEADE, Informe Provincial 2025, Cachanosky)
* X (una regresión bivariada separada por bloque de filas):
*   rile_final ("RILE"), pct_anios_pj_total ("%PJ 1983-2026"),
*   pct_pj_2001_2026 ("%PJ 2001-2026"), pct_pj_2015_2026 ("%PJ 2015-2026")
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias, merge
*       actualizado 25/08/2026 con pct_pj_2001_2026 y pct_pj_2015_2026)
*
* NOTA: esta tabla corresponde al paso siguiente descripto en la
*       memoria del proyecto (sección 4, "lógica secuencial"): correr
*       las variables políticas DIRECTAMENTE contra los outcomes
*       sociales/institucionales (ESEADE, informalidad, ITPP), en vez
*       de contra las variables de regulación/digitalización (N_min,
*       D2, % Digital, IPSEL). Por eso NO se incluye N_min como fila:
*       acá N_min no es una X política, es la variable mediadora que
*       se testea en otra tabla (Politica.vs.nmin_v3.do / reg_04_tabla
*       _politica_RILE_PJ.do). Si se corrió antes una versión de esta
*       tabla que incluía N_min como fila, fue un error de copiado de
*       la tabla anterior (reg_04_tabla4_v3.do, donde N_min sí es X
*       pero como variable de regulación, no política) — se saca acá.
*
* NOTA: dummy_pj_actual (PJ actual 2026) tampoco se incluye en esta
*       tabla porque no apareció en la versión previa que el usuario
*       pidió corregir. Si se quiere agregar como quinto bloque de
*       filas, replicar el bloque de rile_final reemplazando la X.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear
* IMPORTANTE: requiere la versión del merge actualizada el 25/08/2026,
* que incluye pct_pj_2001_2026 y pct_pj_2015_2026.

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable rile_final                   "RILE"
label variable pct_anios_pj_total           "% Años PJ (1983-2026)"
label variable pct_pj_2001_2026             "% Años PJ (2001-2026)"
label variable pct_pj_2015_2026             "% Años PJ (2015-2026)"
label variable ln_vab_pc_2024               "Ln VAB per cápita 2024"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable itpp_2023                    "ITPP 2023"

local outfile "Tabla4_v4_Politica_ESEADE_Informalidad_ITPP.rtf"

*=========================================================
* BLOQUE 1: X = RILE
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg tasa_informal_independientes rile_final, robust
estimates store m1

reg tasa_informal_independientes rile_final ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 rile_final, robust
estimates store m3

reg itpp_2023 rile_final ln_vab_pc_2024, robust
estimates store m4

reg pilar1_tamano_estado rile_final, robust
estimates store m5

reg pilar1_tamano_estado rile_final ln_vab_pc_2024, robust
estimates store m6

reg pilar2_autonomia_financiera rile_final, robust
estimates store m7

reg pilar2_autonomia_financiera rile_final ln_vab_pc_2024, robust
estimates store m8

reg pilar3_desarrollo_economico rile_final, robust
estimates store m9

reg pilar3_desarrollo_economico rile_final ln_vab_pc_2024, robust
estimates store m10

reg pilar4_capital_humano rile_final, robust
estimates store m11

reg pilar4_capital_humano rile_final ln_vab_pc_2024, robust
estimates store m12

reg icp_total_2024 rile_final, robust
estimates store m13

reg icp_total_2024 rile_final ln_vab_pc_2024, robust
estimates store m14

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 m13 m14 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(rile_final _cons) order(rile_final _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Informalidad Indep." "Informalidad Indep.+VAB pc" "ITPP" "ITPP+VAB pc" "Tam. Estado" "Tam. Estado+VAB pc" "Aut. Financiera" "Aut. Financiera+VAB pc" "Des. Económico" "Des. Económico+VAB pc" "Cap. Humano" "Cap. Humano+VAB pc" "ICP Total" "ICP Total+VAB pc") ///
    title("Tabla 4. Variables políticas y resultados provinciales: competitividad (ESEADE), informalidad e ITPP") ///
    nonotes label

*=========================================================
* BLOQUE 2: X = % Años PJ (1983-2026)
*=========================================================
estimates clear

reg tasa_informal_independientes pct_anios_pj_total, robust
estimates store m1

reg tasa_informal_independientes pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_anios_pj_total, robust
estimates store m3

reg itpp_2023 pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m4

reg pilar1_tamano_estado pct_anios_pj_total, robust
estimates store m5

reg pilar1_tamano_estado pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m6

reg pilar2_autonomia_financiera pct_anios_pj_total, robust
estimates store m7

reg pilar2_autonomia_financiera pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m8

reg pilar3_desarrollo_economico pct_anios_pj_total, robust
estimates store m9

reg pilar3_desarrollo_economico pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m10

reg pilar4_capital_humano pct_anios_pj_total, robust
estimates store m11

reg pilar4_capital_humano pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m12

reg icp_total_2024 pct_anios_pj_total, robust
estimates store m13

reg icp_total_2024 pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m14

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 m13 m14 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_anios_pj_total _cons) order(pct_anios_pj_total _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: X = % Años PJ (2001-2026)
*=========================================================
estimates clear

reg tasa_informal_independientes pct_pj_2001_2026, robust
estimates store m1

reg tasa_informal_independientes pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_pj_2001_2026, robust
estimates store m3

reg itpp_2023 pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m4

reg pilar1_tamano_estado pct_pj_2001_2026, robust
estimates store m5

reg pilar1_tamano_estado pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m6

reg pilar2_autonomia_financiera pct_pj_2001_2026, robust
estimates store m7

reg pilar2_autonomia_financiera pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m8

reg pilar3_desarrollo_economico pct_pj_2001_2026, robust
estimates store m9

reg pilar3_desarrollo_economico pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m10

reg pilar4_capital_humano pct_pj_2001_2026, robust
estimates store m11

reg pilar4_capital_humano pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m12

reg icp_total_2024 pct_pj_2001_2026, robust
estimates store m13

reg icp_total_2024 pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m14

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 m13 m14 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2001_2026 _cons) order(pct_pj_2001_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 4: X = % Años PJ (2015-2026)
* (último bloque: se agrega la nota final)
*=========================================================
estimates clear

reg tasa_informal_independientes pct_pj_2015_2026, robust
estimates store m1

reg tasa_informal_independientes pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_pj_2015_2026, robust
estimates store m3

reg itpp_2023 pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m4

reg pilar1_tamano_estado pct_pj_2015_2026, robust
estimates store m5

reg pilar1_tamano_estado pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m6

reg pilar2_autonomia_financiera pct_pj_2015_2026, robust
estimates store m7

reg pilar2_autonomia_financiera pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m8

reg pilar3_desarrollo_economico pct_pj_2015_2026, robust
estimates store m9

reg pilar3_desarrollo_economico pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m10

reg pilar4_capital_humano pct_pj_2015_2026, robust
estimates store m11

reg pilar4_capital_humano pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m12

reg icp_total_2024 pct_pj_2015_2026, robust
estimates store m13

reg icp_total_2024 pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m14

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 m13 m14 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2015_2026 _cons) order(pct_pj_2015_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X política sola). Las columnas ""+VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "RILE = rile_final, índice de orientación económica del partido gobernante (ver RILE_reconstruccion_metodologia.md). %PJ 1983-2026 = pct_anios_pj_total; %PJ 2001-2026 y %PJ 2015-2026 son el mismo cálculo acotado a esos subperíodos." ///
            "Y: pilares ICP (ESEADE, Informe Provincial 2025, Cachanosky) e icp_total_2024, escala 0-10; Informalidad Indep. = tasa_informal_independientes (EPH 3T2025); ITPP = itpp_2023 (CIPPEC DT245)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 4 v4 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
