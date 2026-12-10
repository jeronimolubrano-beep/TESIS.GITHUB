*=========================================================
* TABLA ADICIONAL (v3) — N_min, IPSEL e Índice combinado
*   (+ Ln VAB) vs sub-indicadores y pilares ESEADE + ITPP,
*   en FORMATO TROE (Djankov et al. 2002, QJE, Tabla IV):
*   variable dependiente en FILAS, coeficientes en COLUMNAS.
*
* Cambios v3 (sobre v2):
*   1) Se agregan 2 filas: pilar3_desarrollo_economico y
*      pilar4_capital_humano (pilares agregados del ICP,
*      ESEADE, ya presentes en la base principal -- no
*      requieren merge adicional). Total: 8 filas.
*   2) Se agregan 2 bloques de columnas además de N_min+VAB:
*        Bloque 2: ipsel_74 + ln_vab_pc_2024
*        Bloque 3: indice_carga_regulatoria + ln_vab_pc_2024
*      Cada bloque muestra su propio coeficiente de VAB,
*      constante y R2 (misma lógica que la Tabla 6 v10: cada
*      bloque es una regresión conjunta independiente).
*      Total: 8 filas × 3 bloques = 24 regresiones.
*   3) Con 13 columnas (1 label + 3 bloques × 4), esta tabla ya
*      justifica volver a sidewaystable + resizebox el día que
*      la transcribas a la tesis en LaTeX (a diferencia de la v2
*      de 5 columnas, que no lo necesitaba). Ojo: el archivo que
*      genera este .do es RTF (para Word), no LaTeX -- la
*      conversión a sidewaystable/resizebox es un paso manual
*      posterior, no algo que este .do produzca.
*
* ADVERTENCIA -- indice_carga_regulatoria:
*   Esta variable no aparece definida en ningún .do del proyecto
*   al que tengo acceso (solo se la menciona ya usada en la
*   Tabla 6 v10). Se asume que ya existe guardada en
*   DRIL_v3_3_completa.dta. El do corta con error explícito
*   si no la encuentra -- en ese caso, antes de generarla de
*   nuevo, pasame el gen/egen exacto que usaste originalmente
*   (la fórmula de normalización combinada tiene más de una
*   forma razonable de implementarse, y adivinarla puede dar
*   un índice distinto al que ya usaste en la Tabla 6 v10).
*
* (Resto de la lógica igual a v2: regresión conjunta X+VAB por
*  bloque, robust SE, significatividad en letras a/b/c como TROE.)
*=========================================================
clear all
set more off
cd "/Users/jeron/Documents/TESIS/Dril final?/TABLAS"
*---------------------------------------------------------
* Escapes RTF Unicode para tildes/eñe
*---------------------------------------------------------
local aa "\u225?"   /* á */
local ee "\u233?"   /* é */
local ii "\u237?"   /* í */
local oo "\u243?"   /* ó */
local uu "\u250?"   /* ú */
local nn "\u241?"   /* ñ */
*---------------------------------------------------------
* INPUT DE SUB-INDICADORES ESEADE 2025 (escala 0-10)
*---------------------------------------------------------
tempfile eseade_subind
input str19 provincia double(salario_privado_idx trabajadores_activos_idx mortalidad_infantil_idx esperanza_vida_idx cobertura_salud_idx)
"Buenos Aires"         4.1   1.1  6.3  5.1  4.3
"CABA"                 8.4  10.0  9.5  9.5  9.1
"Catamarca"            1.7   0.8  4.5  6.8  3.8
"Chaco"                1.3   0.5  3.3  0.0  0.0
"Chubut"               7.9   2.4  6.0  7.0  7.6
"Córdoba"              3.1   2.1  6.4  6.4  4.0
"Corrientes"           1.6   1.2  0.0  3.6  5.7
"Entre Ríos"           2.3   0.9  3.3  4.7  5.6
"Formosa"              1.4   0.2  2.2  2.9  0.2
"Jujuy"                1.4   0.7  6.9  5.2  2.0
"La Pampa"             3.0   1.1  4.1  7.4  4.8
"La Rioja"             1.8   0.7  2.0  5.5  3.6
"Mendoza"              2.1   1.2  9.1  7.6  4.2
"Misiones"             0.8   0.7  4.4  3.1  3.8
"Neuquén"              10.0  2.3  7.2  9.9  5.4
"Río Negro"            4.9   1.5  7.0  7.7  5.7
"Salta"                2.5   0.8  2.8  4.7  4.5
"San Juan"             2.7   0.9  4.2  5.3  3.1
"San Luis"             3.4   1.0  8.8  7.2  3.9
"Santa Cruz"           10.0  1.5  0.2  5.5  10.0
"Santa Fe"             3.6   1.5  7.5  4.9  6.4
"Santiago del Estero"  0.0   0.4  5.2  3.5  1.2
"Tierra del Fuego"     6.8   3.8  4.0  8.9  10.0
"Tucumán"              1.1   1.2  5.2  5.2  4.9
end
label variable salario_privado_idx      "Salario Privado (indice ESEADE 0-10)"
label variable trabajadores_activos_idx "Trabajadores Activos (indice ESEADE 0-10)"
label variable mortalidad_infantil_idx  "Mortalidad Infantil (indice ESEADE 0-10, 10=mejor)"
label variable esperanza_vida_idx       "Esperanza de Vida (indice ESEADE 0-10)"
label variable cobertura_salud_idx      "Cobertura de Salud (indice ESEADE 0-10)"
save "`eseade_subind'", replace
*---------------------------------------------------------
* MERGE CON LA BASE PRINCIPAL
*---------------------------------------------------------
use "/Users/jeron/Documents/TESIS/Dril final?/DRIL_v3_3_completa.dta", clear
merge 1:1 provincia using "`eseade_subind'"
tab _merge
list provincia if _merge != 3
drop _merge
*---------------------------------------------------------
* CHEQUEOS DE VARIABLES NECESARIAS
*---------------------------------------------------------
foreach v in itpp_2023 ipsel_74 pilar3_desarrollo_economico pilar4_capital_humano {
    cap confirm variable `v'
    if _rc {
        di as error "`v' no esta en DRIL_v3_3_completa.dta -- revisar antes de correr esta tabla."
        exit 198
    }
}
cap confirm variable indice_carga_regulatoria
if _rc {
    di as error "indice_carga_regulatoria no esta en la base. Esta variable no aparece definida en ningun .do del proyecto al que tengo acceso -- no la reconstruyo a ciegas porque la formula de normalizacion combinada puede implementarse de mas de una forma. Si ya la generaste en otra sesion, confirma que el .dta que estas usando aca sea la version guardada con esa variable. Si no, pasame el gen/egen original de la Tabla 6 v10 antes de correr esto."
    exit 198
}
label variable n_min          "N_min"
label variable ln_vab_pc_2024 "Ln VAB per capita 2024"
*---------------------------------------------------------
* PROGRAMA AUXILIAR: formatea coef+SE+significatividad de una
*   variable ya estimada en el ultimo `reg`. Devuelve en
*   r(cell) el texto RTF listo para una celda.
*---------------------------------------------------------
cap program drop fmtc
program define fmtc, rclass
    args varname
    local b  = _b[`varname']
    local se = _se[`varname']
    local df = e(df_r)
    local p  = 2*ttail(`df', abs(`b'/`se'))
    local sig ""
    if `p' < 0.01      local sig "{\super a}"
    else if `p' < 0.05 local sig "{\super b}"
    else if `p' < 0.10 local sig "{\super c}"
    local b_s  = string(`b',  "%9.4f")
    local se_s = string(`se', "%9.4f")
    return local cell "`b_s'`sig'\line (`se_s')"
end
*---------------------------------------------------------
* PROGRAMA PRINCIPAL: para un Y dado, corre 3 regresiones
*   (N_min+VAB, IPSEL+VAB, indice_carga_regulatoria+VAB) y
*   escribe una fila de 13 celdas en la tabla RTF.
*---------------------------------------------------------
cap program drop trow
program define trow
    args yvar ylabel
    * --- Bloque 1: N_min + VAB ---
    quietly reg `yvar' n_min ln_vab_pc_2024, robust
    fmtc n_min
    local cellX1 `"`r(cell)'"'
    fmtc ln_vab_pc_2024
    local cellV1 `"`r(cell)'"'
    fmtc _cons
    local cellC1 `"`r(cell)'"'
    local Rsq1  = string(e(r2), "%9.4f")
    local nobs1 = e(N)
    * --- Bloque 2: IPSEL + VAB ---
    quietly reg `yvar' ipsel_74 ln_vab_pc_2024, robust
    fmtc ipsel_74
    local cellX2 `"`r(cell)'"'
    fmtc ln_vab_pc_2024
    local cellV2 `"`r(cell)'"'
    fmtc _cons
    local cellC2 `"`r(cell)'"'
    local Rsq2  = string(e(r2), "%9.4f")
    local nobs2 = e(N)
    * --- Bloque 3: Indice combinado + VAB ---
    quietly reg `yvar' indice_carga_regulatoria ln_vab_pc_2024, robust
    fmtc indice_carga_regulatoria
    local cellX3 `"`r(cell)'"'
    fmtc ln_vab_pc_2024
    local cellV3 `"`r(cell)'"'
    fmtc _cons
    local cellC3 `"`r(cell)'"'
    local Rsq3  = string(e(r2), "%9.4f")
    local nobs3 = e(N)
    if `nobs1' != 24 | `nobs2' != 24 | `nobs3' != 24 {
        di as error "ADVERTENCIA: `yvar' tiene N distinto de 24 en algun bloque (N1=`nobs1' N2=`nobs2' N3=`nobs3') -- revisar antes de usar esta fila."
    }
    file write tbl "\trowd\trgaph80\cellx1600\cellx2600\cellx3600\cellx4600\cellx5600\cellx6600\cellx7600\cellx8600\cellx9600\cellx10600\cellx11600\cellx12600\cellx13600" _n
    file write tbl "\intbl `ylabel'\cell `cellX1'\cell `cellV1'\cell `cellC1'\cell `Rsq1'\cell `cellX2'\cell `cellV2'\cell `cellC2'\cell `Rsq2'\cell `cellX3'\cell `cellV3'\cell `cellC3'\cell `Rsq3'\cell" _n
    file write tbl "\row" _n
    di as text "`ylabel'  ||  N_min b=`cellX1'  ||  IPSEL b=`cellX2'  ||  Comb b=`cellX3'"
end
*---------------------------------------------------------
* ARMADO DE LA TABLA RTF
*---------------------------------------------------------
file open tbl using "TablaX_v3_TROEformato_Subindicadores_Pilares_ITPP.tex", write replace
file write tbl "{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\froman Times New Roman;}}\fs18" _n
file write tbl "\qc\b N_min, IPSEL e `ii'ndice combinado (+ Ln VAB per c`aa'pita) sobre sub-indicadores, pilares ESEADE e ITPP\b0\par\par" _n
file write tbl "\ql" _n
file write tbl "\trowd\trgaph80\cellx1600\cellx2600\cellx3600\cellx4600\cellx5600\cellx6600\cellx7600\cellx8600\cellx9600\cellx10600\cellx11600\cellx12600\cellx13600" _n
file write tbl "\intbl\b Variable dependiente\cell N_min\cell VAB\cell Const.\cell R2\cell IPSEL\cell VAB\cell Const.\cell R2\cell `ii'ndice comb.\cell VAB\cell Const.\cell R2\cell\b0" _n
file write tbl "\row" _n
trow salario_privado_idx           "Salario Privado"
trow trabajadores_activos_idx      "Trabajadores Activos"
trow mortalidad_infantil_idx       "Mortalidad Infantil"
trow esperanza_vida_idx            "Esperanza de Vida"
trow cobertura_salud_idx           "Cobertura de Salud"
trow itpp_2023                     "ITPP 2023"
trow pilar3_desarrollo_economico   "Pilar Desarrollo Econ`oo'mico"
trow pilar4_capital_humano         "Pilar Capital Humano"
file write tbl "\pard\par" _n
file write tbl "\fs16 Notas: cada bloque (N_min, IPSEL, `ii'ndice combinado) es una regresi`oo'n conjunta independiente Y = X + Ln VAB per c`aa'pita 2024, con errores est`aa'ndar robustos entre par`ee'ntesis debajo de cada coeficiente (no hay columna \u8220?sola\u8221? sin VAB).\par" _n
file write tbl "a = significativo al 1%, b = al 5%, c = al 10%.\par" _n
file write tbl "IPSEL = ipsel_74 (IPSEL 2023, escala 0-74, mayor = mejor madurez de gobierno electr`oo'nico). `ii'ndice combinado = indice_carga_regulatoria (normalizaci`oo'n min-max de n_min e ipsel_74; mayor = mayor carga regulatoria).\par" _n
file write tbl "Salario Privado, Trabajadores Activos, Mortalidad Infantil, Esperanza de Vida y Cobertura de Salud son sub-indicadores desagregados del ICP (ESEADE, Informe Provincial 2025), en escala de `ii'ndice 0-10 (10 = mejor desempe`nn'o relativo). En Mortalidad Infantil el `ii'ndice ya est`aa' invertido: un valor mayor implica menor mortalidad relativa, no una tasa de mortalidad m`aa's alta.\par" _n
file write tbl "Pilar Desarrollo Econ`oo'mico y Pilar Capital Humano son los pilares AGREGADOS del ICP (ESEADE), en la misma escala 0-10 -- no son los sub-indicadores desagregados de las filas anteriores.\par" _n
file write tbl "ITPP 2023 (CIPPEC DT245) se incluye como variable de robustez institucional; no debe interpretarse como proxy de Autonom`ii'a Financiera del ICP por la circularidad ya documentada entre ambos `ii'ndices (ITPP compone ~40% del Pilar 2).\par" _n
file write tbl "N=24 en todas las especificaciones (verificado internamente por bloque; ver el log de Stata si alguna dio distinto de 24).\par" _n
file write tbl "}" _n
file close tbl
di "Tabla exportada a: TablaX_v3_TROEformato_Subindicadores_Pilares_ITPP.tex"
*=========================================================
* FIN
*=========================================================
