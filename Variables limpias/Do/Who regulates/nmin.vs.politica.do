*=========================================================
* TABLA — Determinantes políticos de la regulación provincial
* Y (una por columna, 4 en total): N_min, D2, % Trámites digitales, IPSEL
* X (misma regresión para las 4 Y, con las dos variables políticas
*    juntas en cada modelo): rile_final (RILE) y pct_anios_pj_total (%PJ)
* Especificación: reg Y rile_final pct_anios_pj_total, robust
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
* Nota: D2 se reporta invertido (gen d2_inv = 3 - d2) para que mayor
*       valor = mayor digitalización, consistente con pct_digital e
*       ipsel_74. Si se prefiere la escala original de d2 (0=digital,
*       3=presencial), reemplazar d2_inv por d2 en el bloque 2.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear
* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*** generar D2

* Invertir D2: 0 = 100% presencial, 3 = 100% digital
gen d2_inv = 3 - d2
label variable d2_inv "D2 (invertido: 0=presencial, 3=digital)"
*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min               "N_min"
label variable d2_inv               "D2"
label variable pct_digital          "% Trámites digitales"
label variable ipsel_74             "IPSEL 2023 (0-74)"
label variable rile_final           "RILE"
label variable pct_anios_pj_total   "% Años PJ (total 1983-2026)"

local outfile "Tabla_Politica_RILE_PJ.rtf"

*=========================================================
* Y1: N_min
*=========================================================
reg n_min rile_final pct_anios_pj_total, robust
estimates store m1

*=========================================================
* Y2: D2
*=========================================================
reg d2_inv rile_final pct_anios_pj_total, robust
estimates store m2

*=========================================================
* Y3: % Trámites digitales
*=========================================================
reg pct_digital rile_final pct_anios_pj_total, robust
estimates store m3

*=========================================================
* Y4: IPSEL 2023 (0-74)
*=========================================================
reg ipsel_74 rile_final pct_anios_pj_total, robust
estimates store m4

*=========================================================
* TABLA CONSOLIDADA (4 columnas = Y, filas = RILE, %PJ, Constante)
*=========================================================
esttab m1 m2 m3 m4 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ///
    keep(rile_final pct_anios_pj_total _cons) ///
    order(rile_final pct_anios_pj_total _cons) ///
    varlabels(_cons "Constante") ///
    mtitles("N_min" "D2" "% Trámites digitales" "IPSEL 2023") ///
    title("Determinantes políticos de la regulación provincial (OLS, errores estándar robustos)") ///
    addnote("Cada columna es una regresión OLS con robust: Y (N_min, D2, % Trámites digitales o IPSEL) sobre RILE y %PJ juntos en el mismo modelo." ///
            "RILE = rile_final, índice de orientación económica del partido gobernante (ver RILE_reconstruccion_metodologia.md). %PJ = pct_anios_pj_total, % de años 1983-2026 con gobernador PJ (K o federal)." ///
            "D2 invertido: 0 = 100% presencial, 3 = 100% digital. % Trámites digitales: pasos ejecutables online / N_min × 100. IPSEL 2023: Índice Provincial de Servicios en Línea, escala 0-74 (IDDP 2023, Fundación País Abierto y Digital)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
            "* p<0.10, ** p<0.05, *** p<0.01.") ///
    label

estimates clear

di "Tabla exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
