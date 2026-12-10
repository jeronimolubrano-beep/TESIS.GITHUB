*=========================================================
* TABLA — Estadísticas descriptivas: RILE final y %PJ (3 medidas)
* Variables:
*   rile_final           "RILE"
*   pct_anios_pj_total   "% Años PJ (1983-2026)"
*   pct_pj_2001_2026     "% Años PJ (2001-2026)"
*   pct_pj_2015_2026     "% Años PJ (2015-2026)"
* Nota: se usan las 3 medidas continuas de %PJ (recortes temporales
*       del promedio histórico), consistente con Politica_vs_nmin_v3.do
*       y reg_05_tabla_politica_outcomes_v1.do. No se incluye
*       dummy_pj_actual (es una dummy binaria, no una "medida" de %PJ
*       en el mismo sentido) ni consec_pj_actual. Si se quiere agregar
*       alguna de las dos, sumarla a la lista de estpost summarize.
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
*
* ADVERTENCIA -- VERIFICAR ANTES DE CORRER:
* Este .do requiere la versión del merge actualizada el 25/08/2026,
* que incluye pct_pj_2001_2026 y pct_pj_2015_2026. Ajustar las rutas
* de `cd' y `use' de abajo si tu carpeta local difiere.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable rile_final           "RILE"
label variable pct_anios_pj_total   "\% Años PJ (1983-2026)"
label variable pct_pj_2001_2026     "\% Años PJ (2001-2026)"
label variable pct_pj_2015_2026     "\% Años PJ (2015-2026)"

*---------------------------------------------------------
* ESTADISTICA DESCRIPTIVA -> EXPORT .tex
*---------------------------------------------------------
eststo clear
estpost summarize rile_final pct_anios_pj_total pct_pj_2001_2026 pct_pj_2015_2026

esttab using "Tabla_Descriptiva_RILE_PJ.tex", replace ///
    booktabs ///
    cells("count(fmt(%9.0f) label(N)) mean(fmt(%9.2f) label(Media)) sd(fmt(%9.2f) label(Desvío Est.)) min(fmt(%9.2f) label(Mín)) max(fmt(%9.2f) label(Máx))") ///
    nomtitle nonumber noobs label ///
    title("Estadísticas descriptivas: RILE y \%PJ (tres medidas)") ///
    addnote("RILE = rile\_final, índice de orientación económica del partido gobernante (ver RILE\_reconstruccion\_metodologia.md sobre su construcción y limitaciones)." ///
            "\%PJ = porcentaje de años con gobernador PJ (kirchnerista o federal), calculado sobre tres recortes temporales: 1983-2026 (total histórico), 2001-2026 y 2015-2026." ///
            "N=24 provincias en las cuatro variables.")

di "Tabla exportada a: Tabla_Descriptiva_RILE_PJ.tex"

*=========================================================
* FIN
*=========================================================
