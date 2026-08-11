*=========================================================
* TABLA 8 — Calidad institucional, regulación de entrada, informalidad y
*           competitividad provincial (ESEADE)
*
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   itpp_2023        (ITPP 2023, calidad institucional, escala 0-10)
*   N_min            (procedimientos mínimos para constituir una SRL)
*   ipsel_74         (IPSEL 2023, escala 0-74 — IDDP, Fund. País Abierto y Digital)
*   idx_itpp_ipsel   (índice compuesto 50/50 ITPP-IPSEL, escala 0-100; ver construcción abajo)
*
* Y (6 variables dependientes):
*   Y1 = tasa_informal_independientes (informalidad de independientes/cuentapropistas, EPH 3T2025)
*   Y2 = pilar1_tamano_estado          (ICP Pilar 1, 0-10, mayor = Estado más chico)
*   Y3 = pilar2_autonomia_financiera   (ICP Pilar 2, 0-10, mayor = mayor autonomía financiera)
*   Y4 = pilar3_desarrollo_economico   (ICP Pilar 3, 0-10, mayor = mejor desarrollo económico)
*   Y5 = pilar4_capital_humano         (ICP Pilar 4, 0-10, mayor = mejor capital humano)
*   Y6 = icp_total_2024                (ICP total, 0-10, año 2024)
*
* Control: ln_vab_pc_2024 = ln(vab_2024_mp2004 / poblacion_censo2022), con
* poblacion_censo2022 del Censo Nacional 2022 (INDEC, resultados definitivos).
*
* Fuente Y (pilares e ICP): ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_P_clean.dta (24 provincias)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Primeras tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Bases de datos/DRIL_P_clean.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* CONSTRUCCIÓN DEL ÍNDICE COMPUESTO 50/50 ITPP-IPSEL
*
* ITPP e IPSEL vienen en escalas distintas (0-10 y 0-74). Un promedio simple
* sobre los valores crudos le daría a IPSEL un peso ~7,4 veces mayor. Por eso
* cada componente se reescala primero a 0-100 dividiendo por su MÁXIMO TEÓRICO
* (no por el máximo observado), de modo que el índice no dependa de los valores
* extremos de esta muestra de 24 provincias y sea replicable con otros datos.
*---------------------------------------------------------
gen double itpp_100  = (itpp_2023 / 10) * 100
gen double ipsel_100 = (ipsel_74  / 74) * 100

gen double idx_itpp_ipsel = 0.5 * itpp_100 + 0.5 * ipsel_100

* --- Chequeo de la construcción del índice ---
summarize itpp_100 ipsel_100 idx_itpp_ipsel
correlate itpp_100 ipsel_100 idx_itpp_ipsel

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable itpp_2023                    "ITPP 2023"
label variable N_min                        "N_min"
label variable ipsel_74                     "IPSEL 2023 (0-74)"
label variable itpp_100                     "ITPP reescalado 0-100"
label variable ipsel_100                    "IPSEL reescalado 0-100"
label variable idx_itpp_ipsel               "Índice 50/50 ITPP-IPSEL (0-100)"
label variable ln_vab_pc_2024               "Ln VAB per cápita 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"

local outfile "Tabla8_ITPP_IPSEL.rtf"

*=========================================================
* BLOQUE 1: ITPP 2023
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg tasa_informal_independientes itpp_2023, robust
estimates store m1

reg tasa_informal_independientes itpp_2023 ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado itpp_2023, robust
estimates store m3

reg pilar1_tamano_estado itpp_2023 ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera itpp_2023, robust
estimates store m5

reg pilar2_autonomia_financiera itpp_2023 ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico itpp_2023, robust
estimates store m7

reg pilar3_desarrollo_economico itpp_2023 ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano itpp_2023, robust
estimates store m9

reg pilar4_capital_humano itpp_2023 ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 itpp_2023, robust
estimates store m11

reg icp_total_2024 itpp_2023 ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(itpp_2023 _cons) order(itpp_2023 _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Informalidad" "Informalidad+VAB pc" ///
            "Tam. Estado" "Tam. Estado+VAB pc" ///
            "Aut. Financiera" "Aut. Financiera+VAB pc" ///
            "Des. Económico" "Des. Económico+VAB pc" ///
            "Cap. Humano" "Cap. Humano+VAB pc" ///
            "ICP Total" "ICP Total+VAB pc") ///
    title("Tabla 8. Calidad institucional, regulación de entrada, informalidad y competitividad provincial") ///
    nonotes label

*=========================================================
* BLOQUE 2: N_min
*=========================================================
estimates clear

reg tasa_informal_independientes N_min, robust
estimates store m1

reg tasa_informal_independientes N_min ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado N_min, robust
estimates store m3

reg pilar1_tamano_estado N_min ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera N_min, robust
estimates store m5

reg pilar2_autonomia_financiera N_min ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico N_min, robust
estimates store m7

reg pilar3_desarrollo_economico N_min ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano N_min, robust
estimates store m9

reg pilar4_capital_humano N_min ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 N_min, robust
estimates store m11

reg icp_total_2024 N_min ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(N_min _cons) order(N_min _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 3: IPSEL 2023 (0-74)
*=========================================================
estimates clear

reg tasa_informal_independientes ipsel_74, robust
estimates store m1

reg tasa_informal_independientes ipsel_74 ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado ipsel_74, robust
estimates store m3

reg pilar1_tamano_estado ipsel_74 ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera ipsel_74, robust
estimates store m5

reg pilar2_autonomia_financiera ipsel_74 ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico ipsel_74, robust
estimates store m7

reg pilar3_desarrollo_economico ipsel_74 ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano ipsel_74, robust
estimates store m9

reg pilar4_capital_humano ipsel_74 ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 ipsel_74, robust
estimates store m11

reg icp_total_2024 ipsel_74 ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(ipsel_74 _cons) order(ipsel_74 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 4: Índice 50/50 ITPP-IPSEL
* (último bloque: se agrega la nota final con leyenda de significancia)
*=========================================================
estimates clear

reg tasa_informal_independientes idx_itpp_ipsel, robust
estimates store m1

reg tasa_informal_independientes idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado idx_itpp_ipsel, robust
estimates store m3

reg pilar1_tamano_estado idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera idx_itpp_ipsel, robust
estimates store m5

reg pilar2_autonomia_financiera idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico idx_itpp_ipsel, robust
estimates store m7

reg pilar3_desarrollo_economico idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano idx_itpp_ipsel, robust
estimates store m9

reg pilar4_capital_humano idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 idx_itpp_ipsel, robust
estimates store m11

reg icp_total_2024 idx_itpp_ipsel ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(idx_itpp_ipsel _cons) order(idx_itpp_ipsel _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "Índice 50/50 ITPP-IPSEL = 0,5*(ITPP/10*100) + 0,5*(IPSEL/74*100). Cada componente se reescala a 0-100 por su máximo teórico antes de promediar, para que ambos pesen igual." ///
            "VAB per cápita = vab_2024_mp2004 / poblacion_censo2022 (INDEC, Censo Nacional 2022, resultados definitivos)." ///
            "Y: informalidad de independientes (EPH 3T2025); pilares 1-4 e ICP total (ESEADE ICP 2024, escala 0-10)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 8 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
