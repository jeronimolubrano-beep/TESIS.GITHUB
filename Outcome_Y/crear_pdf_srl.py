#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Genera un PDF profesional: Guía para constituir una SRL comercial en CABA (2 socios)
"""

from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm, mm
from reportlab.lib.colors import HexColor
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
    PageBreak, HRFlowable, KeepTogether
)
from reportlab.lib import colors
import os

OUTPUT_DIR = "/sessions/great-dreamy-archimedes/mnt/outputs"
OUTPUT_FILE = os.path.join(OUTPUT_DIR, "Guia_Constitucion_SRL_Buenos_Aires.pdf")

# Colors
PRIMARY = HexColor("#1a365d")
SECONDARY = HexColor("#2b6cb0")
ACCENT = HexColor("#3182ce")
LIGHT_BG = HexColor("#ebf4ff")
BORDER = HexColor("#bee3f8")
DARK_TEXT = HexColor("#1a202c")
GRAY_TEXT = HexColor("#4a5568")
SUCCESS = HexColor("#276749")
WARNING_BG = HexColor("#fefcbf")
WARNING_BORDER = HexColor("#d69e2e")
STEP_BG = HexColor("#f0fff4")
STEP_BORDER = HexColor("#68d391")
WHITE = colors.white

def build_styles():
    styles = getSampleStyleSheet()

    styles.add(ParagraphStyle(
        name='CoverTitle',
        fontName='Helvetica-Bold',
        fontSize=28,
        leading=34,
        textColor=PRIMARY,
        alignment=TA_CENTER,
        spaceAfter=12,
    ))
    styles.add(ParagraphStyle(
        name='CoverSubtitle',
        fontName='Helvetica',
        fontSize=14,
        leading=20,
        textColor=SECONDARY,
        alignment=TA_CENTER,
        spaceAfter=8,
    ))
    styles.add(ParagraphStyle(
        name='CoverDate',
        fontName='Helvetica-Oblique',
        fontSize=11,
        leading=14,
        textColor=GRAY_TEXT,
        alignment=TA_CENTER,
        spaceAfter=6,
    ))
    styles.add(ParagraphStyle(
        name='SectionTitle',
        fontName='Helvetica-Bold',
        fontSize=18,
        leading=24,
        textColor=PRIMARY,
        spaceBefore=20,
        spaceAfter=10,
    ))
    styles.add(ParagraphStyle(
        name='SubSection',
        fontName='Helvetica-Bold',
        fontSize=13,
        leading=18,
        textColor=SECONDARY,
        spaceBefore=14,
        spaceAfter=6,
    ))
    styles.add(ParagraphStyle(
        name='BodyText2',
        fontName='Helvetica',
        fontSize=10,
        leading=15,
        textColor=DARK_TEXT,
        alignment=TA_JUSTIFY,
        spaceAfter=6,
    ))
    styles.add(ParagraphStyle(
        name='BulletItem',
        fontName='Helvetica',
        fontSize=10,
        leading=15,
        textColor=DARK_TEXT,
        leftIndent=20,
        spaceAfter=4,
        bulletIndent=8,
    ))
    styles.add(ParagraphStyle(
        name='StepNumber',
        fontName='Helvetica-Bold',
        fontSize=11,
        leading=16,
        textColor=SUCCESS,
        spaceBefore=4,
        spaceAfter=2,
    ))
    styles.add(ParagraphStyle(
        name='StepText',
        fontName='Helvetica',
        fontSize=10,
        leading=15,
        textColor=DARK_TEXT,
        leftIndent=10,
        spaceAfter=6,
        alignment=TA_JUSTIFY,
    ))
    styles.add(ParagraphStyle(
        name='FooterStyle',
        fontName='Helvetica-Oblique',
        fontSize=8,
        leading=10,
        textColor=GRAY_TEXT,
        alignment=TA_CENTER,
    ))
    styles.add(ParagraphStyle(
        name='TableHeader',
        fontName='Helvetica-Bold',
        fontSize=10,
        leading=13,
        textColor=WHITE,
        alignment=TA_CENTER,
    ))
    styles.add(ParagraphStyle(
        name='TableCell',
        fontName='Helvetica',
        fontSize=9,
        leading=13,
        textColor=DARK_TEXT,
        alignment=TA_LEFT,
    ))
    styles.add(ParagraphStyle(
        name='TableCellCenter',
        fontName='Helvetica',
        fontSize=9,
        leading=13,
        textColor=DARK_TEXT,
        alignment=TA_CENTER,
    ))
    styles.add(ParagraphStyle(
        name='WarningText',
        fontName='Helvetica',
        fontSize=9,
        leading=13,
        textColor=HexColor("#744210"),
        alignment=TA_LEFT,
    ))
    styles.add(ParagraphStyle(
        name='TipText',
        fontName='Helvetica',
        fontSize=9,
        leading=13,
        textColor=SUCCESS,
        alignment=TA_LEFT,
    ))
    styles.add(ParagraphStyle(
        name='TOCItem',
        fontName='Helvetica',
        fontSize=11,
        leading=18,
        textColor=SECONDARY,
        leftIndent=10,
        spaceAfter=4,
    ))
    return styles


def add_header_footer(canvas_obj, doc):
    canvas_obj.saveState()
    # Header line
    canvas_obj.setStrokeColor(ACCENT)
    canvas_obj.setLineWidth(1.5)
    canvas_obj.line(2*cm, A4[1] - 1.5*cm, A4[0] - 2*cm, A4[1] - 1.5*cm)
    # Footer
    canvas_obj.setFont("Helvetica-Oblique", 8)
    canvas_obj.setFillColor(GRAY_TEXT)
    canvas_obj.drawCentredString(A4[0]/2, 1.2*cm,
        f"Guia de Constitucion de SRL en CABA  |  Mayo 2026  |  Pagina {doc.page}")
    canvas_obj.restoreState()


def make_warning_box(text, styles):
    t = Table(
        [[Paragraph(text, styles['WarningText'])]],
        colWidths=[15.5*cm]
    )
    t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), WARNING_BG),
        ('BOX', (0, 0), (-1, -1), 1, WARNING_BORDER),
        ('LEFTPADDING', (0, 0), (-1, -1), 10),
        ('RIGHTPADDING', (0, 0), (-1, -1), 10),
        ('TOPPADDING', (0, 0), (-1, -1), 8),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 8),
    ]))
    return t


def make_tip_box(text, styles):
    t = Table(
        [[Paragraph(text, styles['TipText'])]],
        colWidths=[15.5*cm]
    )
    t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), STEP_BG),
        ('BOX', (0, 0), (-1, -1), 1, STEP_BORDER),
        ('LEFTPADDING', (0, 0), (-1, -1), 10),
        ('RIGHTPADDING', (0, 0), (-1, -1), 10),
        ('TOPPADDING', (0, 0), (-1, -1), 8),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 8),
    ]))
    return t


def make_info_table(data, col_widths, styles):
    """Create a styled table with header row."""
    header = [Paragraph(h, styles['TableHeader']) for h in data[0]]
    rows = []
    for row in data[1:]:
        rows.append([Paragraph(cell, styles['TableCell']) for cell in row])

    t = Table([header] + rows, colWidths=col_widths)
    style_commands = [
        ('BACKGROUND', (0, 0), (-1, 0), PRIMARY),
        ('TEXTCOLOR', (0, 0), (-1, 0), WHITE),
        ('ALIGN', (0, 0), (-1, 0), 'CENTER'),
        ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
        ('FONTSIZE', (0, 0), (-1, 0), 10),
        ('BOTTOMPADDING', (0, 0), (-1, 0), 8),
        ('TOPPADDING', (0, 0), (-1, 0), 8),
        ('GRID', (0, 0), (-1, -1), 0.5, BORDER),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, LIGHT_BG]),
        ('LEFTPADDING', (0, 0), (-1, -1), 8),
        ('RIGHTPADDING', (0, 0), (-1, -1), 8),
        ('TOPPADDING', (0, 1), (-1, -1), 6),
        ('BOTTOMPADDING', (0, 1), (-1, -1), 6),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
    ]
    t.setStyle(TableStyle(style_commands))
    return t


def build_pdf():
    doc = SimpleDocTemplate(
        OUTPUT_FILE,
        pagesize=A4,
        topMargin=2.2*cm,
        bottomMargin=2*cm,
        leftMargin=2.5*cm,
        rightMargin=2.5*cm,
        title="Guia para Constituir una SRL en Buenos Aires",
        author="Investigacion generada con Claude",
    )

    styles = build_styles()
    story = []

    # ===================== COVER PAGE =====================
    story.append(Spacer(1, 4*cm))

    # Decorative line
    story.append(HRFlowable(width="80%", thickness=3, color=PRIMARY, spaceAfter=20))

    story.append(Paragraph("GUIA COMPLETA", styles['CoverTitle']))
    story.append(Paragraph(
        "Constitucion de una Sociedad de<br/>Responsabilidad Limitada (SRL)<br/>en la Ciudad de Buenos Aires",
        styles['CoverSubtitle']
    ))
    story.append(Spacer(1, 1*cm))
    story.append(Paragraph("Rubro: Comercio  |  2 Socios", styles['CoverSubtitle']))
    story.append(Spacer(1, 1.5*cm))

    story.append(HRFlowable(width="80%", thickness=3, color=PRIMARY, spaceBefore=10, spaceAfter=20))

    story.append(Paragraph("Mayo 2026", styles['CoverDate']))
    story.append(Paragraph(
        "Investigacion elaborada con fuentes oficiales (IGJ, AFIP, AGIP, AGC)",
        styles['CoverDate']
    ))

    story.append(Spacer(1, 2*cm))
    story.append(make_warning_box(
        "<b>AVISO IMPORTANTE:</b> Esta guia tiene caracter informativo y no constituye asesoramiento legal ni contable. "
        "Dada la dinamica regulatoria y el contexto inflacionario de Argentina, se recomienda verificar montos y requisitos "
        "actualizados con un profesional matriculado antes de iniciar los tramites.",
        styles
    ))

    story.append(PageBreak())

    # ===================== TABLE OF CONTENTS =====================
    story.append(Paragraph("INDICE", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=12))

    toc_items = [
        "1. Que es una SRL y por que elegirla",
        "2. Requisitos previos",
        "3. Paso a paso: Constitucion ante la IGJ",
        "4. Inscripcion impositiva (AFIP y AGIP)",
        "5. Habilitacion comercial en CABA",
        "6. Apertura de cuenta bancaria",
        "7. Costos estimados (2026)",
        "8. Plazos y tiempos del proceso",
        "9. Obligaciones posteriores a la constitucion",
        "10. Checklist resumen",
        "11. Fuentes y recursos utiles",
    ]
    for item in toc_items:
        story.append(Paragraph(item, styles['TOCItem']))

    story.append(PageBreak())

    # ===================== SECTION 1 =====================
    story.append(Paragraph("1. Que es una SRL y por que elegirla", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "La Sociedad de Responsabilidad Limitada (SRL) es uno de los tipos societarios mas utilizados en Argentina "
        "para emprendimientos comerciales pequenos y medianos. Se rige por la Ley General de Sociedades N. 19.550 "
        "y se caracteriza por limitar la responsabilidad de los socios al monto de sus aportes de capital.",
        styles['BodyText2']
    ))

    story.append(Paragraph("Ventajas principales para un comercio", styles['SubSection']))

    ventajas = [
        "<b>Responsabilidad limitada:</b> Los socios responden solo hasta el capital aportado, protegiendo su patrimonio personal.",
        "<b>Flexibilidad de gestion:</b> La administracion puede estar a cargo de uno o varios gerentes (socios o no).",
        "<b>Capital minimo accesible:</b> Actualmente la IGJ no exige un capital minimo especifico, aunque debe ser razonable segun el objeto social.",
        "<b>Menor costo que una SA:</b> Tanto la constitucion como el mantenimiento son mas economicos que una Sociedad Anonima.",
        "<b>Ideal para 2 socios:</b> Es el formato mas simple y eficiente cuando hay dos personas que desean asociarse.",
    ]
    for v in ventajas:
        story.append(Paragraph(f"•  {v}", styles['BulletItem']))

    story.append(Spacer(1, 8))
    story.append(make_tip_box(
        "<b>TIP:</b> Si en el futuro necesitas incorporar inversores o cotizar en bolsa, podes transformar la SRL en SA "
        "sin necesidad de disolver la sociedad.",
        styles
    ))

    # ===================== SECTION 2 =====================
    story.append(Spacer(1, 6))
    story.append(Paragraph("2. Requisitos previos", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph("Antes de iniciar el tramite de constitucion, necesitas tener resuelto lo siguiente:", styles['BodyText2']))

    story.append(Paragraph("2.1 Socios", styles['SubSection']))
    story.append(Paragraph(
        "Minimo 2 socios (personas fisicas o juridicas). Ambos deben contar con DNI vigente (argentinos) "
        "o pasaporte y CDI/CUIT (extranjeros). No hay limite maximo de socios para una SRL.",
        styles['BodyText2']
    ))

    story.append(Paragraph("2.2 Nombre o razon social", styles['SubSection']))
    story.append(Paragraph(
        "Debes elegir un nombre que no este registrado. La denominacion debe incluir la sigla 'S.R.L.' al final. "
        "Se verifica la disponibilidad del nombre a traves de la consulta online en el sitio de la IGJ antes de redactar "
        "el contrato constitutivo.",
        styles['BodyText2']
    ))

    story.append(Paragraph("2.3 Objeto social", styles['SubSection']))
    story.append(Paragraph(
        "Para un comercio, el objeto social debe describir de forma precisa y determinada las actividades que realizara "
        "la sociedad. Ejemplo: 'compraventa al por mayor y menor de productos de..., importacion y exportacion de...'. "
        "El objeto debe ser licito, posible y determinado.",
        styles['BodyText2']
    ))

    story.append(Paragraph("2.4 Domicilio legal", styles['SubSection']))
    story.append(Paragraph(
        "Debe estar en la Ciudad Autonoma de Buenos Aires para que el tramite se realice ante la IGJ (y no ante la DPPJ "
        "de Provincia). Puede ser un domicilio fiscal, no necesariamente donde funcione el local comercial.",
        styles['BodyText2']
    ))

    story.append(Paragraph("2.5 Capital social", styles['SubSection']))
    story.append(Paragraph(
        "El capital se divide en cuotas sociales de igual valor. Si bien no hay un minimo legal fijo, la IGJ puede "
        "observar capitales irrisorios en relacion al objeto social. Para un comercio pequeno, se recomienda fijar un capital "
        "razonable. Al momento de la constitucion se debe integrar (depositar) como minimo el 25% del capital en efectivo, "
        "y el 75% restante dentro de los 2 anos.",
        styles['BodyText2']
    ))

    story.append(Spacer(1, 6))
    story.append(make_warning_box(
        "<b>IMPORTANTE:</b> Los aportes en especie (bienes que no sean dinero) deben integrarse al 100% al momento "
        "de la constitucion. Solo los aportes en dinero admiten la integracion parcial del 25%.",
        styles
    ))

    # ===================== SECTION 3 =====================
    story.append(PageBreak())
    story.append(Paragraph("3. Paso a paso: Constitucion ante la IGJ", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "La Inspeccion General de Justicia (IGJ), con sede en Av. Paseo Colon 291, CABA, es el organismo encargado de "
        "inscribir las sociedades con domicilio en la Ciudad Autonoma de Buenos Aires.",
        styles['BodyText2']
    ))

    steps = [
        ("PASO 1: Verificar disponibilidad del nombre",
         "Ingresa al sitio web de la IGJ y realiza la consulta de denominacion social. "
         "Esto confirma que el nombre elegido para tu SRL no esta siendo utilizado por otra sociedad. "
         "El resultado tiene una validez de 30 dias habiles para la reserva."),
        ("PASO 2: Redactar el contrato constitutivo (estatuto)",
         "El contrato social debe contener: nombre y datos de los socios, denominacion social, domicilio, "
         "objeto social, capital social y division en cuotas, plazo de duracion (generalmente 99 anos), "
         "organizacion de la administracion y fiscalizacion, reglas para distribir ganancias y soportar perdidas, "
         "y clausulas de resolucion de conflictos. "
         "Puede realizarse por escritura publica (ante escribano) o por instrumento privado con firmas certificadas."),
        ("PASO 3: Firmar el contrato",
         "Todos los socios y gerentes designados deben firmar el contrato constitutivo. Si se hace por escritura publica, "
         "se firma ante el escribano. Si es por instrumento privado, las firmas deben ser certificadas por escribano."),
        ("PASO 4: Integrar el capital social",
         "Depositar el 25% del capital suscripto en una cuenta de banco oficial a nombre de la sociedad en formacion. "
         "Esto se acredita con la boleta de deposito o constancia bancaria. Alternativamente, puede acreditarse "
         "mediante escritura publica o acta notarial."),
        ("PASO 5: Publicar edicto en el Boletin Oficial",
         "Se debe publicar un aviso (edicto) de constitucion en el Boletin Oficial de la Ciudad de Buenos Aires "
         "por un dia. El edicto contiene los datos esenciales de la sociedad (nombre, socios, capital, objeto, domicilio, "
         "duracion, administracion). El costo se calcula por renglon de publicacion."),
        ("PASO 6: Contratar poliza de caucion",
         "Es obligatorio contratar una poliza de caucion por cada gerente designado. "
         "El monto de la caucion es de $300.000 (sujeto a actualizacion). "
         "Se tramita ante companias de seguros autorizadas."),
        ("PASO 7: Obtener dictamen profesional",
         "Un abogado o contador publico matriculado debe emitir un dictamen de precalificacion "
         "conforme a lo requerido por la IGJ. Este dictamen verifica que la documentacion cumple con todos "
         "los requisitos legales."),
        ("PASO 8: Presentar el tramite ante la IGJ",
         "Se presenta toda la documentacion en la Mesa General de Entradas de la IGJ (Av. Paseo Colon 291), "
         "previa solicitud de turno online. La documentacion incluye: formulario de la IGJ completo, "
         "contrato constitutivo firmado, comprobante de publicacion del edicto, constancia de integracion del capital, "
         "poliza de caucion, dictamen profesional, y pago de la tasa correspondiente."),
        ("PASO 9: Inscripcion y obtencion del CUIT",
         "Si la IGJ no formula observaciones, inscribe la sociedad y asigna automaticamente el numero de CUIT "
         "a traves de AFIP/ARCA. Con el tramite urgente, esto puede resolverse en 5 a 15 dias habiles. "
         "El tramite comun puede demorar entre 1 y 3 meses."),
    ]

    for title, text in steps:
        story.append(Paragraph(title, styles['StepNumber']))
        story.append(Paragraph(text, styles['StepText']))
        story.append(Spacer(1, 4))

    # ===================== SECTION 4 =====================
    story.append(PageBreak())
    story.append(Paragraph("4. Inscripcion impositiva (AFIP y AGIP)", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph("4.1 Inscripcion ante AFIP / ARCA", styles['SubSection']))
    story.append(Paragraph(
        "Una vez obtenido el CUIT de la sociedad (asignado automaticamente por la IGJ en el tramite urgente, "
        "o que deberas tramitar ante AFIP/ARCA con el tramite comun), debes completar la inscripcion impositiva. "
        "Una SRL no puede ser monotributista, por lo que debera inscribirse como Responsable Inscripto en IVA.",
        styles['BodyText2']
    ))

    story.append(Paragraph("Impuestos nacionales principales:", styles['SubSection']))
    impuestos_nac = [
        "<b>IVA (Impuesto al Valor Agregado):</b> Alicuota general del 21%. Presentacion mensual de DDJJ.",
        "<b>Impuesto a las Ganancias:</b> Alicuota del 25% al 35% segun tramo de ganancia. DDJJ anual.",
        "<b>Regimen de informacion:</b> Diversas obligaciones de informacion periodica ante ARCA.",
        "<b>Contribuciones patronales:</b> Si contrata empleados, debera inscribirse como empleador.",
    ]
    for item in impuestos_nac:
        story.append(Paragraph(f"•  {item}", styles['BulletItem']))

    story.append(Paragraph("4.2 Inscripcion ante AGIP (Gobierno de la Ciudad)", styles['SubSection']))
    story.append(Paragraph(
        "Debes inscribirte en el Impuesto sobre los Ingresos Brutos de CABA a traves de la pagina de AGIP "
        "(www.agip.gob.ar), ingresando con CUIT y Clave Ciudad. La SRL debera adherirse al Regimen General "
        "de Ingresos Brutos.",
        styles['BodyText2']
    ))

    story.append(Spacer(1, 6))
    story.append(make_tip_box(
        "<b>BENEFICIO 2026:</b> Los nuevos contribuyentes que inicien actividades en Regimen Simplificado obtienen "
        "una bonificacion del 100% en Ingresos Brutos durante el primer ano, y del 50% el segundo ano. "
        "Los jovenes de 18 a 29 anos obtienen 100% de bonificacion por 24 meses. Consultar si aplica a SRL.",
        styles
    ))

    story.append(Paragraph("4.3 Convenio Multilateral", styles['SubSection']))
    story.append(Paragraph(
        "Si la SRL realiza actividades en mas de una jurisdiccion (por ejemplo, vende a clientes fuera de CABA), "
        "debera inscribirse en el Convenio Multilateral en lugar de solo Ingresos Brutos local.",
        styles['BodyText2']
    ))

    # ===================== SECTION 5 =====================
    story.append(Paragraph("5. Habilitacion comercial en CABA", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "Si la SRL va a operar un local comercial fisico en la Ciudad de Buenos Aires, necesitas obtener la habilitacion "
        "comercial ante la Agencia Gubernamental de Control (AGC). Existen dos modalidades:",
        styles['BodyText2']
    ))

    story.append(Paragraph("5.1 Habilitacion Express (comercios de bajo riesgo)", styles['SubSection']))
    story.append(Paragraph(
        "Pensada para comercios de bajo riesgo con locales de hasta 500 m2 (ampliado en 2025). "
        "Es gratuita y no requiere contratar profesionales tecnicos. Se tramita online a traves de la plataforma TAD "
        "(Tramites a Distancia) con usuario y clave MiBA nivel 2 o 3. El resultado se obtiene en minutos o "
        "un maximo de 24 horas.",
        styles['BodyText2']
    ))

    story.append(Paragraph("5.2 Habilitacion Estandar", styles['SubSection']))
    story.append(Paragraph(
        "Para comercios que no califican como bajo riesgo. Requiere la intervencion de un profesional que confeccione "
        "una encomienda profesional certificada por su Consejo, el Certificado de Impacto Ambiental y el Plano de "
        "habilitacion. La habilitacion provisoria (con QR) se obtiene en 72 horas, y la definitiva en unos 15 dias.",
        styles['BodyText2']
    ))

    story.append(Paragraph("Documentacion para habilitacion:", styles['SubSection']))
    docs_hab = [
        "Contrato constitutivo inscripto en IGJ",
        "Constancia de CUIT e inscripcion en AFIP",
        "Contrato de alquiler o titulo de propiedad del local",
        "Plano del local aprobado (si corresponde)",
        "Certificado de aptitud ambiental (si corresponde)",
        "Seguro de responsabilidad civil",
    ]
    for d in docs_hab:
        story.append(Paragraph(f"•  {d}", styles['BulletItem']))

    # ===================== SECTION 6 =====================
    story.append(Paragraph("6. Apertura de cuenta bancaria", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "Con la sociedad inscripta y el CUIT obtenido, deberas abrir una cuenta corriente bancaria a nombre de la SRL. "
        "Esto es fundamental para operar comercialmente y cumplir con obligaciones fiscales.",
        styles['BodyText2']
    ))

    story.append(Paragraph("Documentacion tipica requerida por los bancos:", styles['SubSection']))
    docs_banco = [
        "Contrato constitutivo inscripto en IGJ (original y copia)",
        "Constancia de CUIT de la sociedad",
        "DNI de los socios y representantes legales",
        "Constancia de domicilio fiscal",
        "Formulario de beneficiario final (UIF)",
        "Ultima declaracion jurada de IVA y Ganancias (si ya operan)",
    ]
    for d in docs_banco:
        story.append(Paragraph(f"•  {d}", styles['BulletItem']))

    story.append(Spacer(1, 6))
    story.append(Paragraph(
        "El plazo tipico de apertura es de 7 a 30 dias habiles. Los bancos verifican el historial crediticio de los socios "
        "en bases como Veraz/BCRA.",
        styles['BodyText2']
    ))

    # ===================== SECTION 7 =====================
    story.append(PageBreak())
    story.append(Paragraph("7. Costos estimados (2026)", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "Los siguientes son costos aproximados para constituir una SRL comercial de 2 socios en CABA. "
        "Los montos estan sujetos a variacion por inflacion y actualizaciones de aranceles.",
        styles['BodyText2']
    ))

    cost_data = [
        ["Concepto", "Costo estimado (ARS)", "Observaciones"],
        ["Honorarios de abogado", "$250.000 - $400.000", "Redaccion del contrato y dictamen"],
        ["Honorarios de escribano", "$250.000 - $350.000", "Escritura, certificaciones, copias"],
        ["Tasa IGJ (tramite comun)", "~$30.000", "24 modulos x $1.500 c/u"],
        ["Tasa IGJ (tramite urgente)", "~$144.000", "96 modulos x $1.500 c/u"],
        ["Publicacion Boletin Oficial", "$15.000 - $40.000", "Variable segun renglones"],
        ["Poliza de caucion", "$10.000 - $30.000", "Por gerente designado"],
        ["Certificaciones y sellados", "$20.000 - $50.000", "Copias, legalizaciones, gestores"],
        ["TOTAL ESTIMADO (comun)", "$575.000 - $900.000", "Sin tramite urgente"],
        ["TOTAL ESTIMADO (urgente)", "$690.000 - $1.000.000+", "Con tramite urgente"],
    ]

    cost_table = make_info_table(cost_data, [5*cm, 4.5*cm, 6*cm], styles)
    story.append(cost_table)

    story.append(Spacer(1, 10))
    story.append(make_warning_box(
        "<b>NOTA:</b> Estos valores son orientativos a mayo 2026. Dada la inflacion en Argentina, "
        "es imprescindible solicitar presupuestos actualizados al momento de iniciar el tramite. "
        "El valor del modulo de la IGJ y las tarifas del Boletin Oficial se actualizan periodicamente.",
        styles
    ))

    # ===================== SECTION 8 =====================
    story.append(Spacer(1, 10))
    story.append(Paragraph("8. Plazos y tiempos del proceso", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    time_data = [
        ["Etapa", "Tiempo estimado"],
        ["Verificacion de nombre (IGJ)", "Inmediato (online)"],
        ["Redaccion del contrato", "3 a 7 dias habiles"],
        ["Firma ante escribano", "1 dia"],
        ["Deposito de capital", "1 a 3 dias habiles"],
        ["Publicacion edicto", "3 a 5 dias habiles"],
        ["Inscripcion IGJ (comun)", "30 a 90 dias habiles"],
        ["Inscripcion IGJ (urgente)", "5 a 15 dias habiles"],
        ["Inscripcion AFIP/AGIP", "1 a 5 dias habiles"],
        ["Habilitacion comercial (express)", "24 horas"],
        ["Habilitacion comercial (estandar)", "15 a 30 dias habiles"],
        ["Apertura cuenta bancaria", "7 a 30 dias habiles"],
    ]

    time_table = make_info_table(time_data, [8*cm, 7.5*cm], styles)
    story.append(time_table)

    story.append(Spacer(1, 8))
    story.append(make_tip_box(
        "<b>TIP:</b> Muchos de estos pasos se pueden hacer en paralelo. Por ejemplo, mientras esperas la inscripcion "
        "en IGJ, podes ir tramitando la habilitacion comercial y preparando la documentacion bancaria. "
        "Con tramite urgente y buena planificacion, podes tener la SRL operativa en 3 a 6 semanas.",
        styles
    ))

    # ===================== SECTION 9 =====================
    story.append(PageBreak())
    story.append(Paragraph("9. Obligaciones posteriores a la constitucion", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "Una vez constituida e inscripta la SRL, existen obligaciones legales, contables e impositivas que debes "
        "cumplir de forma periodica:",
        styles['BodyText2']
    ))

    obligaciones = [
        "<b>Rubrica de libros societarios:</b> Rubricar los libros de Actas, Registro de Socios y los libros contables "
        "obligatorios (Diario, Inventarios y Balances) ante la IGJ.",
        "<b>Declaraciones juradas mensuales:</b> IVA (AFIP), Ingresos Brutos (AGIP), y retenciones/percepciones si corresponde.",
        "<b>Declaracion jurada anual:</b> Impuesto a las Ganancias, Bienes Personales (socios), y balance ante IGJ.",
        "<b>Reunion de socios anual:</b> Aprobar estados contables, distribucion de resultados y designacion de gerentes.",
        "<b>Presentacion de balances:</b> La SRL debe presentar sus estados contables anuales ante la IGJ.",
        "<b>Facturacion electronica:</b> Obligatoria para todos los Responsables Inscriptos a traves de AFIP/ARCA.",
        "<b>Controlador fiscal:</b> Si operas un comercio con venta al publico, es obligatorio contar con un controlador fiscal "
        "(antes llamado 'tickeadora').",
        "<b>Seguro ART y empleados:</b> Si contrata personal, inscribirse como empleador y contratar ART.",
    ]
    for o in obligaciones:
        story.append(Paragraph(f"•  {o}", styles['BulletItem']))

    # ===================== SECTION 10 =====================
    story.append(Spacer(1, 10))
    story.append(Paragraph("10. Checklist resumen", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    story.append(Paragraph(
        "Usa esta lista como referencia para ir tachando cada paso completado:",
        styles['BodyText2']
    ))

    checklist = [
        "Elegir nombre y verificar disponibilidad en IGJ",
        "Definir objeto social, capital y participacion de cada socio",
        "Contratar abogado y/o escribano",
        "Redactar y firmar el contrato constitutivo",
        "Depositar el 25% del capital en banco oficial",
        "Publicar edicto en el Boletin Oficial de CABA",
        "Contratar poliza de caucion para el/los gerente/s",
        "Obtener dictamen profesional (abogado o contador)",
        "Presentar documentacion ante la IGJ y pagar tasa",
        "Esperar inscripcion y obtencion del CUIT",
        "Inscribirse en AFIP como Responsable Inscripto (IVA + Ganancias)",
        "Inscribirse en AGIP (Ingresos Brutos CABA)",
        "Tramitar habilitacion comercial ante la AGC",
        "Abrir cuenta corriente bancaria a nombre de la SRL",
        "Rubricar libros societarios y contables",
        "Obtener controlador fiscal (si venta al publico)",
        "Emitir primera factura electronica",
    ]
    for i, c in enumerate(checklist, 1):
        story.append(Paragraph(f"  {i:02d}.  {c}", styles['BulletItem']))

    # ===================== SECTION 11 =====================
    story.append(PageBreak())
    story.append(Paragraph("11. Fuentes y recursos utiles", styles['SectionTitle']))
    story.append(HRFlowable(width="100%", thickness=1, color=ACCENT, spaceAfter=10))

    sources_data = [
        ["Organismo / Recurso", "Sitio web"],
        ["Inspeccion General de Justicia (IGJ)", "www.argentina.gob.ar/justicia/igj"],
        ["AFIP / ARCA", "www.afip.gob.ar"],
        ["AGIP (Ingresos Brutos CABA)", "www.agip.gob.ar"],
        ["Agencia Gubernamental de Control (AGC)", "dghpsh.agcontrol.gob.ar"],
        ["Boletin Oficial de CABA", "boletinoficial.buenosaires.gob.ar"],
        ["Tramites a Distancia (TAD)", "tramitesadistancia.buenosaires.gob.ar"],
        ["Portal Societario (referencia)", "portalsocietario.com.ar"],
        ["Argentina.gob.ar (tramite SRL)", "www.argentina.gob.ar/servicio/constituir-una-sociedad-de-responsabilidad-limitada-srl"],
    ]

    sources_table = make_info_table(sources_data, [7*cm, 8.5*cm], styles)
    story.append(sources_table)

    story.append(Spacer(1, 20))
    story.append(HRFlowable(width="100%", thickness=2, color=PRIMARY, spaceAfter=12))
    story.append(Paragraph(
        "Este documento fue generado con fines informativos a partir de fuentes publicas y oficiales. "
        "No reemplaza el asesoramiento profesional de un abogado, escribano o contador matriculado. "
        "Se recomienda consultar con profesionales antes de tomar decisiones legales o financieras.",
        styles['FooterStyle']
    ))

    # Build
    doc.build(story, onFirstPage=add_header_footer, onLaterPages=add_header_footer)
    print(f"PDF generado exitosamente: {OUTPUT_FILE}")


if __name__ == "__main__":
    build_pdf()
