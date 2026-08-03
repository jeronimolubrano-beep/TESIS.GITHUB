*=========================================================
* Variables de outcome por aglomerado - EPH 4T2025
* Fuente: INDEC, Encuesta Permanente de Hogares
* Tesis: Extensión subnacional de Djankov et al. (2002)
*=========================================================

import delimited "C:\Users\jeron\TESIS\EPH_usu_4_Trim_2025_txt\usu_individual_T425.txt", delimiter(";") encoding(latin1) clear

*---------------------------------------------------------
* VERIFICACIÓN RÁPIDA
*---------------------------------------------------------
codebook empleo sector estado aglomerado pondera cat_ocup pp04c
tab empleo if estado == 1
tab sector if estado == 1
tab cat_ocup if estado == 1
tab pp04c if estado == 1

*---------------------------------------------------------
* RESTRICCIÓN DE MUESTRA
* Solo ocupados (estado==1). Las variables empleo, sector,
* cat_ocup y pp04c solo tienen sentido para ocupados.
*---------------------------------------------------------
keep if estado == 1

*---------------------------------------------------------
* 1. VARIABLE: INFORMALIDAD DEL TRABAJADOR
*
* Definición: empleo==2 indica que el trabajador no tiene
* descuento jubilatorio ni cobertura social — empleo informal.
* Mide informalidad desde el lado del individuo.
*
* Supuesto: se excluyen los ns/nr (empleo==9). Representan
* solo el 0.05% de los ocupados — impacto negligible.
*---------------------------------------------------------
gen informal_empleo = (empleo == 2) if empleo != 9
label variable informal_empleo "Trabajador informal (empleo==2)"

*---------------------------------------------------------
* 2. VARIABLE: INFORMALIDAD DEL SECTOR
*
* Definición: sector==2 indica que el establecimiento opera
* en el sector informal; sector==3 son hogares (empleo
* doméstico). Mide informalidad desde el lado de la empresa.
*
* Supuesto: se incluye sector==3 (empleo doméstico) en la
* medida de informalidad. Representa el 6.87% de los ocupados.
* Decisión pendiente con el mentor: el empleo doméstico no
* registrado es informalidad laboral, pero no es equivalente
* a una empresa informal en el sentido de Djankov.
*
* Supuesto: se excluyen los ns/nr (sector==9). Representan
* el 3.81% de los ocupados — no negligible, documentar en tesis.
*---------------------------------------------------------
gen informal_sector = (sector == 2 | sector == 3) if sector != 9
label variable informal_sector "Empresa informal o de hogares (sector==2 o 3)"

*---------------------------------------------------------
* 3. VARIABLE: DENSIDAD DE EMPLEADORES
** ADVERTENCIA: tasa_empleador no mide densidad empresarial — cat_ocup==1 incluye a cualquier persona con empleados a cargo (gerentes, supervisores), no solo dueños de empresa. Reemplazar con firmas registradas per cápita de padrón AFIP.

* Definición: proporción de patrones (cat_ocup==1) sobre
* total de ocupados por aglomerado.
* Proxy de densidad empresarial formal — equivalente
* subnacional de "product market competition" en Djankov
* Table IV. La lógica: más patrones implica más empresas
* formales constituidas, mayor competencia en el mercado.
*
* Supuesto: se usa cat_ocup==1 (patrón) y no cat_ocup==2
* (cuenta propia) porque el patrón tiene al menos un empleado
* a cargo — más cercano al perfil de la SRL que se costea
* con DRIL. El cuenta propia puede operar sin constituir
* una empresa formal.
*---------------------------------------------------------
gen empleador = (cat_ocup == 1)
label variable empleador "Patrón (cat_ocup==1)"

*---------------------------------------------------------
* 4. VARIABLE: PROPORCIÓN EN FIRMA CHICA
*
* Definición: proporción de ocupados en establecimientos
* de hasta 5 personas (pp04c entre 1 y 5).
* Proxy de estructura de firmas — aglomerados con más
* firmas chicas tienden a tener menor formalización.
*
* Supuesto: se excluye pp04c==0 (sin establecimiento físico
* — cuenta propia ambulante, empleado doméstico sin local).
* No corresponde al perfil de empresa que se costea en DRIL.
* Representa el 6.81% de los ocupados.
*
* Supuesto: se excluye pp04c==99 (ns/nr). Representa el
* 13.68% de los ocupados — no negligible, documentar en tesis.
*
* Supuesto: pp04c 1-5 = firmas de hasta 5 personas (chicas);
* pp04c 6-12 = firmas de 6 o más personas (grandes).
* El corte en 5 sigue la convención de INDEC (pp04c99).
*---------------------------------------------------------
gen firma_chica = (pp04c >= 1 & pp04c <= 5) if pp04c != 0 & pp04c != 99
label variable firma_chica "Ocupado en firma de hasta 5 personas (pp04c 1-5)"

* si la regulación es costosa, los empresarios evitan registrarse y operan como firmas pequeñas informales. Entonces esperás que aglomerados con más carga regulatoria tengan mayor proporción de firmas chicas — eso es lo que querés testear en la regresión.

*---------------------------------------------------------
* CÁLCULO POR AGLOMERADO
*---------------------------------------------------------
collapse ///
    (mean) tasa_informal_empleo = informal_empleo ///
    (mean) tasa_informal_sector = informal_sector ///
    (mean) tasa_empleador       = empleador       ///
    (mean) tasa_firma_chica     = firma_chica     ///
    [pw=pondera], by(aglomerado)

replace tasa_informal_empleo = tasa_informal_empleo * 100
replace tasa_informal_sector = tasa_informal_sector * 100
replace tasa_empleador       = tasa_empleador       * 100
replace tasa_firma_chica     = tasa_firma_chica     * 100

*---------------------------------------------------------
* ETIQUETAS DE AGLOMERADO
* Códigos según diseño de registro INDEC (nov. 2025)
*---------------------------------------------------------
label define aglom ///
    2  "Gran La Plata" ///
    3  "Bahía Blanca-Cerri" ///
    4  "Gran Rosario" ///
    5  "Gran Santa Fe" ///
    6  "Gran Paraná" ///
    7  "Posadas" ///
    8  "Gran Resistencia" ///
    9  "Comodoro Rivadavia-Rada Tilly" ///
    10 "Gran Mendoza" ///
    12 "Corrientes" ///
    13 "Gran Córdoba" ///
    14 "Concordia" ///
    15 "Formosa" ///
    17 "Neuquén-Plottier" ///
    18 "Santiago del Estero-La Banda" ///
    19 "Jujuy-Palpalá" ///
    20 "Río Gallegos" ///
    22 "Gran Catamarca" ///
    23 "Gran Salta" ///
    25 "La Rioja" ///
    26 "Gran San Luis" ///
    27 "Gran San Juan" ///
    29 "Gran Tucumán-Tafí Viejo" ///
    30 "Santa Rosa-Toay" ///
    31 "Ushuaia-Río Grande" ///
    32 "Ciudad Autónoma de Buenos Aires" ///
    33 "Partidos del GBA" ///
    34 "Mar del Plata" ///
    36 "Río Cuarto" ///
    38 "San Nicolás-Villa Constitución" ///
    91 "Rawson-Trelew" ///
    93 "Viedma-Carmen de Patagones"

label values aglomerado aglom

*---------------------------------------------------------
* TABLA DE RESULTADOS
*---------------------------------------------------------
sort tasa_informal_empleo
list aglomerado tasa_informal_empleo tasa_informal_sector tasa_empleador tasa_firma_chica, sep(0) noobs

*---------------------------------------------------------
* EXPORTAR
*---------------------------------------------------------
export delimited "C:\Users\jeron\TESIS\outcomes_aglomerados_4T2025.csv", replace
save "C:\Users\jeron\TESIS\outcomes_aglomerados_4T2025.dta", replace
export excel aglomerado tasa_informal_empleo tasa_informal_sector tasa_empleador tasa_firma_chica ///
    using "C:\Users\jeron\TESIS\outcomes_aglomerados_4T2025.xlsx", firstrow(variables) replace

*=========================================================
* FIN
*=========================================================
