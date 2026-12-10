*=========================================================
* TABLA ADICIONAL (v4) — N_min + IPSEL en UNA MISMA regresión
*   conjunta, controlando por Ln VAB, vs sub-indicadores y
*   pilares ESEADE + ITPP, en FORMATO TROE (Djankov et al.
*   2002, QJE, Tabla IV): variable dependiente en FILAS,
*   coeficientes en COLUMNAS.
*
* Cambio v4 (sobre v3):
*   Ya no son 3 bloques de columnas (N_min+VAB / IPSEL+VAB /
*   Indice+VAB). Ahora es UNA sola regresión por fila:
*     reg Y n_min ipsel_74 ln_vab_pc_2024, robust
*   Se elimina indice_carga_regulatoria del diseño (y su
*   chequeo de existencia). Columnas: N_min, IPSEL, VAB,
*   Const., R2 (5 + 1 de label = 6 celdas por fila).
*
* Fuente datos: DRIL_v3_3_completa.dta (24 provincias)
* Salida: RTF (Word), no LaTeX -- la conversión a
*   sidewaystable/resizebox para Overleaf es un paso manual
*   posterior, no algo que este .do produzca.
*=========================================================
clear all
set more off
cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/TABLAS"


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
use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Dril final?/DRIL_v3_3_completa.dta"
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

label variable n_min          "Trámites"
label variable ipsel_74       "IPSEL"
label variable ln_vab_pc_2024 "Ln VAB per capita"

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
* PROGRAMA PRINCIPAL: para un Y dado, corre UNA regresion
*   conjunta (n_min + ipsel_74 + ln_vab_pc_2024) y escribe
*   una fila de 6 celdas en la tabla RTF.
*---------------------------------------------------------
cap program drop trow
program define trow
    args yvar ylabel
    quietly reg `yvar' n_min ipsel_74 ln_vab_pc_2024, robust
    fmtc n_min
    local cellN `"`r(cell)'"'
    fmtc ipsel_74
    local cellI `"`r(cell)'"'
    fmtc ln_vab_pc_2024
    local cellV `"`r(cell)'"'
    fmtc _cons
    local cellC `"`r(cell)'"'
    local Rsq  = string(e(r2), "%9.4f")
    local nobs = e(N)
    if `nobs' != 24 {
        di as error "ADVERTENCIA: `yvar' tiene N=`nobs' (distinto de 24) -- revisar antes de usar esta fila."
    }
    file write tbl "\trowd\trgaph80\cellx1800\cellx3600\cellx5400\cellx7200\cellx9000\cellx10800" _n
    file write tbl "\intbl `ylabel'\cell `cellN'\cell `cellI'\cell `cellV'\cell `cellC'\cell `Rsq'\cell" _n
    file write tbl "\row" _n
    di as text "`ylabel'  ||  N_min b=`cellN'  IPSEL b=`cellI'  VAB b=`cellV'"
end

*---------------------------------------------------------
* ARMADO DE LA TABLA RTF
*---------------------------------------------------------
file open tbl using "TablaX_v4_TROEformato_NminIPSELconjunto.tex", write replace
file write tbl "{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\froman Times New Roman;}}\fs18" _n
file write tbl "\qc\b N_min e IPSEL (regresi`oo'n conjunta, controlando por Ln VAB per c`aa'pita) sobre sub-indicadores, pilares ESEADE e ITPP\b0\par\par" _n
file write tbl "\ql" _n
file write tbl "\trowd\trgaph80\cellx1800\cellx3600\cellx5400\cellx7200\cellx9000\cellx10800" _n
file write tbl "\intbl\b Variable dependiente\cell N_min\cell IPSEL\cell Ln VAB\cell Const.\cell R2\cell\b0" _n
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
file write tbl "\fs16 Notas: cada fila es una `uu'nica regresi`oo'n conjunta Y = Trámites + IPSEL + Ln VAB per c`aa'pita 2024, con errores est`aa'ndar robustos entre par`ee'ntesis debajo de cada coeficiente.\par" _n
file write tbl "a = significativo al 1%, b = al 5%, c = al 10%.\par" _n
file write tbl "IPSEL = ipsel_74 (IPSEL 2023, escala 0-74, mayor = mejor madurez de gobierno electr`oo'nico).\par" _n
file write tbl "Salario Privado, Trabajadores Activos, Mortalidad Infantil, Esperanza de Vida y Cobertura de Salud son sub-indicadores desagregados del ICP (ESEADE, Informe Provincial 2025), en escala de `ii'ndice 0-10 (10 = mejor desempe`nn'o relativo). En Mortalidad Infantil el `ii'ndice ya est`aa' invertido: un valor mayor implica menor mortalidad relativa, no una tasa de mortalidad m`aa's alta.\par" _n
file write tbl "Pilar Desarrollo Econ`oo'mico y Pilar Capital Humano son los pilares AGREGADOS del ICP (ESEADE), en la misma escala 0-10 -- no son los sub-indicadores desagregados de las filas anteriores.\par" _n
file write tbl "ITPP 2023 (CIPPEC DT245) se incluye como variable de robustez institucional; no debe interpretarse como proxy de Autonom`ii'a Financiera del ICP por la circularidad ya documentada entre ambos `ii'ndices (ITPP compone ~40% del Pilar 2).\par" _n
file write tbl "N=24 en todas las especificaciones (verificado internamente por fila; ver el log de Stata si alguna dio distinto de 24).\par" _n
file write tbl "}" _n
file close tbl
di "Tabla exportada a: TablaX_v4_TROEformato_NminIPSELconjunto.tex"
*=========================================================
* FIN
*=========================================================
