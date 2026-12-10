*=========================================================
* TABLA — Estadística descriptiva de las variables de digitalización
* Variables: D2 invertido (d2_inv), % Trámites digitales (pct_digital),
*            IPSEL 2023 (ipsel_74)
* Fuente datos: DRIL_v3_merged_RILE_2.dta (24 provincias)
* Nota: se excluye digital_proc porque, según se verificó en
*       Politica_vs_nmin_v3.do, es idéntica a una transformación lineal
*       de d2 (digital_proc = (3-d2)/3); se sigue trabajando con d2_inv
*       por consistencia con el resto de las tablas de la tesis.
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
gen d2_inv = 3 - d2
label variable d2_inv    "D2 (invertido: 0=presencial, 3=digital)"
label variable pct_digital "% Trámites digitales"
label variable ipsel_74  "IPSEL 2023 (0-74)"

local outfile "Tabla_Descriptivos_Digitalizacion.tex"

*=========================================================
* ESTADISTICA DESCRIPTIVA
*=========================================================
estpost summarize d2_inv pct_digital ipsel_74, detail

esttab using "`outfile'", replace ///
    cells("count(fmt(%9.0f) label(N)) mean(fmt(%9.3f) label(Media)) sd(fmt(%9.3f) label(DesvEst)) min(fmt(%9.3f) label(Minimo)) p50(fmt(%9.3f) label(Mediana)) max(fmt(%9.3f) label(Maximo))") ///
    label nomtitle nonumber noobs ///
    title("Estadistica descriptiva - Variables de digitalizacion (N=24 provincias)")
