# DRIL v3.2 — Codebook para conteo de N_min

## Objeto de medición

Número de procedimientos administrativos discretos necesarios para constituir una **Sociedad de Responsabilidad Limitada (SRL)** en cada jurisdicción argentina, desde el inicio del trámite hasta la obtención del CUIT y el alta en Ingresos Brutos.

---

## Sociedad de referencia

SRL con **2 socios y 1 gerente que es uno de los socios** (mínimo legal LGS, art. 94 inc. 8). El gerente-socio queda cubierto por los certificados exigidos para socios — no se duplican pasos por rol.

---

## Definición de paso (criterio de inclusión)

Se cuenta un paso si y solo si cumple **las tres condiciones**:

1. **Interacción discreta**: requiere una acción documentable del solicitante (presentación, pago, certificación, solicitud, obtención de un documento).
2. **Obligatorio en el camino crítico**: sin completarlo no se puede avanzar al siguiente paso.
3. **Ante un organismo o sistema distinto**, o ante el mismo organismo pero en un momento separado del resto.

---

## Criterios específicos

### CUIT y alta en IIBB
Siempre **2 pasos separados** en todas las provincias. Son interacciones con dos sistemas distintos: ARCA/AFIP (organismo nacional) y la agencia de recaudación provincial. No importa si el instructivo los presenta agrupados.

### DDJJ inhabilidades + PEP + Beneficiario Final
Siempre **1 paso unificado** en todas las provincias. Son tres obligaciones legales distintas (art. 264 LGS; Res. UIF 134/2018; Res. UIF 112/2021) pero se presentan en un único acto ante el organismo. Si el instructivo las lista por separado, igualmente se cuenta como 1.

### Certificación de firmas ante escribano
Siempre **1 paso presencial**. No se duplica aunque el instrumento tenga múltiples firmantes.

### Publicación del edicto
**1 paso** en todas las provincias, salvo en Santiago del Estero donde la Ley 5533 exige publicación adicional en diario local privado (= **2 pasos**: BO provincial + diario local).

### Acreditación de capital
**1 paso**. Se clasifica como:
- **Digital**: si el instructivo especifica explícitamente transferencia, CBU o plataforma online.
- **Presencial**: si el instructivo dice "ventanilla" o no especifica el canal (**criterio conservador A**).

### Rubricación de libros
**1 paso** cuando figura en el instructivo. Digital confirmado en: CABA, Buenos Aires, Córdoba, Santa Fe y Mendoza. Presencial en el resto.

### Patrocinio letrado
Cuenta como **1 paso** cuando es obligatorio y requiere gestión discreta ante un profesional externo antes de la presentación del expediente (caso: Santiago del Estero).

### Control de legalidad por el juez
**NO cuenta**. Es una acción del organismo, no del solicitante.

### Formularios propios del organismo
Cuentan como **1 paso autónomo** si son formularios específicos del organismo sin equivalente en la normativa nacional y se presentan como requisito separado del expediente (ejemplos: F1 del Registro Público de Neuquén; Formulario N°24 de la Dirección de Personas Jurídicas de Tucumán).

### Visado previo del edicto
Cuenta como **1 paso** cuando el organismo debe aprobar el borrador del edicto antes de su publicación (casos confirmados: La Pampa, Río Negro).

### Garantía para gerentes
Cuenta como **1 paso** cuando es obligatoria en el camino crítico y requiere gestión ante un tercero externo (caso: Río Negro — 10% del capital en bonos/títulos/fianzas).

### Sellado del instrumento ante Rentas
Cuenta como **1 paso separado** cuando el instrumento debe ser intervenido por la agencia de recaudación provincial antes de la presentación ante el organismo registral (casos: Chaco, La Pampa, Misiones, Tucumán).

---

## Qué NO cuenta

- Esperas pasivas dentro del mismo organismo
- El tiempo de resolución del organismo (plazo legal de inscripción)
- Requisitos de contenido del instrumento (art. 11 LGS)
- Pasos opcionales o recomendados pero no obligatorios
- La acción interna del escribano dentro del paso de certificación de firmas
- El control de legalidad del juez o del organismo registral

---

## Pasos terminales — siempre presentes en todas las provincias

Todo proceso termina con estos 3 pasos, que se cuentan siempre individualmente:

| # | Paso | Organismo | Canal |
|---|------|-----------|-------|
| N−2 | Publicar edicto Art. 10 LGS | Boletín Oficial provincial | Según provincia |
| N−1 | Obtener CUIT | ARCA/AFIP | Digital (portal ARCA) |
| N | Alta en Ingresos Brutos | Agencia de recaudación provincial | Según provincia |

---

## Fuentes a consultar (en orden de prioridad)

1. Portal oficial del organismo registral provincial (dominio gov.ar)
2. Resoluciones y disposiciones vigentes del organismo registral
3. Boletín Oficial provincial (para confirmar edictos y leyes impositivas)
4. Leyes provinciales aplicables
5. Normativa nacional transversal: LGS N°19.550; Res. UIF 134/2018 (PEP); Res. UIF 112/2021 (Beneficiario Final)

---

## Clasificación de proveniencia (V/A/G)

| Código | Significado |
|--------|-------------|
| **V** | *Verified* — fuente primaria oficial accedida directamente |
| **A** | *Attributed* — norma identificada pero no accedida directamente; inferida de fuente secundaria confiable |
| **G** | *Gap* — sin fuente verificable; inferido por analogía con la normativa nacional o jurisdicciones comparables |

Cada paso del instructivo debe llevar su clasificación de proveniencia. Si la mayoría de los pasos de una jurisdicción son G, el N_min debe marcarse como de baja confiabilidad en la tabla resumen.

---

## Clasificación digital / presencial

| Código | Criterio |
|--------|----------|
| **D** | El paso se ejecuta completamente online, por transferencia/VEP/email o plataforma, sin presencia física del solicitante |
| **P** | El paso requiere presencia física del solicitante o un representante ante un organismo o institución |

**Regla de oro**: en caso de duda, clasificar como **P** (criterio conservador). Solo se clasifica como D si hay evidencia explícita en el instructivo o la normativa.

---

## Formato de reporte por provincia

Para cada jurisdicción reportar:

```
Provincia: [nombre]
Organismo competente: [nombre y dependencia]
N_min: [número]
Registro judicial: [Sí / No]

Pasos:
1. [D/P] Descripción del paso — Fuente (V/A/G)
2. [D/P] ...
...

Notas metodológicas: [observaciones sobre la fuente, gaps, casos especiales]
```

---

## Instrucción para uso con LLM

> "Usando este codebook, relevá el procedimiento de constitución de una SRL en [provincia] y contá el N_min según los criterios definidos. Para cada paso indicá: número, clasificación digital (D) o presencial (P), descripción del paso, y fuente con su proveniencia (V/A/G). Al finalizar, indicá el N_min total y cualquier nota metodológica relevante."

---

*DRIL v3.2 · Dataset de Regulación de Ingreso de La Argentina · UdeSA · Septiembre 2026*
