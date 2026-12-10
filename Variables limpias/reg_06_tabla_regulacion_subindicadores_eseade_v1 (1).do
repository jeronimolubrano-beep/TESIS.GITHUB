*=========================================================
* TABLA 6 v1 — Regulación/digitalización -> sub-indicadores
*              DESAGREGADOS del ICP (ESEADE), en vez de los
*              4 pilares o el ICP Total
*
* Contexto (ver conversación con Rafael, 26/08/2026): Rafael senaló
* que usar índices compuestos (pilares del ICP, ICP Total) se aleja
* de la metodología de Djankov et al. (2002) -- cuyas variables
* dependientes en la Tabla IV son indicadores desagregados de un
* solo constructo cada uno (ISO 9000, contaminación del agua,
* muertes por envenenamiento/infecciones, tamaño y empleo de la
* economía informal, competencia en el mercado de bienes) -- y
* sugirió correr variables por separado en vez de en índices
* multi-dominio. Esta tabla reemplaza los 4 pilares/ICP Total de
* Tabla4_v3_ESEADE.rtf por 5 sub-indicadores del ICP tomados
* individualmente:
*   - Salario Privado (% Ingreso per cápita)      [Pilar 3]
*   - Trabajadores Activos (per cápita)            [Pilar 3]
*   - Mortalidad Infantil (cada 1000 hab)          [Pilar 4 - Salud]
*   - Esperanza de Vida (cada 1000 hab)            [Pilar 4 - Salud]
*   - Cobertura de Salud (cada 1000 hab)           [Pilar 4 - Salud]
*
* IMPORTANTE sobre la escala: estos 5 sub-indicadores NO están en
* unidades originales ($ , per cápita, años, %). Son los puntajes
* del ÍNDICE de cada sub-indicador tal como los publica ESEADE
* (escala 0-10, normalización min-max entre las 24 provincias:
* 10 = mejor desempeño relativo del conjunto, 0 = peor). Es decir,
* siguen siendo "índices" en sentido estricto (no las unidades
* originales de Djankov), pero YA NO son índices compuestos/
* multi-dominio como los pilares -- cada uno mide un solo
* constructo, sin blending. Esto atiende el pedido de Rafael de
* "correr las variables por separado" (un constructo por Y), aunque
* no resuelve del todo el punto de usar unidades originales. Si se
* quiere ir a unidades originales (ej. tasa de mortalidad infantil
* cada 1000 nacidos vivos, USD de salario privado promedio, etc.),
* hay que re-extraer esos datos crudos del informe/fuentes primarias
* (DNAP, INDEC) -- el PDF de ESEADE solo publica esos crudos como
* texto narrativo por provincia, no en una tabla consolidada.
*
* Fuente de estos 5 sub-indicadores: ESEADE, "Informe Provincial
* 2025" (Iván Cachanosky, Año 2 - Octubre 2025), Cuadro 1 y los
* "GRÁFICO N: ÍNDICE PROVINCIAL DE [provincia]" de cada capítulo
* provincial (uno por provincia, págs. 17-114). Extraídos a mano de
* los 24 gráficos de barras (uno por provincia) el 26/08/2026.
*
* Y (una por bloque de filas, 5 en total, cada una con y sin control
*    VAB per cápita x 4 X = 8 columnas por bloque):
*   salario_privado_idx, trabajadores_activos_idx,
*   mortalidad_infantil_idx, esperanza_vida_idx, cobertura_salud_idx
* X (una regresión bivariada separada por columna):
*   n_min, d2_inv, pct_digital, ipsel_74
*
* Fuente datos base: DRIL_v3_merged_RILE_2.dta (24 provincias)
*
* ADVERTENCIA -- VERIFICAR ANTES DE CORRER:
* 1) Este .do asume que DRIL_v3_merged_RILE_2.dta tiene una variable
*    `cod_indec` (código INDEC de 2 dígitos, string, con cero inicial
*    -- ej. "02" para CABA) para mergear. Esta es la clave de merge
*    recomendada en context_IPSEL.md (los nombres de provincia traen
*    tildes y "Tierra del Fuego..." es una cadena larga con coma).
*    Si tu base usa otra clave (ej. `juris_id`, `provincia` string,
*    un código numérico sin cero inicial), ajustá la sección de abajo
*    "INPUT DE SUB-INDICADORES ESEADE" y el merge.
* 2) Los códigos INDEC de 2 dígitos usados abajo son conocimiento
*    general (estándar INDEC), NO provienen de un archivo del
*    proyecto -- confirmalos contra la fuente que usa el resto de tu
*    base antes de confiar en el merge (ver nota de context_IPSEL.md).
* 3) Los 24 valores 0-10 fueron transcriptos a mano leyendo los
*    gráficos de barras del PDF. Si alguno te resulta extraño al
*    correr `list`, volvé a chequear contra el gráfico de esa
*    provincia en el informe.
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas"

* --- Verificar/instalar estout (esttab) si hiciera falta ---
cap which esttab
if _rc ssc install estout, replace

*---------------------------------------------------------
* INPUT DE SUB-INDICADORES ESEADE 2025 (escala 0-10)
*---------------------------------------------------------
tempfile eseade_subind

input str30 provincia str2 cod_indec double(salario_privado_idx trabajadores_activos_idx mortalidad_infantil_idx esperanza_vida_idx cobertura_salud_idx)
"CABA"                  "02"  8.4  10.0  9.5  9.5  9.1
"Buenos Aires"          "06"  4.1   1.1  6.3  5.1  4.3
"Catamarca"             "10"  1.7   0.8  4.5  6.8  3.8
"Cordoba"               "14"  3.1   2.1  6.4  6.4  4.0
"Corrientes"            "18"  1.6   1.2  0.0  3.6  5.7
"Chaco"                 "22"  1.3   0.5  3.3  0.0  0.0
"Chubut"                "26"  7.9   2.4  6.0  7.0  7.6
"Entre Rios"            "30"  2.3   0.9  3.3  4.7  5.6
"Formosa"               "34"  1.4   0.2  2.2  2.9  0.2
"Jujuy"                 "38"  1.4   0.7  6.9  5.2  2.0
"La Pampa"              "42"  3.0   1.1  4.1  7.4  4.8
"La Rioja"              "46"  1.8   0.7  2.0  5.5  3.6
"Mendoza"               "50"  2.1   1.2  9.1  7.6  4.2
"Misiones"              "54"  0.8   0.7  4.4  3.1  3.8
"Neuquen"               "58"  10.0  2.3  7.2  9.9  5.4
"Rio Negro"             "62"  4.9   1.5  7.0  7.7  5.7
"Salta"                 "66"  2.5   0.8  2.8  4.7  4.5
"San Juan"              "70"  2.7   0.9  4.2  5.3  3.1
"San Luis"              "74"  3.4   1.0  8.8  7.2  3.9
"Santa Cruz"            "78"  10.0  1.5  0.2  5.5  10.0
"Santa Fe"              "82"  3.6   1.5  7.5  4.9  6.4
"Santiago del Estero"   "86"  0.0   0.4  5.2  3.5  1.2
"Tucuman"               "90"  1.1   1.2  5.2  5.2  4.9
"Tierra del Fuego"      "94"  6.8   3.8  4.0  8.9  10.0
end

label variable salario_privado_idx      "Salario Privado (índice ESEADE 0-10)"
label variable trabajadores_activos_idx "Trabajadores Activos (índice ESEADE 0-10)"
label variable mortalidad_infantil_idx  "Mortalidad Infantil (índice ESEADE 0-10, 10=mejor)"
label variable esperanza_vida_idx       "Esperanza de Vida (índice ESEADE 0-10)"
label variable cobertura_salud_idx      "Cobertura de Salud (índice ESEADE 0-10)"

save "`eseade_subind'", replace

*---------------------------------------------------------
* MERGE CON LA BASE PRINCIPAL
*---------------------------------------------------------
use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

* AJUSTAR: reemplazar `cod_indec' por la clave real de tu base si es
* distinta (ver advertencia (1) en el encabezado de este archivo).
merge 1:1 cod_indec using "`eseade_subind'"

* Chequeo de calidad del merge -- no debería haber _merge==1 ni ==2
* si las 24 provincias están en ambas bases con el mismo código.
tab _merge
list provincia cod_indec if _merge != 3
drop _merge

*---------------------------------------------------------
* PREPARACION DE VARIABLES (igual que en reg_04/reg_05)
*---------------------------------------------------------
cap gen d2_inv = 3 - d2
cap label variable d2_inv "D2 (invertido: 0=presencial, 3=digital)"

label variable n_min         "N_min"
label variable pct_digital   "% Trámites digitales"
label variable ipsel_74      "IPSEL 2023 (0-74)"
label variable ln_vab_pc_2024 "Ln VAB per cápita 2024"

local outfile "Tabla6_v1_Regulacion_SubindicadoresESEADE.rtf"

*=========================================================
* BLOQUE 1: Y = Salario Privado (índice 0-10)
* (primer bloque: incluye título, encabezados y numeración)
*=========================================================
estimates clear

reg salario_privado_idx n_min, robust
estimates store m1
reg salario_privado_idx n_min ln_vab_pc_2024, robust
estimates store m2
reg salario_privado_idx d2_inv, robust
estimates store m3
reg salario_privado_idx d2_inv ln_vab_pc_2024, robust
estimates store m4
reg salario_privado_idx pct_digital, robust
estimates store m5
reg salario_privado_idx pct_digital ln_vab_pc_2024, robust
estimates store m6
reg salario_privado_idx ipsel_74, robust
estimates store m7
reg salario_privado_idx ipsel_74 ln_vab_pc_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", replace ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    order(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Salario Privado (índice 0-10)", pattern(1 0 0 0 0 0 0 0) span) ///
    mtitles("N_min" "N_min +VAB" "D2" "D2 +VAB" "%Digital" "%Digital +VAB" "IPSEL" "IPSEL +VAB") ///
    title("Tabla 6 v1. Regulación/digitalización y sub-indicadores desagregados del ICP (ESEADE)") ///
    nonotes label

*=========================================================
* BLOQUE 2: Y = Trabajadores Activos (índice 0-10)
*=========================================================
estimates clear

reg trabajadores_activos_idx n_min, robust
estimates store m1
reg trabajadores_activos_idx n_min ln_vab_pc_2024, robust
estimates store m2
reg trabajadores_activos_idx d2_inv, robust
estimates store m3
reg trabajadores_activos_idx d2_inv ln_vab_pc_2024, robust
estimates store m4
reg trabajadores_activos_idx pct_digital, robust
estimates store m5
reg trabajadores_activos_idx pct_digital ln_vab_pc_2024, robust
estimates store m6
reg trabajadores_activos_idx ipsel_74, robust
estimates store m7
reg trabajadores_activos_idx ipsel_74 ln_vab_pc_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    order(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Trabajadores Activos (índice 0-10)", pattern(1 0 0 0 0 0 0 0) span) ///
    mtitles("N_min" "N_min +VAB" "D2" "D2 +VAB" "%Digital" "%Digital +VAB" "IPSEL" "IPSEL +VAB") ///
    nonumbers nonotes label

*=========================================================
* BLOQUE 3: Y = Mortalidad Infantil (índice 0-10, 10=mejor)
*=========================================================
estimates clear

reg mortalidad_infantil_idx n_min, robust
estimates store m1
reg mortalidad_infantil_idx n_min ln_vab_pc_2024, robust
estimates store m2
reg mortalidad_infantil_idx d2_inv, robust
estimates store m3
reg mortalidad_infantil_idx d2_inv ln_vab_pc_2024, robust
estimates store m4
reg mortalidad_infantil_idx pct_digital, robust
estimates store m5
reg mortalidad_infantil_idx pct_digital ln_vab_pc_2024, robust
estimates store m6
reg mortalidad_infantil_idx ipsel_74, robust
estimates store m7
reg mortalidad_infantil_idx ipsel_74 ln_vab_pc_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    order(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Mortalidad Infantil (índice 0-10, 10=mejor)", pattern(1 0 0 0 0 0 0 0) span) ///
    mtitles("N_min" "N_min +VAB" "D2" "D2 +VAB" "%Digital" "%Digital +VAB" "IPSEL" "IPSEL +VAB") ///
    nonumbers nonotes label

*=========================================================
* BLOQUE 4: Y = Esperanza de Vida (índice 0-10)
*=========================================================
estimates clear

reg esperanza_vida_idx n_min, robust
estimates store m1
reg esperanza_vida_idx n_min ln_vab_pc_2024, robust
estimates store m2
reg esperanza_vida_idx d2_inv, robust
estimates store m3
reg esperanza_vida_idx d2_inv ln_vab_pc_2024, robust
estimates store m4
reg esperanza_vida_idx pct_digital, robust
estimates store m5
reg esperanza_vida_idx pct_digital ln_vab_pc_2024, robust
estimates store m6
reg esperanza_vida_idx ipsel_74, robust
estimates store m7
reg esperanza_vida_idx ipsel_74 ln_vab_pc_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    order(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Esperanza de Vida (índice 0-10)", pattern(1 0 0 0 0 0 0 0) span) ///
    mtitles("N_min" "N_min +VAB" "D2" "D2 +VAB" "%Digital" "%Digital +VAB" "IPSEL" "IPSEL +VAB") ///
    nonumbers nonotes label

*=========================================================
* BLOQUE 5: Y = Cobertura de Salud (índice 0-10)
* (último bloque: se agrega la nota final)
*=========================================================
estimates clear

reg cobertura_salud_idx n_min, robust
estimates store m1
reg cobertura_salud_idx n_min ln_vab_pc_2024, robust
estimates store m2
reg cobertura_salud_idx d2_inv, robust
estimates store m3
reg cobertura_salud_idx d2_inv ln_vab_pc_2024, robust
estimates store m4
reg cobertura_salud_idx pct_digital, robust
estimates store m5
reg cobertura_salud_idx pct_digital ln_vab_pc_2024, robust
estimates store m6
reg cobertura_salud_idx ipsel_74, robust
estimates store m7
reg cobertura_salud_idx ipsel_74 ln_vab_pc_2024, robust
estimates store m8

esttab m1 m2 m3 m4 m5 m6 m7 m8 using "`outfile'", append ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    r2 noobs ///
    keep(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    order(n_min d2_inv pct_digital ipsel_74 ln_vab_pc_2024 _cons) ///
    varlabels(_cons "Constante") ///
    mgroups("Variable dependiente: Cobertura de Salud (índice 0-10)", pattern(1 0 0 0 0 0 0 0) span) ///
    mtitles("N_min" "N_min +VAB" "D2" "D2 +VAB" "%Digital" "%Digital +VAB" "IPSEL" "IPSEL +VAB") ///
    nonumbers nonotes label ///
    addnote("Cada columna es una regresión bivariada independiente (esa X de regulación/digitalización sola, dentro de cada bloque de Y). Las columnas ""+VAB"" agregan Ln VAB per cápita 2024 como control." ///
            "Los 5 Y son sub-indicadores DESAGREGADOS del ICP (ESEADE, Informe Provincial 2025) tomados individualmente en vez de los 4 pilares/ICP Total -- ver nota metodológica al inicio de este archivo sobre por qué (crítica de Rafael, 26/08/2026: acercarse a la lógica de Djankov et al. 2002, Tabla IV, de indicadores de un solo constructo)." ///
            "IMPORTANTE: los 5 Y están en la escala del ÍNDICE ESEADE (0-10, normalización min-max entre las 24 provincias, 10=mejor desempeño relativo), NO en unidades originales. No son índices compuestos multi-dominio como los pilares, pero tampoco son las unidades crudas de Djankov." ///
            "D2 invertido: 0 = 100% presencial, 3 = 100% digital. % Trámites digitales: pasos ejecutables online / N_min × 100. IPSEL 2023: Índice Provincial de Servicios en Línea, escala 0-74 (IDDP 2023, Fundación País Abierto y Digital)." ///
            "Errores estándar robustos entre paréntesis. N=24 en todas las especificaciones (verificar tras el merge -- ver `tab _merge` al inicio del .do)." ///
            "* p<0.10, ** p<0.05, *** p<0.01.")

estimates clear

di "Tabla 6 v1 exportada a: `outfile'"

*=========================================================
* ESTADISTICA DESCRIPTIVA de los 5 sub-indicadores nuevos
*=========================================================
eststo clear
estpost summarize salario_privado_idx trabajadores_activos_idx mortalidad_infantil_idx esperanza_vida_idx cobertura_salud_idx
esttab using "Tabla_Descriptiva_v5_SubindicadoresESEADE.rtf", replace ///
    cells("count(fmt(%9.0f) label(N)) mean(fmt(%9.2f) label(Media)) sd(fmt(%9.2f) label(Desvío Est.)) min(fmt(%9.2f) label(Mín)) max(fmt(%9.2f) label(Máx))") ///
    nomtitle nonumber noobs label ///
    title("Estadísticas descriptivas: sub-indicadores desagregados del ICP (ESEADE 2025)")

*=========================================================
* FIN
*=========================================================
