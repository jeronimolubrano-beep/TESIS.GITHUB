*=========================================================
* TABLA 3 — ROBUSTEZ "LEAVE-ONE-OUT": EXCLUYENDO CABA
* Regulación de entrada e informalidad/ITPP
* Y1 = tasa_informal_independientes (informalidad de independientes/cuentapropistas, EPH 3T2025)
* Y2 = itpp_2023 (ITPP, calidad institucional)
* X (una regresión bivariada separada por fila, con y sin control VAB):
*   n_min, d2, pct_digital, ipsel_100
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
*
* MODIFICACIÓN RESPECTO A LA VERSIÓN ANTERIOR:
*   - Se actualizó la base de datos a DRIL_v3_merged_RILE_2.dta y se renombraron
*     las variables acorde a ese archivo (N_min->n_min, etc.).
*   - A pedido del usuario, se descartan las variables "políticas" (pct_anios_pj,
*     pct_pj_2001_2026, pct_pj_2015_2026) y rile_prom. Los regresores ahora son:
*     n_min, d2, pct_digital e ipsel_100.
*   Se excluye a CABA de la muestra (test de robustez leave-one-out, N=23).
*   Motivo habitual para este tipo de test: CABA no es una provincia en sentido
*   estricto (es un distrito autonomo con perfil socioeconomico atipico -mayor
*   VAB per capita, mercado laboral distinto al del resto de las jurisdicciones-),
*   por lo que conviene chequear que no este impulsando sola la relacion X->Y.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* --- Excluir CABA (leave-one-out) ---
drop if provincia == "CABA"

* Chequeo rápido de N remanente (debería ser 23)
count
di "N tras excluir CABA: " r(N)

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
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable itpp_2023            "ITPP 2023"

local outfile "Tabla3_Informalidad_ITPP_robustez_sinCABA.rtf"

*=========================================================
* BLOQUE 1: N_min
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
    mtitles("Informalidad" "Informalidad + VAB pc" "ITPP" "ITPP + VAB pc") ///
    title("Tabla 3 (Robustez, sin CABA). Regulación de entrada e informalidad / ITPP") ///
    nonotes label

*=========================================================
* BLOQUE 2: D2
*=========================================================
estimates clear

reg tasa_informal_independientes d2, robust
estimates store m1

reg tasa_informal_independientes d2 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 d2, robust
estimates store m3

reg itpp_2023 d2 ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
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
* BLOQUE 4: IPSEL (0-100)
*=========================================================
estimates clear

reg tasa_informal_independientes ipsel_100, robust
estimates store m1

reg tasa_informal_independientes ipsel_100 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 ipsel_100, robust
estimates store m3

reg itpp_2023 ipsel_100 ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(ipsel_100 _cons) order(ipsel_100 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Test de robustez leave-one-out: se excluye a CABA de la muestra (N=23 en todas las especificaciones, vs. N=24 en la Tabla 3 original)." ///
            "Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "X: n_min, d2, pct_digital, ipsel_100 (se excluyen del análisis las variables político-partidarias por pedido del autor)." ///
            "Errores estándar robustos entre paréntesis." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 3 (robustez, sin CABA) exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
