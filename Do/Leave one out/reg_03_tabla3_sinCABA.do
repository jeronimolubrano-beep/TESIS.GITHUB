*=========================================================
* TABLA 3 — ROBUSTEZ "LEAVE-ONE-OUT": EXCLUYENDO CABA
* Regulación de entrada, política e informalidad/ITPP
* Y1 = tasa_informal_independientes (informalidad de independientes/cuentapropistas, EPH 3T2025)
* Y2 = itpp_2023 (ITPP, calidad institucional)
* X (una regresión bivariada separada por fila, con y sin control VAB):
*   N_min, rile_prom, pct_anios_pj, pct_pj_2001_2026, pct_pj_2015_2026
* Fuente datos: DRIL_P_clean.dta (24 provincias)
*
* MODIFICACIÓN RESPECTO AL ORIGINAL (reg_03_tabla3.do):
*   Se excluye a CABA de la muestra (test de robustez leave-one-out, N=23).
*   Motivo habitual para este tipo de test: CABA no es una provincia en sentido
*   estricto (es un distrito autónomo con perfil socioeconómico atípico —mayor
*   VAB per cápita, mercado laboral distinto al del resto de las jurisdicciones—
*   y en DRIL_P_dataset.xlsx aparece con N_min=10, entre los valores más bajos),
*   por lo que conviene chequear que no esté impulsando sola la relación X→Y.
*
*   *** IMPORTANTE: verificá el nombre exacto de la variable de provincia en
*   DRIL_P_clean.dta antes de correr esto. Abajo se asume "provincia" (string,
*   con "CABA" como valor). Si el dataset usa otro nombre (p. ej. "Provincia",
*   "nombre_provincia", "prov") o el valor está escrito distinto (p. ej. "Ciudad
*   Autónoma de Buenos Aires", "Ciudad de Buenos Aires"), ajustá la línea
*   marcada con "<<< AJUSTAR >>>" más abajo. Podés chequear con:
*       describe
*       list provincia if strpos(provincia, "Bueno") | strpos(provincia, "CABA")
*   (o el equivalente para tu variable) inmediatamente después del `use`.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Primeras tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Bases de datos/DRIL_P_clean.dta", clear

* --- Excluir CABA (leave-one-out) --- <<< AJUSTAR >>>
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
label variable N_min                "N_min"
label variable rile_prom            "RILE"
label variable pct_anios_pj         "% Años PJ"
label variable pct_pj_2001_2026     "% PJ 2001-2026"
label variable pct_pj_2015_2026     "% PJ 2015-2026"
label variable ln_vab_pc_2024       "Ln VAB per cápita 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"
label variable itpp_2023            "ITPP 2023"

local outfile "Tabla3_Informalidad_ITPP_robustez_sinCABA.rtf"

*=========================================================
* BLOQUE 1: N_min
* (primer bloque: incluye título, encabezados de columna y numeración)
*=========================================================
estimates clear

reg tasa_informal_independientes N_min, robust
estimates store m1

reg tasa_informal_independientes N_min ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 N_min, robust
estimates store m3

reg itpp_2023 N_min ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(N_min _cons) order(N_min _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("Informalidad" "Informalidad + VAB pc" "ITPP" "ITPP + VAB pc") ///
    title("Tabla 3 (Robustez, sin CABA). Regulación de entrada, política e informalidad / ITPP") ///
    nonotes label

*=========================================================
* BLOQUE 2: RILE
* (se agrega al mismo archivo, sin repetir título ni encabezados)
*=========================================================
estimates clear

reg tasa_informal_independientes rile_prom, robust
estimates store m1

reg tasa_informal_independientes rile_prom ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 rile_prom, robust
estimates store m3

reg itpp_2023 rile_prom ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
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

reg tasa_informal_independientes pct_anios_pj, robust
estimates store m1

reg tasa_informal_independientes pct_anios_pj ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_anios_pj, robust
estimates store m3

reg itpp_2023 pct_anios_pj ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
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

reg tasa_informal_independientes pct_pj_2001_2026, robust
estimates store m1

reg tasa_informal_independientes pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_pj_2001_2026, robust
estimates store m3

reg itpp_2023 pct_pj_2001_2026 ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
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

reg tasa_informal_independientes pct_pj_2015_2026, robust
estimates store m1

reg tasa_informal_independientes pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m2

reg itpp_2023 pct_pj_2015_2026, robust
estimates store m3

reg itpp_2023 pct_pj_2015_2026 ln_vab_pc_2024, robust
estimates store m4

esttab m1 m2 m3 m4 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(pct_pj_2015_2026 _cons) order(pct_pj_2015_2026 _cons) ///
    varlabels(_cons "Constante") ///
    nomtitles nonumbers nonotes ///
    label ///
    addnote("Test de robustez leave-one-out: se excluye a CABA de la muestra (N=23 en todas las especificaciones, vs. N=24 en la Tabla 3 original)." ///
            "Cada fila es una regresión bivariada independiente (esa X sola). Las columnas ""+ VAB pc"" agregan Ln VAB per cápita 2024 como control (coeficiente omitido por brevedad)." ///
            "Errores estándar robustos entre paréntesis." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 3 (robustez, sin CABA) exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
