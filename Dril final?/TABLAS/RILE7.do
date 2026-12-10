*=========================================================
* TABLA 10 — RILE y continuidad del PJ sobre Trámites, IPSEL
*            e Índice combinado (con control de VAB per cápita)
* Y (un bloque de 2 columnas cada una): n_min, ipsel_74,
*   indice_carga_regulatoria
* X (una por columna dentro de cada bloque, junto con VAB):
*   RILE_7 ("RILE"), pct_anios_pj_total ("AñosPJ")
* Especificación: reg Y X ln_vab_pc_2024, robust
*   (no hay columna "sola" sin VAB; todas llevan el control)
* Fuente datos: DRIL_v3_3_completa.dta (24 provincias)
*
* ADVERTENCIA (ver chat): esta base tiene n_min distinto al que
* generó el Cuadro 10 original (ej. Chubut = 12 acá vs. 11
* reconciliado el 25/08). Verificar si es la base vigente antes
* de reportar estos resultados.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/TABLAS"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/DRIL_v3_3_completa_RILE7_1.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable RILE_7                "RILE7"
label variable pct_anios_pj_total        "AñosPJ"
label variable ln_vab_pc_2024            "Ln VAB per cápita 2024"
label variable n_min                     "N_min"
label variable ipsel_74                  "IPSEL"
label variable indice_carga_regulatoria  "Índice comb."

local outfile "Tabla10_RILE_PJ_Nmin_IPSEL_IndiceComb.rtf"

*=========================================================
* BLOQUE 1: Y = N_min
*=========================================================
estimates clear

reg n_min RILE_7 ln_vab_pc_2024, robust
estimates store m1

reg n_min pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m2

*=========================================================
* BLOQUE 2: Y = IPSEL
*=========================================================
reg ipsel_74 RILE_7 ln_vab_pc_2024, robust
estimates store m3

reg ipsel_74 pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m4

*=========================================================
* BLOQUE 3: Y = Índice combinado
*=========================================================
reg indice_carga_regulatoria RILE_7 ln_vab_pc_2024, robust
estimates store m5

reg indice_carga_regulatoria pct_anios_pj_total ln_vab_pc_2024, robust
estimates store m6

*=========================================================
* TABLA CONSOLIDADA (6 columnas)
*=========================================================
esttab m1 m2 m3 m4 m5 m6 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ///
    keep(RILE_7 pct_anios_pj_total ln_vab_pc_2024 _cons) ///
    order(RILE_7 pct_anios_pj_total ln_vab_pc_2024 _cons) ///
    varlabels(RILE_7  "RILE7" pct_anios_pj_total "AñosPJ" ///
              ln_vab_pc_2024 "Ln VAB per cápita 2024" _cons "_cons") ///
    mtitles("N\_min" "N\_min" "IPSEL" "IPSEL" "Índice comb." "Índice comb.") ///
    title("RILE y continuidad del PJ sobre Trámites, IPSEL e índice combinado") ///
    addnote("Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones. Índice combinado = indice_carga_regulatoria (normalización min-max de N_min e ipsel_74; mayor = mayor carga regulatoria)." ///
            "También se corrieron especificaciones alternativas con pct_pj_2001_2026 y pct_pj_2015_2026 en lugar de pct_anios_pj_total, con resultados similares (no significativos); no se reportan en tabla." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 10 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
