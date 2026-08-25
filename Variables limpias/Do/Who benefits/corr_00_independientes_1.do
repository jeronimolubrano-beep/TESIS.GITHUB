*=========================================================
* TABLA DE CORRELACIONES — Variables independientes entre sí
*
* Corre la matriz de correlaciones entre las variables INDEPENDIENTES
* del modelo (deja afuera la variable dependiente
* tasa_informal_independientes y las variables del ICP -pilares e
* icp_total_2024-, que se van a analizar en una tabla aparte).
*
* Variables independientes incluidas (mismas variables y mismo criterio
* de selección que en ITTP+IPSEL.X.do / reg_03_tabla3.do, reemplazando
* itpp_2023 por pct_digital):
*   n_min          "N_min"          - procedimientos mínimos para constituir una SRL
*   rile_final     "RILE"
*   pct_anios_pj_total "% Años PJ"  - serie completa 1983-2026
*   digital_proc   "D2"             - digitalización del trámite, escala 0-1
*                                      (0=100% presencial, 1=100% digital), generada
*                                      acá como (3 - d2)/3
*   ipsel_74       "IPSEL 2023"     - escala original 0-74 (no ipsel_100)
*   pct_digital    "% Digital"      - % de trámites ejecutables 100% online
*
* Fuente datos: DRIL_v3_merged_RILE.dta (24 provincias)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/Variables limpias/Tablas"
use "/Users/jeron/Documents/TESIS/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* El .dta puede traer digital_proc ya guardada de una corrida anterior;
* cap drop evita que el script se corte con "already defined".
cap drop digital_proc
gen digital_proc = (3 - d2) / 3

label variable n_min                "N_min"
label variable rile_final           "RILE"
label variable pct_anios_pj_total   "% Años PJ"
label variable digital_proc         "D2 (digitalización)"
label variable ipsel_74             "IPSEL 2023 (0-74)"
label variable pct_digital          "% Digital"

local indep_vars n_min rile_final pct_anios_pj_total digital_proc ipsel_74 pct_digital

log using "Corr_Independientes.log", replace text

di as text _n "{hline 80}"
di as text "MATRIZ DE CORRELACIONES — VARIABLES INDEPENDIENTES (N=24 provincias)"
di as text "{hline 80}"

correlate `indep_vars'

di as text _n "Matriz con N de observaciones pareadas por celda (pwcorr):"
pwcorr `indep_vars', obs

log close

cap which esttab
if _rc ssc install estout, replace
estpost correlate `indep_vars', matrix
esttab using "Tabla_Corr_Independientes.rtf", replace ///
    unstack not noobs compress ///
    title("Matriz de correlaciones — variables independientes") ///
    label

di as text _n "Listo. Log guardado en: Corr_Independientes.log"

*=========================================================
* FIN
*=========================================================
