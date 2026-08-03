*=========================================================
* Variables de densidad empresarial por aglomerado
* Fuente: Registro Nacional de Sociedades 2026 (ARCA)
*         Censo Nacional de Población 2022 (INDEC)
* Tesis: Extensión subnacional de Djankov et al. (2002)
*=========================================================

*---------------------------------------------------------
* PASO 1: POBLACIÓN POR AGLOMERADO — CENSO 2022
*---------------------------------------------------------
* Fuente: INDEC, Censo Nacional de Población, Hogares y
* Viviendas 2022. Resultados provisionales.
* URL: indec.gob.ar/ftp/cuadros/poblacion/
*      cnphv2022_resultados_provisionales.xlsx
*
* Metodología: cada aglomerado EPH se construye sumando la
* población de los departamentos/partidos que lo componen
* según la definición geográfica de INDEC. Los datos
* departamentales surgen de los Cuadros 1.2 a 1.24 del
* archivo de resultados provisionales del Censo 2022.
*
* Ejemplos de agregación:
* - Aglom. 2 (Gran La Plata): La Plata(571.403) +
*   Berisso(101.263) + Ensenada(56.056) = 728.722
* - Aglom. 10 (Gran Mendoza): Capital(122.840) + Godoy
*   Cruz(195.183) + Guaymallén(321.371) + Las Heras(228.525)
*   + Luján de Cuyo(172.109) + Maipú(214.412) = 1.254.440
* - Aglom. 33 (Partidos del GBA): dato directo del Censo
*   para los 24 partidos del GBA = 10.865.182
*
* ADVERTENCIAS:
* - Aglom. 38 (San Nicolás-Villa Constitución): estimación
*   aproximada (170.000). Partidos San Nicolás + Ramallo
*   no desagregados en fuente primaria. Documentar en tesis.
* - Aglom. 93 (Viedma-Carmen de Patagones): estimación
*   aproximada (105.273). Combina Adolfo Alsina (Río Negro)
*   + estimación partido Patagones (Buenos Aires). Documentar.
* - Gap temporal: población 2022 vs. firmas 2026. La
*   población argentina crece ~1% anual — impacto menor
*   en el denominador. Documentar como limitación.
*---------------------------------------------------------
clear
input aglomerado long poblacion
2    728722
3    405597
4    1539946
5    573448
6    391962
7    393612
8    423380
9    219235
10   1254440
12   432192
13   1565112
14   199634
15   271112
17   481462
18   498946
19   381022
20   135511
22   188489
23   627107
25   212225
26   260295
27   515423
29   980311
30   138860
31   180632
32   3120612
33   10865182
34   685249
36   292293
38   170000
91   148019
93   105273
end

save "C:\Users\jeron\TESIS\OUTCOME\poblacion_aglomerados_censo2022.dta", replace

*---------------------------------------------------------
* PASO 2: REGISTRO NACIONAL DE SOCIEDADES 2026
*---------------------------------------------------------

import delimited "C:\Users\jeron\TESIS\registro-nacional-sociedades-20260519.csv", ///
    delimiter(",") encoding(utf8) clear

*---------------------------------------------------------
* DEDUPLICACIÓN POR CUIT
* El archivo tiene una fila por actividad — se conserva
* solo la primera aparición de cada CUIT.
*---------------------------------------------------------
bysort cuit: keep if _n == 1

*---------------------------------------------------------
* VARIABLES DE DENSIDAD EMPRESARIAL
*---------------------------------------------------------
gen srl    = (tipo_societario == "SOCIEDAD DE RESPONSABILIDAD LIMITADA")
gen srl_sa = (tipo_societario == "SOCIEDAD DE RESPONSABILIDAD LIMITADA" | ///
              tipo_societario == "SOCIEDAD ANONIMA" | ///
              tipo_societario == "SOCIEDAD ANONIMA UNIPERSONAL")

*---------------------------------------------------------
* MAPEO LOCALIDAD → AGLOMERADO
*
* Se usa dom_fiscal_localidad en lugar de dom_fiscal_provincia
* para poder distinguir aglomerados secundarios (Mar del Plata,
* Rosario, Bahía Blanca, etc.) dentro de la misma provincia.
*
* Supuesto: el campo localidad tiene variantes del mismo nombre
* (ej. "ROSARIO NORTE", "ROSARIO SUD", "ROSARIO") — se agrupan
* todas las variantes que contengan el nombre clave con strpos().
*
* Supuesto: se usa dom_fiscal_localidad como proxy de ubicación.
* Una firma puede tener domicilio fiscal en una ciudad y operar
* en otra. Sesgo esperado: subestimación en ciudades secundarias,
* sobreestimación en CABA. Documentar en tesis.
*
* Supuesto: firmas sin localidad identificada (32.128 missings
* en dom_fiscal_provincia, similar en localidad) quedan excluidas
* del conteo. Representan ~1% del total. Documentar en tesis.
*---------------------------------------------------------

gen localidad = upper(strtrim(dom_fiscal_localidad))
gen aglomerado = .

* 2 — Gran La Plata
replace aglomerado = 2  if strpos(localidad, "LA PLATA") > 0 | ///
                           strpos(localidad, "BERISSO") > 0 | ///
                           strpos(localidad, "ENSENADA") > 0

* 3 — Bahía Blanca-Cerri
replace aglomerado = 3  if strpos(localidad, "BAHIA BLANCA") > 0 | ///
                           strpos(localidad, "PUNTA ALTA") > 0

* 4 — Gran Rosario
replace aglomerado = 4  if strpos(localidad, "ROSARIO") > 0 | ///
                           strpos(localidad, "VILLA GOBERNADOR GALVEZ") > 0

* 5 — Gran Santa Fe
replace aglomerado = 5  if strpos(localidad, "SANTA FE") > 0 | ///
                           strpos(localidad, "SANTO TOME") > 0

* 6 — Gran Paraná
replace aglomerado = 6  if strpos(localidad, "PARANA") > 0

* 7 — Posadas
replace aglomerado = 7  if strpos(localidad, "POSADAS") > 0

* 8 — Gran Resistencia
replace aglomerado = 8  if strpos(localidad, "RESISTENCIA") > 0 | ///
                           strpos(localidad, "BARRANQUERAS") > 0 | ///
                           strpos(localidad, "FONTANA") > 0

* 9 — Comodoro Rivadavia-Rada Tilly
replace aglomerado = 9  if strpos(localidad, "COMODORO RIVADAVIA") > 0 | ///
                           strpos(localidad, "RADA TILLY") > 0

* 10 — Gran Mendoza
replace aglomerado = 10 if strpos(localidad, "MENDOZA") > 0 | ///
                           strpos(localidad, "GODOY CRUZ") > 0 | ///
                           strpos(localidad, "GUAYMALLEN") > 0 | ///
                           strpos(localidad, "LAS HERAS") > 0 | ///
                           strpos(localidad, "LUJAN DE CUYO") > 0 | ///
                           strpos(localidad, "MAIPU") > 0

* 12 — Corrientes
replace aglomerado = 12 if strpos(localidad, "CORRIENTES") > 0

* 13 — Gran Córdoba
replace aglomerado = 13 if strpos(localidad, "CORDOBA") > 0 | ///
                           strpos(localidad, "CIUDAD DE CORDOBA") > 0 | ///
                           strpos(localidad, "BARRIO CENTRO") > 0 | ///
                           strpos(localidad, "BARRIO NUEVA CORDOBA") > 0

* 14 — Concordia
replace aglomerado = 14 if strpos(localidad, "CONCORDIA") > 0

* 15 — Formosa
replace aglomerado = 15 if strpos(localidad, "FORMOSA") > 0

* 17 — Neuquén-Plottier
replace aglomerado = 17 if strpos(localidad, "NEUQUEN") > 0 | ///
                           strpos(localidad, "NEUQUÉN") > 0 | ///
                           strpos(localidad, "PLOTTIER") > 0 | ///
                           strpos(localidad, "CIPOLLETTI") > 0

* 18 — Santiago del Estero-La Banda
replace aglomerado = 18 if strpos(localidad, "SANTIAGO DEL ESTERO") > 0 | ///
                           strpos(localidad, "LA BANDA") > 0

* 19 — Jujuy-Palpalá
replace aglomerado = 19 if strpos(localidad, "JUJUY") > 0 | ///
                           strpos(localidad, "SAN SALVADOR DE JUJUY") > 0 | ///
                           strpos(localidad, "PALPALA") > 0

* 20 — Río Gallegos
replace aglomerado = 20 if strpos(localidad, "RIO GALLEGOS") > 0

* 22 — Gran Catamarca
replace aglomerado = 22 if strpos(localidad, "CATAMARCA") > 0 | ///
                           strpos(localidad, "SAN FERNANDO DEL VALLE") > 0

* 23 — Gran Salta
replace aglomerado = 23 if strpos(localidad, "SALTA") > 0

* 25 — La Rioja
replace aglomerado = 25 if strpos(localidad, "LA RIOJA") > 0

* 26 — Gran San Luis
replace aglomerado = 26 if strpos(localidad, "SAN LUIS") > 0

* 27 — Gran San Juan
* Supuesto: se elimina RIVADAVIA porque "COMODORO RIVADAVIA" contiene ese string
* causando conflicto con aglomerado 9. Se usa CHIMBAS y SANTA LUCIA como alternativas.
replace aglomerado = 27 if strpos(localidad, "SAN JUAN") > 0 | ///
                           strpos(localidad, "SANTA LUCIA") > 0 | ///
                           strpos(localidad, "CHIMBAS") > 0

* 29 — Gran Tucumán-Tafí Viejo
replace aglomerado = 29 if strpos(localidad, "TUCUMAN") > 0 | ///
                           strpos(localidad, "SAN MIGUEL DE TUCUMAN") > 0 | ///
                           strpos(localidad, "TAFI VIEJO") > 0 | ///
                           strpos(localidad, "YERBA BUENA") > 0

* 30 — Santa Rosa-Toay
replace aglomerado = 30 if strpos(localidad, "SANTA ROSA") > 0 | ///
                           strpos(localidad, "TOAY") > 0

* 31 — Ushuaia-Río Grande
replace aglomerado = 31 if strpos(localidad, "USHUAIA") > 0 | ///
                           strpos(localidad, "RIO GRANDE") > 0

* 32 — CABA
replace aglomerado = 32 if strpos(localidad, "CAPITAL FEDERAL") > 0 | ///
                           strpos(localidad, "CIUDAD AUTONOMA") > 0 | ///
                           localidad == "CABA"

* 33 — Partidos del GBA
replace aglomerado = 33 if strpos(localidad, "LANUS") > 0 | ///
                           strpos(localidad, "QUILMES") > 0 | ///
                           strpos(localidad, "AVELLANEDA") > 0 | ///
                           strpos(localidad, "LOMAS DE ZAMORA") > 0 | ///
                           strpos(localidad, "MORON") > 0 | ///
                           strpos(localidad, "MORENO") > 0 | ///
                           strpos(localidad, "SAN MARTIN") > 0 | ///
                           strpos(localidad, "ITUZAINGO") > 0 | ///
                           strpos(localidad, "HURLINGHAM") > 0 | ///
                           strpos(localidad, "TRES DE FEBRERO") > 0 | ///
                           strpos(localidad, "EZEIZA") > 0 | ///
                           strpos(localidad, "FLORENCIO VARELA") > 0 | ///
                           strpos(localidad, "BERAZATEGUI") > 0 | ///
                           strpos(localidad, "LA MATANZA") > 0 | ///
                           strpos(localidad, "MERLO") > 0 | ///
                           strpos(localidad, "JOSE C PAZ") > 0 | ///
                           strpos(localidad, "SAN MIGUEL") > 0 | ///
                           strpos(localidad, "MALVINAS ARGENTINAS") > 0 | ///
                           strpos(localidad, "TIGRE") > 0 | ///
                           strpos(localidad, "SAN FERNANDO") > 0 | ///
                           strpos(localidad, "SAN ISIDRO") > 0 | ///
                           strpos(localidad, "VICENTE LOPEZ") > 0 | ///
                           strpos(localidad, "ALMIRANTE BROWN") > 0 | ///
                           strpos(localidad, "RAMOS MEJIA") > 0 | ///
                           strpos(localidad, "BERNAL") > 0 | ///
                           strpos(localidad, "LLAVALLOL") > 0 | ///
                           strpos(localidad, "MARTINEZ") > 0 | ///
                           strpos(localidad, "OLIVOS") > 0 | ///
                           strpos(localidad, "MUNRO") > 0 | ///
                           strpos(localidad, "CASEROS") > 0 | ///
                           strpos(localidad, "SAN JUSTO") > 0

* 22 — Gran Catamarca (despues del 33 para evitar conflicto)
* Supuesto: "SAN FERNANDO DEL VALLE DE CATAMARCA" contiene "SAN FERNANDO" que es
* tambien un partido del GBA. Al poner este replace despues del 33, el 22 sobreescribe.
replace aglomerado = 22 if strpos(localidad, "CATAMARCA") > 0 | ///
                           strpos(localidad, "SAN FERNANDO DEL VALLE") > 0 | ///
                           strpos(localidad, "S.F.V.CATAMARCA") > 0

* 29 — Gran Tucuman-Tafi Viejo (despues del 33 para evitar conflicto)
* Supuesto: "SAN MIGUEL DE TUCUMAN" contiene "SAN MIGUEL" que es tambien un partido del GBA.
* Al poner este replace despues del 33, el 29 sobreescribe correctamente.
replace aglomerado = 29 if strpos(localidad, "TUCUMAN") > 0 | ///
                           strpos(localidad, "SAN MIGUEL DE TUCUMAN") > 0 | ///
                           strpos(localidad, "S.M. DE TUCUMAN") > 0 | ///
                           strpos(localidad, "TAFI VIEJO") > 0 | ///
                           strpos(localidad, "YERBA BUENA") > 0

* 34 — Mar del Plata
replace aglomerado = 34 if strpos(localidad, "MAR DEL PLATA") > 0

* 36 — Río Cuarto
replace aglomerado = 36 if strpos(localidad, "RIO CUARTO") > 0

* 38 — San Nicolás-Villa Constitución
replace aglomerado = 38 if strpos(localidad, "SAN NICOLAS") > 0 | ///
                           strpos(localidad, "VILLA CONSTITUCION") > 0

* 91 — Rawson-Trelew
replace aglomerado = 91 if strpos(localidad, "RAWSON") > 0 | ///
                           strpos(localidad, "TRELEW") > 0

* 93 — Viedma-Carmen de Patagones
replace aglomerado = 93 if strpos(localidad, "VIEDMA") > 0 | ///
                           strpos(localidad, "CARMEN DE PATAGONES") > 0

* Verificar cobertura
tab aglomerado if aglomerado == .
di "Firmas sin aglomerado asignado: " _N - r(N)

*---------------------------------------------------------
* COLAPSAR: CONTAR FIRMAS POR AGLOMERADO
*---------------------------------------------------------
collapse (sum) n_srl = srl (sum) n_srl_sa = srl_sa, by(aglomerado)
drop if aglomerado == .

*---------------------------------------------------------
* MERGE CON POBLACIÓN
*---------------------------------------------------------
merge 1:1 aglomerado using "C:\Users\jeron\TESIS\OUTCOME\poblacion_aglomerados_censo2022.dta"
drop if _merge != 3
drop _merge

*---------------------------------------------------------
* CALCULAR DENSIDAD PER CÁPITA (por 1.000 habitantes)
*---------------------------------------------------------
gen firmas_srl_pc    = (n_srl    / poblacion) * 1000
gen firmas_srl_sa_pc = (n_srl_sa / poblacion) * 1000

label variable firmas_srl_pc    "SRL por cada 1.000 hab. (Censo 2022)"
label variable firmas_srl_sa_pc "SRL+SA+SAU por cada 1.000 hab. (Censo 2022)"

*---------------------------------------------------------
* TABLA DE RESULTADOS
*---------------------------------------------------------
sort firmas_srl_pc
list aglomerado firmas_srl_pc firmas_srl_sa_pc, sep(0) noobs

*---------------------------------------------------------
* MERGE FINAL CON OUTCOMES EPH
*---------------------------------------------------------
merge 1:1 aglomerado using "C:\Users\jeron\TESIS\OUTCOME\outcomes_aglomerados_4T2025.dta"
drop _merge

*---------------------------------------------------------
* EXPORTAR BASE FINAL
*---------------------------------------------------------
save "C:\Users\jeron\TESIS\OUTCOME\outcomes_completos.dta", replace
export excel aglomerado tasa_informal_empleo tasa_informal_sector ///
    tasa_empleador tasa_firma_chica firmas_srl_pc firmas_srl_sa_pc ///
    using "C:\Users\jeron\TESIS\OUTCOME\outcomes_completos.xlsx", firstrow(variables) replace

*=========================================================
* FIN
*=========================================================
