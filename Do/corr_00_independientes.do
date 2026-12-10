*=========================================================
* TABLA DE CORRELACIONES — Variables independientes entre sí
*
* Corre la matriz de correlaciones entre las variables INDEPENDIENTES
* del modelo (deja afuera la variable dependiente
* tasa_informal_independientes y las variables del ICP -pilares e
* icp_total_2024-, que se van a analizar en una tabla aparte).
*
* Variables independientes incluidas (mismas variables y mismo criterio
* de selección que en ITTP+IPSEL.X.do / reg_03_tabla3.do):
*   N_min          "N_min"          - procedimientos mínimos para constituir una SRL
*   rile_prom      "RILE"
*   pct_anios_pj   "% Años PJ"      - serie completa (no la de pct_pj_2001_2026 ni pct_pj_2015_2026)
*   digital_proc   "D2"             - digitalización del trámite, escala 0-1
*                                      (0=100% presencial, 1=100% digital), construida
*                                      como (3 - d2_modo_tramitacion)/3
*   ipsel_74       "IPSEL 2023"     - escala original 0-74 (no ipsel_100)
*   itpp_2023      "ITPP 2023"      - escala original 0-10 (no itpp_100)
*
* NOTA: el .dta también trae itpp_100, ipsel_100 e idx_itpp_ipsel
* (versiones reescaladas / índice compuesto). No se incluyen acá para
* evitar correlaciones ~1 con sus versiones originales; si los querés
* agregar, sumalos a la macro `indep_vars' más abajo.
*
* Fuente datos: DRIL_P_clean.dta (24 provincias)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min                "Tramites"
label variable digital_proc         "Indice Digitalizacion"
label variable pct_digital          "% Digitalizacion"
label variable ipsel_74             "IPSEL 2023 (0-74)"
label variable rile_final            "RILE"
label variable pct_anios_pj         "% Años PJ"
label variable ln_vab_pc_2024       "Log VAB per capita"

*---------------------------------------------------------
* LISTA DE VARIABLES INDEPENDIENTES
*---------------------------------------------------------
local indep_vars n_min digital_proc pct_digital ipsel_74 rile_final pct_anios_pj ln_vab_pc_2024

*---------------------------------------------------------
* MATRIZ DE CORRELACIONES
*---------------------------------------------------------
log using "Corr_Independientes.log", replace text

di as text _n "{hline 80}"
di as text "MATRIZ DE CORRELACIONES — VARIABLES INDEPENDIENTES (N=24 provincias)"
di as text "{hline 80}"

* Matriz de correlaciones simple (Pearson), con las observaciones usadas
correlate `indep_vars'

di as text _n "Matriz con N de observaciones pareadas por celda (pwcorr):"
pwcorr `indep_vars', obs

log close

*---------------------------------------------------------
* (Opcional) Exportar la matriz a un .rtf para pegar en la tesis,
* siguiendo el mismo esquema de esttab/estout que se usa en
* reg_03_tabla3.do y en ITTP+IPSEL.X.do
*---------------------------------------------------------
cap which esttab
if _rc ssc install estout, replace
estpost correlate `indep_vars', matrix
esttab using "Tabla_Corr_Independientes.tex", replace ///
    unstack not noobs compress ///
    title("Matriz de correlaciones — variables independientes") ///
    label

di as text _n "Listo. Log guardado en: Corr_Independientes.log"

*=========================================================
* FIN
*=========================================================

*LISTA IPSEL

sort ipsel_74 provincia
texsave provincia ipsel_74 using "ipsel_ranking.tex", ///
    title("IPSEL 1974 por provincia") varlabels frag replace
