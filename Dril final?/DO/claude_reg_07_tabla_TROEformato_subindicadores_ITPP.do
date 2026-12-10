*=========================================================
* TABLA ADICIONAL (v2) — Nmin + Ln VAB vs sub-indicadores
*   ESEADE + ITPP, en FORMATO TROE (Djankov et al. 2002,
*   QJE, Tabla IV): variable dependiente en FILAS, coeficientes
*   como COLUMNAS.
*
* Cambios v2 (pedido del usuario, sobre la salida de v1):
*   1) Se saca el subtítulo que menciona a los autores del
*      paper ancla (queda solo el título principal).
*   2) Los nombres de fila se simplifican: sin "(índice 0-10)"
*      ni aclaraciones de escala repetidas en cada fila -- esa
*      info va consolidada en una nota al pie.
*   3) Se saca la columna N (siempre 24) de la tabla; queda
*      como nota al pie. El N sigue calculándose internamente
*      fila por fila (e(N)) y el do avisa en el log si alguna
*      fila no da exactamente 24 (para detectar missing antes
*      de usar la tabla en la tesis).
*   4) Se corrige la codificación de tildes: v1 escribía UTF-8
*      crudo dentro de un RTF declarado \ansi, lo que Word lee
*      como Windows-1252 y produce mojibake (p.ej. "Ã­ndice").
*      v2 usa escapes Unicode de RTF (\uN?) para cada caracter
*      con tilde/eñe, que se renderizan bien sin depender del
*      codepage del lector.
*
* (El resto de la lógica es igual a v1: una sola regresión
*  conjunta Y = n_min + ln_vab_pc_2024 por Y, ITPP como sexto
*  Y, significatividad en letras a/b/c como TROE. Ver también
*  claude_reg_06_tabla_regulacion_subindicadores_eseade_v1.do
*  para la versión "Y en columnas" que sigue la convención fija
*  del resto de la tesis -- esta tabla es una excepción puntual
*  para replicar el layout de TROE Tabla IV.)
*=========================================================

clear all
set more off

cd "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Tablas"

*---------------------------------------------------------
* Escapes RTF Unicode para tildes/eñe (evitan mojibake sin
* depender del codepage declarado en el RTF)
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
use "/Users/jeron/Documents/TESIS/TESIS.GITHUB/Variables limpias/Datos/DRIL_v3_merged_RILE_2.dta", clear

merge 1:1 provincia using "`eseade_subind'"
tab _merge
list provincia if _merge != 3
drop _merge

cap confirm variable itpp_2023
if _rc {
    di as error "itpp_2023 no esta en DRIL_v3_merged_RILE_2.dta -- revisar el merge con CIPPEC DT245 antes de correr esta tabla."
    exit 198
}

label variable n_min          "N_min"
label variable ln_vab_pc_2024 "Ln VAB per capita 2024"

*---------------------------------------------------------
* PROGRAMA AUXILIAR: corre Y = n_min + ln_vab_pc_2024, robust
*   y escribe una fila de la tabla en formato TROE (label,
*   coef/SE de n_min, coef/SE de VAB, coef/SE de constante,
*   R2). El N no se escribe en la tabla (va como nota al pie),
*   pero se chequea internamente contra 24.
*---------------------------------------------------------
cap program drop trow
program define trow
    args yvar ylabel

    quietly reg `yvar' n_min ln_vab_pc_2024, robust

    local b_n  = _b[n_min]
    local se_n = _se[n_min]
    local b_v  = _b[ln_vab_pc_2024]
    local se_v = _se[ln_vab_pc_2024]
    local b_c  = _b[_cons]
    local se_c = _se[_cons]
    local r2   = e(r2)
    local nobs = e(N)
    local df   = e(df_r)

    if `nobs' != 24 {
        di as error "ADVERTENCIA: `yvar' tiene N=`nobs' (distinto de 24) -- revisar valores faltantes antes de usar esta fila en la tesis."
    }

    local p_n = 2*ttail(`df', abs(`b_n'/`se_n'))
    local p_v = 2*ttail(`df', abs(`b_v'/`se_v'))
    local p_c = 2*ttail(`df', abs(`b_c'/`se_c'))

    local sig_n ""
    if `p_n' < 0.01      local sig_n "{\super a}"
    else if `p_n' < 0.05 local sig_n "{\super b}"
    else if `p_n' < 0.10 local sig_n "{\super c}"

    local sig_v ""
    if `p_v' < 0.01      local sig_v "{\super a}"
    else if `p_v' < 0.05 local sig_v "{\super b}"
    else if `p_v' < 0.10 local sig_v "{\super c}"

    local sig_c ""
    if `p_c' < 0.01      local sig_c "{\super a}"
    else if `p_c' < 0.05 local sig_c "{\super b}"
    else if `p_c' < 0.10 local sig_c "{\super c}"

    local b_n_s  = string(`b_n',  "%9.4f")
    local se_n_s = string(`se_n', "%9.4f")
    local b_v_s  = string(`b_v',  "%9.4f")
    local se_v_s = string(`se_v', "%9.4f")
    local b_c_s  = string(`b_c',  "%9.4f")
    local se_c_s = string(`se_c', "%9.4f")
    local r2_s   = string(`r2',   "%9.4f")

    file write tbl "\trowd\trgaph80\cellx3400\cellx5000\cellx6600\cellx8200\cellx9000" _n
    file write tbl "\intbl `ylabel'\cell `b_n_s'`sig_n'\line (`se_n_s')\cell `b_v_s'`sig_v'\line (`se_v_s')\cell `b_c_s'`sig_c'\line (`se_c_s')\cell `r2_s'\cell" _n
    file write tbl "\row" _n

    di as text "`ylabel': N_min b=`b_n_s' (`se_n_s') `sig_n'  |  VAB b=`b_v_s' (`se_v_s') `sig_v'  |  R2=`r2_s'  N=`nobs'"
end

*---------------------------------------------------------
* ARMADO DE LA TABLA RTF (formato TROE Tabla IV)
*---------------------------------------------------------
file open tbl using "TablaX_v2_TROEformato_Subindicadores_ITPP.tex", write replace

file write tbl "{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\froman Times New Roman;}}\fs20" _n
file write tbl "\qc\b N_min y Ln VAB per `aa'pita sobre sub-indicadores ESEADE e ITPP\b0\par\par" _n
file write tbl "\ql" _n

file write tbl "\trowd\trgaph80\cellx3400\cellx5000\cellx6600\cellx8200\cellx9000" _n
file write tbl "\intbl\b Variable dependiente\cell N_min\cell Ln VAB pc 2024\cell Constante\cell R2\cell\b0" _n
file write tbl "\row" _n

trow salario_privado_idx      "Salario Privado"
trow trabajadores_activos_idx "Trabajadores Activos"
trow mortalidad_infantil_idx  "Mortalidad Infantil"
trow esperanza_vida_idx       "Esperanza de Vida"
trow cobertura_salud_idx      "Cobertura de Salud"
trow itpp_2023                "ITPP 2023"

file write tbl "\pard\par" _n
file write tbl "\fs16 Notas: cada fila es una regresi`oo'n independiente Y = N_min + Ln VAB per `aa'pita 2024, con errores est`aa'ndar robustos entre par`ee'ntesis debajo de cada coeficiente, replicando el formato de la Tabla IV de Djankov et al. (2002): variable dependiente en fila, N_min y el control conjunto en columnas de la misma especificaci`oo'n (no hay columna \u8220?sola\u8221? sin VAB).\par" _n
file write tbl "a = significativo al 1%, b = al 5%, c = al 10%.\par" _n
file write tbl "Salario Privado, Trabajadores Activos, Mortalidad Infantil, Esperanza de Vida y Cobertura de Salud son sub-indicadores desagregados del ICP (ESEADE, Informe Provincial 2025), en escala de `ii'ndice 0-10 (normalizaci`oo'n min-max entre las 24 provincias; 10 = mejor desempe`nn'o relativo), no en unidades originales. En Mortalidad Infantil el `ii'ndice ya est`aa' invertido: un valor mayor implica menor mortalidad relativa (mejor resultado), no una tasa de mortalidad m`aa's alta.\par" _n
file write tbl "ITPP 2023 (CIPPEC DT245) se incluye como variable de robustez institucional. No debe interpretarse como proxy de Autonom`ii'a Financiera del ICP por la circularidad ya documentada entre ambos `ii'ndices (ITPP compone ~40% del Pilar 2).\par" _n
file write tbl "N=24 en todas las especificaciones (verificado internamente fila por fila; ver el log de Stata si alguna dio distinto de 24).\par" _n
file write tbl "}" _n

file close tbl

di "Tabla exportada a: TablaX_v2_TROEformato_Subindicadores_ITPP.tex"

*=========================================================
* FIN
*=========================================================
