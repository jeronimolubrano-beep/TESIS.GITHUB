*=========================================================
* TABLA VI (réplica) — Correlación N_min (niveles) vs ln VAB per cápita
* TABLA III PANEL B (réplica) — Comparación de medias por cuartil de VAB per cápita
*
* Referencia: Djankov, La Porta, Lopez-de-Silanes & Shleifer (2002),
* "The Regulation of Entry", QJE 117(1).
*   - Tabla VI original: corr(ln procedimientos, ln PBI per cápita) = -0.5518, p<0.01
*   - Tabla III Panel B original: cuartil superior de ingreso = 6.8 procedimientos;
*     resto de la muestra = 11.8 procedimientos
*
* Acá: N_min (procedimientos SRL, 24 provincias) vs ln_vab_pc_2024 (VAB provincial
* 2024 / población Censo 2022, en log) como proxy de ingreso — ahora sí per cápita,
* usando poblacion_censo2022 (INDEC, Censo Nacional 2022, resultados definitivos)
* agregada a DRIL_P_clean.dta.
*
* N_min se usa en NIVELES, no en log: rango 9-14 (factor 1.56x), skewness ~0.19
* (casi simétrica, sin outliers) — no hay asimetría ni heterocedasticidad que el log
* deba corregir, a diferencia de VAB per cápita donde el log sí es estándar/necesario.
* Solo N_min (se saca N_max del análisis).
*
* Fuente datos: DRIL_P_clean.dta (24 provincias)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Primeras tablas"

use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Bases de datos/DRIL_P_clean.dta", clear

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* ETIQUETAS DE VARIABLES
*---------------------------------------------------------
label variable N_min           "N_min (procedimientos SRL)"
label variable vab_pc_2024     "VAB per cápita provincial 2024 (VAB / población Censo 2022)"
label variable ln_vab_pc_2024  "Ln VAB per cápita provincial 2024"

*=========================================================
* BLOQUE 1 — Réplica Tabla VI: correlación de Pearson
* (N_min en niveles vs log VAB per cápita)
*=========================================================

di as text "-----------------------------------------------------------"
di as text "Réplica Tabla VI — Pearson: N_min (niveles) vs ln(VAB per cápita 2024)"
di as text "-----------------------------------------------------------"
pwcorr N_min ln_vab_pc_2024, sig obs

di as text "-----------------------------------------------------------"
di as text "Robustez no paramétrica — Spearman: N_min vs ln(VAB per cápita 2024)"
di as text "-----------------------------------------------------------"
spearman N_min ln_vab_pc_2024, stats(rho p)

* Exportar matriz de correlación con significancia a RTF
estpost correlate N_min ln_vab_pc_2024, matrix
esttab using "Tabla6_CorrelacionNminVAB.rtf", replace ///
    unstack not noobs compress ///
    title("Tabla 6 (réplica Tabla VI, Djankov et al. 2002). Correlación entre regulación de entrada y VAB per cápita provincial") ///
    addnote("Correlaciones de Pearson. N=24 provincias." ///
            "N_min en niveles (no en log: rango 9-14, sin asimetría relevante)." ///
            "ln_vab_pc_2024: log de VAB per cápita provincial 2024 (VAB / población Censo 2022, INDEC, resultados definitivos)." ///
            "Referencia: Djankov et al. (2002), Tabla VI, reportan corr(ln procedimientos, ln PBI per cápita) = -0.5518, p<0.01 en muestra cross-country.")

*=========================================================
* BLOQUE 2 — Réplica Tabla III Panel B: comparación de medias
* por cuartil de VAB per cápita (Q1 vs Q4, grupos simétricos n=6 y n=6;
* Q2-Q3 quedan fuera de la comparación, no se pooleán como "resto")
*=========================================================

estimates clear

* vab_q4/top_q4 son variables derivadas de este análisis, no deben persistir en
* DRIL_P_clean.dta. Si el .dta ya las tiene guardadas (p.ej. por un save accidental
* desde una sesión interactiva de Stata), las borramos acá para poder recrearlas.
cap drop vab_q4
cap drop top_q4

xtile vab_q4 = vab_pc_2024, nq(4)
label define q4lbl 1 "Q1 (menor VAB pc)" 2 "Q2" 3 "Q3" 4 "Q4 (mayor VAB pc)"
label values vab_q4 q4lbl

di as text "-----------------------------------------------------------"
di as text "N_min promedio por cuartil de VAB per cápita (los 4 cuartiles, referencia)"
di as text "-----------------------------------------------------------"
table vab_q4, statistic(mean N_min) statistic(sd N_min) statistic(count N_min)

di as text "-----------------------------------------------------------"
di as text "Réplica Tabla III Panel B — N_min: Q1 (menor VAB pc) vs Q4 (mayor VAB pc)"
di as text "-----------------------------------------------------------"
ttest N_min if inlist(vab_q4,1,4), by(vab_q4) unequal

* Tabla resumen (medias Q1 vs Q4) a RTF, estilo Tabla III Panel B
eststo clear
estpost tabstat N_min if inlist(vab_q4,1,4), by(vab_q4) statistics(mean sd n) columns(statistics)
esttab using "Tabla7_MediasCuartilVAB.rtf", replace ///
    cells("mean(fmt(2)) sd(fmt(2)) count") noobs nonumber ///
    title("Tabla 7 (réplica Tabla III Panel B, Djankov et al. 2002). N_min: Q1 vs Q4 de VAB per cápita provincial") ///
    collabels("Media" "DE" "N") ///
    addnote("Q1 = cuartil de menor VAB per cápita (n=6: Corrientes, Formosa, Jujuy, Misiones, Salta, Tucumán). Q4 = cuartil de mayor VAB per cápita (n=6: CABA, Chubut, La Pampa, Neuquén, Santa Cruz, Tierra del Fuego). Q2-Q3 (n=12) quedan fuera de esta comparación." ///
            "VAB per cápita = vab_2024_mp2004 / poblacion_censo2022 (INDEC, Censo Nacional 2022, resultados definitivos)." ///
            "Referencia: Djankov et al. (2002), Tabla III Panel B, reportan 6.8 procedimientos en el cuartil superior de ingreso vs. 11.8 en el resto de la muestra cross-country (comparación cuartil vs. resto, no cuartil vs. cuartil).")

estimates clear

di as text "Tabla 6 exportada a: Tabla6_CorrelacionNminVAB.rtf"
di as text "Tabla 7 exportada a: Tabla7_MediasCuartilVAB.rtf"

*=========================================================
* FIN
*=========================================================
g�������� ğ	
