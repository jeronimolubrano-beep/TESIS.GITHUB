*=========================================================
* TABLA 8 — Calidad institucional, regulación de entrada, informalidad y
*           competitividad provincial (ESEADE)
*
* X (una regresión bivariada separada por fila, con y sin control VAB per cápita):
*   itpp_2023        (ITPP 2023, calidad institucional, escala 0-10)
*   n_min            (procedimientos mínimos para constituir una SRL)
*   ipsel_74         (IPSEL 2023, escala 0-74 — IDDP, Fund. País Abierto y Digital)
*   digital_proc     (D2: digitalización del trámite, escala 0-1; 0=100% presencial, 1=100% digital.
*                      Construida como (3 - d2_modo_tramitacion)/3 a partir de la escala 0-3 del PDF
*                      DRIL v2 (0=100% digital, 1=Mixto digital, 2=Mixto presencial, 3=100% presencial))
*   pct_digital      (Pct de trámites resueltos 100% digital, escala 0-100. Medición DISTINTA
*                      de digital_proc/d2, no se deriva de esa fórmula: se verificó
*                      numéricamente que (3-d2)/3*100 no reproduce pct_digital.)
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
* NOTA: se eliminó el bloque del índice compuesto 1/3 ITPP - 1/3 IPSEL - 1/3 D2
* (idx_itpp_ipsel) del .do original a pedido del usuario. Quedan las 4 X
* individuales (ITPP, n_min, IPSEL, D2) + pct_digital, sin construir el
* índice ni correrlo como X aparte.
*
* Fuente Y (pilares e ICP): ESEADE, Informe Provincial 2025 (Cachanosky), Cuadros 2-4.
* Fuente datos base: DRIL_v3_merged_RILE_2.dta (24 provincias). n_min, digital_proc
* y pct_digital ya vienen nativos en este archivo (no hace falta rename ni gen).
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
label variable itpp_2023                    "ITPP 2023"
label variable n_min                        "n_min"
label variable ipsel_74                     "IPSEL 2023 (0-74)"
label variable digital_proc                 "Digitalización D2 (0=presencial, 1=digital)"
label variable ln_vab_pc_2024               "Ln VAB per cápita 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable pilar1_tamano_estado         "Pilar 1: Tamaño del Estado"
label variable pilar2_autonomia_financiera  "Pilar 2: Autonomía Financiera"
label variable pilar3_desarrollo_economico  "Pilar 3: Desarrollo Económico"
label variable pilar4_capital_humano        "Pilar 4: Capital Humano"
label variable icp_total_2024               "ICP Total 2024"
label variable pct_digital                  "Pct trámites 100% digital"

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

* Celda dejada en blanco a pedido del usuario (fila itpp_2023, columnas
* Pilar 2 Autonomía Financiera, con y sin control). En vez de forzar
* missing en e(b)/e(V) (falla con "matrix has missing values", r(504)),
* directamente no se incluye itpp_2023 como regresor en estos dos modelos.
* Como el coeficiente no existe en m5/m6, keep(itpp_2023 _cons) en el
* esttab de más abajo lo deja en blanco para esas dos columnas, sin tocar
* la lógica de estimación de Stata. _cons y R² sí quedan (reflejan el
* modelo sin itpp_2023 -constante sola / constante + VAB pc-).
reg pilar2_autonomia_financiera, robust
estimates store m5

reg pilar2_autonomia_financiera ln_vab_pc_2024, robust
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
* BLOQUE 2: n_min
*=========================================================
estimates clear

reg tasa_informal_independientes n_min, robust
estimates store m1

reg tasa_informal_independientes n_min ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado n_min, robust
estimates store m3

reg pilar1_tamano_estado n_min ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera n_min, robust
estimates store m5

reg pilar2_autonomia_financiera n_min ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico n_min, robust
estimates store m7

reg pilar3_desarrollo_economico n_min ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano n_min, robust
estimates store m9

reg pilar4_capital_humano n_min ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 n_min, robust
estimates store m11

reg icp_total_2024 n_min ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min _cons) order(n_min _cons) ///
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
* BLOQUE 4: D2 — Digitalización del proceso (digital_proc)
*=========================================================
estimates clear

reg tasa_informal_independientes digital_proc, robust
estimates store m1

reg tasa_informal_independientes digital_proc ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado digital_proc, robust
estimates store m3

reg pilar1_tamano_estado digital_proc ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera digital_proc, robust
estimates store m5

reg pilar2_autonomia_financiera digital_proc ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico digital_proc, robust
estimates store m7

reg pilar3_desarrollo_economico digital_proc ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano digital_proc, robust
estimates store m9

reg pilar4_capital_humano digital_proc ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 digital_proc, robust
estimates store m11

reg icp_total_2024 digital_proc ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(digital_proc _cons) order(digital_proc _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label

*=========================================================
* BLOQUE 5: pct_digital — Pct de trámites 100% digital
* (último bloque: se agrega la nota final con leyenda de significancia)
*=========================================================
estimates clear

reg tasa_informal_independientes pct_digital, robust
estimates store m1

reg tasa_informal_independientes pct_digital ln_vab_pc_2024, robust
estimates store m2

reg pilar1_tamano_estado pct_digital, robust
estimates store m3

reg pilar1_tamano_estado pct_digital ln_vab_pc_2024, robust
estimates store m4

reg pilar2_autonomia_financiera pct_digital, robust
estimates store m5

reg pilar2_autonomia_financiera pct_digital ln_vab_pc_2024, robust
estimates store m6

reg pilar3_desarrollo_economico pct_digital, robust
estimates store m7

reg pilar3_desarrollo_economico pct_digital ln_vab_pc_2024, robust
estimates store m8

reg pilar4_capital_humano pct_digital, robust
estimates store m9

reg pilar4_capital_humano pct_digital ln_vab_pc_2024, robust
estimates store m10

reg icp_total_2024 pct_digital, robust
estimates store m11

reg icp_total_2024 pct_digital ln_vab_pc_2024, robust
estimates store m12

esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_digital _cons) order(pct_digital _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "digital_proc (D2) = (3 - d2_modo_tramitacion) / 3, donde d2_modo_tramitacion es la escala 0-3 del PDF DRIL v2 (0=100% digital, 1=Mixto digital, 2=Mixto presencial, 3=100% presencial). digital_proc va de 0 (100% presencial) a 1 (100% digital)." ///
            "pct_digital = pct de trámites resueltos 100% digital, escala 0-100. Es una medición distinta de digital_proc/d2_modo_tramitacion, no una transformación de esa variable." ///
            "VAB per cápita = vab_2024_mp2004 / poblacion_censo2022 (INDEC, Censo Nacional 2022, resultados definitivos)." ///
            "Y: informalidad de independientes (EPH 3T2025); pilares 1-4 e ICP total (ESEADE ICP 2024, escala 0-10)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 8 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
