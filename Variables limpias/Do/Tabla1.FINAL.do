*=========================================================
* TABLA 6 v8 — Y = tasa_informal_independientes (EPH 3T2025)
*              12 columnas, un solo bloque, formato académico Stata
*              estándar (X en filas via keep/order, Y en columnas).
*
* Nombres de fila (a pedido del usuario, 25/08/2026):
*   n_min                   -> "Trámites"
*   digital_proc (D2 inv.)  -> "Índice Digitalización"
*   ipsel_74                -> "Servicios en línea"
*   indice_carga_regulatoria (n_min+ipsel_74) -> "Trámites + Servicios en línea"
*
* Estructura (orden de filas: Trámites, Índice Digitalización,
* Servicios en línea, Trámites+Servicios en línea):
*   (1)-(3): X = Trámites (n_min) (sola / +VAB / +VAB+%PJ)
*   (4)-(6): X = Índice Digitalización (digital_proc) (sola / +VAB /
*            +VAB+%PJ)
*   (7)-(9): X = Trámites + Servicios en línea (indice_carga_regulatoria)
*            — n_min + ipsel_74 combinada por normalización min-max
*            (Vmax-Vi)/(Vmax-Vmin), mayor valor = mayor carga
*            regulatoria (más trámites y menor digitalización de
*            gobierno). (sola / +VAB / +VAB+%PJ)
*   (10)-(12): X = Servicios en línea (ipsel_74) sola: (10) sola,
*            (11) +VAB, (12) +VAB+%PJ — mismo orden de controles que
*            los bloques 1-3 (corregido 25/08/2026; antes tenía %PJ
*            antes que VAB, invertido por error).
* Orden de filas (consistente con el orden de columnas/bloques):
*   Trámites, Índice Digitalización, Trámites + Servicios en línea,
*   Servicios en línea. Se revirtió el orden de las dos últimas
*   (25/08/2026) porque poner "Servicios en línea" antes generaba una
*   inconsistencia estética: esa fila solo tiene datos en (10)-(12),
*   mientras que "Trámites + Servicios en línea" (fila de abajo) ya
*   tenía datos desde (7)-(9), más a la izquierda.
*
* Control político: pct_anios_pj_total ("%PJ 1983-2026") en las
*   columnas (3), (6) y (9).
*
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
*
* NOTA: el índice combinado de las columnas (7)-(9) usa Servicios en
*   línea (IPSEL), no Índice Digitalización (D2), por el problema de
*   granularidad/circularidad detectado por el usuario en una sesión
*   anterior (D2 es casi categórica y poco comparable en granularidad
*   con Trámites; sumar Trámites + cantidad de pasos digitales es
*   circular porque Trámites = pasos_digitales + pasos_presenciales).
*=========================================================

clear all
set more off
cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* PREPARACION DE VARIABLES
*---------------------------------------------------------
* D2 invertido y normalizado 0-1 (mayor = más digital)
cap confirm variable digital_proc
if _rc gen digital_proc = (3 - d2) / 3
label variable digital_proc "Índice Digitalización"

* --- Índice combinado N_min + IPSEL (normalización min-max, estilo ICP ESEADE) ---
qui summarize n_min
local nmin_min = r(min)
local nmin_max = r(max)
gen norm_nmin = (`nmin_max' - n_min) / (`nmin_max' - `nmin_min') * 10
label variable norm_nmin "N_min normalizado (0-10, mayor=menos trámites)"

qui summarize ipsel_74
local ipsel_min = r(min)
local ipsel_max = r(max)
gen norm_ipsel = (ipsel_74 - `ipsel_min') / (`ipsel_max' - `ipsel_min') * 10
label variable norm_ipsel "IPSEL normalizado (0-10, mayor=más digitalización de gobierno)"

gen indice_carga_regulatoria = 10 - (norm_nmin + norm_ipsel) / 2
label variable indice_carga_regulatoria "Trámites + Servicios en línea"

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable n_min                        "Trámites"
label variable ipsel_74                     "Servicios en línea"
label variable pct_anios_pj_total           "% Años PJ (1983-2026)"
label variable ln_vab_pc_2024               "Ln VAB per cápita 2024"
label variable tasa_informal_independientes "Informalidad (independientes)"

local outfile "Tabla6_v10_Tramites_IndiceDigitalizacion_ServiciosEnLinea.tex"

*=========================================================
* Sub-bloque 1 (cols 1-3): X = N_min
*=========================================================
estimates clear

reg tasa_informal_independientes n_min, robust
estimates store m1

reg tasa_informal_independientes n_min ln_vab_pc_2024, robust
estimates store m2

reg tasa_informal_independientes n_min ln_vab_pc_2024 pct_anios_pj_total, robust
estimates store m3

*=========================================================
* Sub-bloque 2 (cols 4-6): X = % Trámites digitales
*=========================================================
reg tasa_informal_independientes digital_proc, robust
estimates store m4

reg tasa_informal_independientes digital_proc ln_vab_pc_2024, robust
estimates store m5

reg tasa_informal_independientes digital_proc ln_vab_pc_2024 pct_anios_pj_total, robust
estimates store m6

*=========================================================
* Sub-bloque 3 (cols 7-9): X = índice combinado N_min + IPSEL
*=========================================================
reg tasa_informal_independientes indice_carga_regulatoria, robust
estimates store m7

reg tasa_informal_independientes indice_carga_regulatoria ln_vab_pc_2024, robust
estimates store m8

reg tasa_informal_independientes indice_carga_regulatoria ln_vab_pc_2024 pct_anios_pj_total, robust
estimates store m9

*=========================================================
* Sub-bloque 4 (cols 10-12): X = Servicios en línea (ipsel_74) sola
* Orden de controles: sola / +VAB / +VAB+%PJ (igual que bloques 1-3)
*=========================================================
reg tasa_informal_independientes ipsel_74, robust
estimates store m10

reg tasa_informal_independientes ipsel_74 ln_vab_pc_2024, robust
estimates store m11

reg tasa_informal_independientes ipsel_74 ln_vab_pc_2024 pct_anios_pj_total, robust
estimates store m12

*=========================================================
* TABLA FINAL: un solo esttab, 12 columnas, X en filas
*=========================================================
esttab m1 m2 m3 m4 m5 m6 m7 m8 m9 m10 m11 m12 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 ///
    keep(n_min digital_proc indice_carga_regulatoria ipsel_74 pct_anios_pj_total ln_vab_pc_2024 _cons) ///
    order(n_min digital_proc indice_carga_regulatoria ipsel_74 pct_anios_pj_total ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Informalidad (independientes)", pattern(1 0 0 0 0 0 0 0 0 0 0 0) span) ///
    mtitles("(1)" "(2)" "(3)" "(4)" "(5)" "(6)" "(7)" "(8)" "(9)" "(10)" "(11)" "(12)") nonumbers ///
    title("Tabla 6 v10. Trámites, Índice Digitalización, Servicios en línea y Trámites+Servicios en línea sobre informalidad independientes") ///
    label ///
    addnote("Columnas (1)-(3): X = Trámites (n_min) (sola / +VAB / +VAB+%PJ). Columnas (4)-(6): X = Índice Digitalización (digital_proc, D2 invertido y normalizado 0-1, mayor=más digital) (sola / +VAB / +VAB+%PJ). Columnas (7)-(9): X = Trámites + Servicios en línea (indice_carga_regulatoria, índice combinado n_min+ipsel_74 por normalización min-max (Vmax-Vi)/(Vmax-Vmin), mayor=más carga regulatoria) (sola / +VAB / +VAB+%PJ). Columnas (10)-(12): X = Servicios en línea (ipsel_74) sola (sola / +VAB / +VAB+%PJ)." ///
            "%PJ = pct_anios_pj_total, % de años 1983-2026 con gobernador PJ (K o federal)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones." ///
           )

estimates clear

di "Tabla 6 v10 exportada a: `outfile'"

*=========================================================
* FIN
*=========================================================
