import 'package:punto_frio_donde_angel/core/utils/app/assets_utils.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_article.dart';

/// Catálogo estático de ayuda (alineado a [docs/GUIA_USO_APP.txt]).
const List<HelpArticle> kHelpArticles = [
  // —— Cuenta y acceso ——
  HelpArticle(
    id: 'login',
    title: 'Iniciar sesión',
    summary: 'Entra con correo y contraseña para operar el negocio.',
    category: HelpCategory.accountAccess,
    keywords: ['acceso', 'correo', 'contraseña', 'sesión', 'entrar'],
    bodyParagraphs: [
      'Abre la app en web o móvil y usa tu correo y contraseña en la pantalla de inicio.',
      'Con sesión válida la app te lleva al panel principal (Inventario).',
      'Si falla el acceso, revisa conexión y credenciales; los mensajes de error aparecen en pantalla.',
    ],
    illustrationAsset: HelpAssets.login,
    illustrationCaption: 'Pantalla de inicio de sesión.',
  ),
  HelpArticle(
    id: 'register',
    title: 'Crear cuenta',
    summary:
        'Registra un usuario dueño del negocio si la opción está habilitada.',
    category: HelpCategory.accountAccess,
    keywords: ['registro', 'nuevo usuario', 'dueño', 'alta'],
    bodyParagraphs: [
      'Desde la pantalla de inicio de sesión puedes crear una cuenta con correo y contraseña segura.',
      'El primer usuario suele ser el dueño del negocio; después podrá crear ayudantes desde Inventario.',
    ],
  ),
  HelpArticle(
    id: 'roles',
    title: 'Dueño y ayudante',
    summary: 'Dos roles: administración completa u operación diaria limitada.',
    category: HelpCategory.accountAccess,
    keywords: ['rol', 'permisos', 'ayudante', 'empleado', 'dueño'],
    bodyParagraphs: [
      'El dueño configura productos, cuentas, compras, proveedores y reportes.',
      'El ayudante opera el mismo inventario y fiados del dueño, puede abrir y cerrar caja, pero no crea productos ni gestiona cuentas financieras avanzadas.',
      'Las ventas y abonos del ayudante quedan registrados a nombre de quien opera, en los datos del negocio del dueño.',
    ],
  ),

  // —— Navegación ——
  HelpArticle(
    id: 'main_nav',
    title: 'Menú principal',
    summary:
        'Inventario, Productos, Ventas y Compras en barra inferior o menú lateral.',
    category: HelpCategory.navigation,
    keywords: [
      'navegación',
      'pestaña',
      'rail',
      'barra',
      'inventario',
      'ventas',
    ],
    bodyParagraphs: [
      'En pantallas anchas (computador) verás un menú lateral con cuatro secciones.',
      'En el teléfono la misma navegación está abajo con iconos.',
      'Compras solo aparece si tu rol puede registrar surtido (normalmente el dueño).',
      'Fiados, proveedores y gastos se abren desde Inventario, no son un quinto ítem del menú.',
    ],
    illustrationAsset: HelpAssets.mainNav,
    illustrationCaption:
        'Menú lateral (web) o barra inferior (móvil): Inventario, Productos, Ventas, Compras.',
  ),
  HelpArticle(
    id: 'release_notes',
    title: 'Novedades de la app',
    summary:
        'Avisos de actualización e historial por versión en este dispositivo.',
    category: HelpCategory.navigation,
    keywords: ['versión', 'actualización', 'novedades', 'changelog'],
    bodyParagraphs: [
      'Tras instalar una versión nueva puede mostrarse un aviso con mejoras; pulsa Entendido. Solo aparece una vez por esa versión (móvil y web).',
      'Toca el texto de la versión junto a tu nombre (barra morada en móvil o pie del menú lateral en web).',
      'Se abre el historial con todas las versiones documentadas en la app.',
    ],
  ),

  // —— Inventario / finanzas ——
  HelpArticle(
    id: 'financial_accounts',
    title: 'Cuentas financieras',
    summary:
        'Panel superior en Inventario: efectivo y banco para cobros y pagos.',
    category: HelpCategory.inventory,
    audience: HelpAudience.manageFinancialAccounts,
    keywords: ['cuentas', 'efectivo', 'banco', 'saldo', 'dinero'],
    bodyParagraphs: [
      'En Inventario, arriba, ves el total en cuentas activas y cada cuenta en chips.',
      'Necesitas al menos una cuenta de efectivo y/o banco para registrar ventas y compras.',
      'Puedes crear cuentas nuevas, ingresar saldo externo, transferir entre cuentas y ver historiales.',
      'Al dar de baja una cuenta con saldo, el sistema transfiere el saldo a otra cuenta activa.',
    ],
    illustrationAsset: HelpAssets.financialAccounts,
    illustrationCaption:
        'Panel de cuentas en Inventario: saldos, ingresar y transferir.',
  ),
  HelpArticle(
    id: 'cash_shift',
    title: 'Cierre de caja',
    summary:
        'Turno diario: abrir caja, operar ventas/compras y cerrar con arqueo y Reporte Z.',
    category: HelpCategory.inventory,
    audience: HelpAudience.manageCashShift,
    keywords: [
      'cierre',
      'caja',
      'turno',
      'arqueo',
      'reporte z',
      'caja mayor',
      'recordatorio',
    ],
    bodyParagraphs: [
      'Marca una cuenta de efectivo como Caja mayor en el panel de cuentas antes de usar el módulo.',
      'Desde Inventario → Cierre de caja abres la pantalla: sin turno puedes Abrir caja eligiendo la caja menor del día, el fondo a transferir desde la mayor y la cuenta bancaria del turno con su saldo inicial.',
      'Solo puedes abrir un nuevo turno al día siguiente de un cierre normal; si cierras hoy un turno vencido de ayer, puedes abrir el turno de hoy enseguida.',
      'Con turno abierto ves ventas, gastos y neto del día. Las ventas en efectivo van a la caja menor; cobros banco a la cuenta del turno.',
      'Cerrar caja es un asistente: resumen, arqueo de la menor, conciliación bancaria (si aplica) y confirmación. Si hay diferencias, indica una nota.',
      'Al terminar puedes ver o compartir el Reporte Z en PDF. En computador, «Ver resumen» abre el preview; «Compartir Reporte (Z)» descarga el PDF y cierra el aviso.',
      'Para volver a Inventario usa la flecha Volver de la barra superior. Si quedó abierto un preview del reporte, esa flecha lo cierra primero.',
      'Consulta los últimos cierres en el historial de la misma pantalla.',
      'Dueño y ayudante pueden abrir y cerrar. El recordatorio diario lo configura el dueño.',
      'Ventas y compras exigen turno válido del día; un turno de ayer sin cerrar debe cerrarse primero.',
      'En móvil puedes recibir notificación a la hora configurada; en inventario aparece un banner cuando corresponde.',
    ],
  ),
  HelpArticle(
    id: 'balance_credit',
    title: 'Recargar cuenta',
    summary:
        'Aumenta el saldo de una cuenta con un ingreso externo y nota obligatoria.',
    category: HelpCategory.inventory,
    audience: HelpAudience.manageFinancialAccounts,
    keywords: ['ingreso', 'abono cuenta', 'capital', 'recarga'],
    bodyParagraphs: [
      'Desde el chip Recargar cuenta en el panel de cuentas abres el formulario.',
      'Indicas cuenta, monto en COP y una nota que explique el origen del dinero.',
      'El saldo sube en la misma operación y queda registro en el historial de ingresos.',
    ],
  ),
  HelpArticle(
    id: 'balance_transfer',
    title: 'Transferir saldo',
    summary: 'Mueve dinero entre dos cuentas activas sin salir del negocio.',
    category: HelpCategory.inventory,
    audience: HelpAudience.manageFinancialAccounts,
    keywords: ['transferencia', 'mover', 'entre cuentas', 'traspaso'],
    bodyParagraphs: [
      'Usa Transferir saldo en el panel de cuentas.',
      'Elige cuenta origen y destino (ambas activas) y el monto; no puede superar el saldo disponible en origen.',
      'Consulta el historial de transferencias desde el mismo panel.',
    ],
  ),
  HelpArticle(
    id: 'account_history',
    title: 'Historial de movimientos de cuenta',
    summary:
        'Consulta ingresos, transferencias y movimientos ligados a cuentas.',
    category: HelpCategory.inventory,
    audience: HelpAudience.manageFinancialAccounts,
    keywords: ['historial', 'movimientos', 'ingresos', 'transferencias'],
    bodyParagraphs: [
      'Desde los chips del panel de cuentas accedes a historiales de ingreso externo y de transferencias.',
      'Sirve para auditar de dónde entró o se movió el dinero entre cajas y bancos.',
    ],
  ),
  HelpArticle(
    id: 'add_product_inventory',
    title: 'Añadir producto',
    summary: 'Alta de producto configurable desde Inventario (botón superior).',
    category: HelpCategory.inventory,
    audience: HelpAudience.createProducts,
    keywords: ['nuevo producto', 'alta', 'crear', 'catálogo'],
    bodyParagraphs: [
      'En Inventario, si eres dueño, verás el botón AÑADIR PRODUCTO.',
      'Configuras nombre, presentaciones de venta, precios, costo, stock y variación de temperatura si aplica.',
      'También puedes añadir desde la pestaña Productos con el botón flotante +.',
    ],
  ),

  // —— Acciones rápidas ——
  HelpArticle(
    id: 'debtors',
    title: 'Deudores',
    summary: 'Gestiona fiados: clientes con saldo pendiente y abonos.',
    category: HelpCategory.quickActions,
    keywords: ['fiado', 'deudor', 'crédito', 'cobrar', 'fiados'],
    bodyParagraphs: [
      'Inventario → tarjeta Deudores abre el listado de clientes con fiados abiertos.',
      'Puedes buscar por nombre, ver el total pendiente, crear un fiado nuevo o entrar a un deudor.',
      'Desde un deudor ves todos sus fiados (con saldo o pagados), editar datos y exportar PDF de cuenta.',
    ],
    illustrationAsset: HelpAssets.debtors,
    illustrationCaption:
        'Inventario → Deudores: listado y acceso a fiados por cliente.',
  ),
  HelpArticle(
    id: 'daily_lending',
    title: 'Cobra diarios',
    summary:
        'Préstamos en efectivo con plan de cuotas, abonos y estado de cuenta.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.accessDailyLending,
    keywords: [
      'cobra diarios',
      'préstamo',
      'cuotas',
      'interés',
      'abono',
      'deudor',
    ],
    bodyParagraphs: [
      'Desde Inventario → Cobra diarios abres el módulo de préstamos en efectivo; es distinto a los fiados de productos.',
      'Puedes crear deudores, buscarlos por nombre, teléfono o dirección y llevar varios préstamos por persona.',
      'Al crear un préstamo eliges modalidad Por porcentaje o Sin porcentaje, defines el plazo (diario, semanal o mensual) y la cuenta desde la que se desembolsa el capital.',
      'En el detalle ves resumen, plan de cuotas, pagos registrados y acciones como Pagar cuota, Liquidar saldo y Exportar PDF del estado de cuenta.',
      'El ayudante solo ve los deudores y préstamos que registró, salvo que el dueño amplíe su alcance con permisos.',
    ],
  ),
  HelpArticle(
    id: 'suppliers',
    title: 'Proveedores',
    summary: 'Catálogo de proveedores y movimientos de saldo con ellos.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.accessSuppliers,
    keywords: ['proveedor', 'distribuidor', 'saldo proveedor'],
    bodyParagraphs: [
      'Inventario → Proveedores: listado, alta y detalle por proveedor.',
      'Registras movimientos de saldo a favor o en contra del negocio según acuerdos con cada proveedor.',
    ],
  ),
  HelpArticle(
    id: 'operational_expenses',
    title: 'Gastos operativos',
    summary: 'Registra gastos del negocio debitados en una cuenta financiera.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.accessOperationalExpenses,
    keywords: ['gasto', 'egreso', 'pago operativo', 'servicios'],
    bodyParagraphs: [
      'Inventario → Gastos: listado por periodo y botón para registrar un gasto nuevo.',
      'Indicas concepto, monto, cuenta de pago y fecha; el saldo de la cuenta baja al guardar.',
    ],
  ),
  HelpArticle(
    id: 'week_summary',
    title: 'Semana a semana',
    summary:
        'Resumen operativo: ventas, compras, fiados y disposición de utilidad del dueño.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.viewWeekSummary,
    keywords: ['resumen', 'kpi', 'utilidad', 'semana', 'mes', 'recaudar'],
    bodyParagraphs: [
      'Inventario → Semana a semana: KPIs por día, semana o mes.',
      'Toca el ícono de ayuda en cada métrica para ver qué significa y cómo se calcula.',
      'Incluye snapshot de me deben (fiados abiertos) y acciones de Recaudar o Reinvertir utilidad del mes.',
      'Hay historial de retiros y reinversiones del dueño.',
    ],
  ),
  HelpArticle(
    id: 'quarter_extracts',
    title: 'Extractos trimestrales (PDF)',
    summary:
        'Exporta ventas o compras de un trimestre calendario ya cerrado en PDF.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.accessQuarterExtracts,
    keywords: [
      'extracto',
      'trimestre',
      'pdf',
      'ventas',
      'compras',
      't1',
      't2',
      't3',
      't4',
    ],
    bodyParagraphs: [
      'Inventario → Otras acciones → Extractos: elige extracto de ventas o de compras.',
      'Selecciona un trimestre cerrado (T1 ene–mar … T4 oct–dic); el trimestre en curso no aparece hasta que termine.',
      'Ventas: total del periodo y detalle por línea (fecha, producto, presentación, cantidad y subtotal).',
      'Compras: total, detalle por compra con proveedor, ítems y montos, más resumen por producto.',
      'En web descargas el PDF; en celular puedes compartirlo.',
    ],
  ),
  HelpArticle(
    id: 'create_assistant',
    title: 'Crear ayudante',
    summary:
        'El dueño crea una cuenta para que otro usuario venda y gestione fiados.',
    category: HelpCategory.quickActions,
    audience: HelpAudience.createAssistants,
    keywords: ['ayudante', 'empleado', 'cuenta', 'vendedor'],
    bodyParagraphs: [
      'Inventario → Crear ayudante: correo y contraseña para la nueva cuenta.',
      'El ayudante verá inventario, productos, ventas y fiados del mismo negocio, sin permisos de administración financiera completa.',
    ],
  ),

  // —— Productos ——
  HelpArticle(
    id: 'products_list',
    title: 'Listado y búsqueda de productos',
    summary:
        'Pestaña Productos: tarjetas del inventario con filtro por nombre.',
    category: HelpCategory.products,
    keywords: ['productos', 'grid', 'buscar', 'tarjeta', 'inventario'],
    bodyParagraphs: [
      'En la pestaña Productos ves el grid de tarjetas con stock, precios y alerta de reabastecimiento.',
      'El campo superior filtra por nombre mientras escribes.',
      'Toca una tarjeta para editar el producto en el formulario configurable (presentaciones, costo y precios).',
      'Si eres dueño, el icono de migración en la barra permite convertir productos antiguos y limpiar datos legacy.',
    ],
    illustrationAsset: HelpAssets.productsList,
    illustrationCaption: 'Pestaña Productos: grid y búsqueda por nombre.',
  ),
  HelpArticle(
    id: 'inventory_value',
    title: 'Valor del inventario',
    summary: 'Banner con costo total (costo × stock) en la pantalla Productos.',
    category: HelpCategory.products,
    keywords: ['valor', 'costo total', 'inventario valorizado'],
    bodyParagraphs: [
      'Arriba del listado se muestra el costo total en inventario: costo por unidad base × unidades en stock.',
      'El costo base es el que configuraste al crear o editar el producto (o el promedio ponderado tras compras).',
      'Es una referencia de capital inmovilizado, no el precio de venta al público.',
    ],
  ),
  HelpArticle(
    id: 'export_catalog_pdf',
    title: 'Compartir catálogo PDF',
    summary: 'Exporta precios de venta por presentación sin costos ni stock.',
    category: HelpCategory.products,
    keywords: ['pdf', 'catálogo', 'precios', 'compartir', 'whatsapp'],
    bodyParagraphs: [
      'En Productos usa Compartir catálogo o Descargar catálogo según el dispositivo.',
      'Genera un PDF con productos que tienen stock mayor a 1 y precios de venta (frío/caliente si aplica).',
      'No incluye costos ni cantidades en stock.',
    ],
  ),
  HelpArticle(
    id: 'low_stock_filter',
    title: 'Filtrar bajo stock',
    summary:
        'Icono en la barra de Productos para ver solo lo que necesita reabastecer.',
    category: HelpCategory.products,
    keywords: ['reabastecer', 'bajo stock', 'umbral', 'filtro'],
    bodyParagraphs: [
      'El icono de filtro en Productos muestra solo productos con stock bajo o etiqueta REABASTECER.',
      'Útil para preparar pedidos de surtido.',
    ],
  ),
  HelpArticle(
    id: 'configure_product',
    title: 'Crear o editar producto configurable',
    summary:
        'Presentaciones propias, precios, costo, stock y código de barras.',
    category: HelpCategory.products,
    audience: HelpAudience.createProducts,
    keywords: [
      'configurable',
      'presentación',
      'precio',
      'costo',
      'barcode',
      'referencia',
    ],
    bodyParagraphs: [
      'Define presentaciones de venta (unidad, caja, litro, etc.) con factor de conversión a unidades base.',
      'Indica el costo en la presentación de referencia que elijas (por ejemplo por caja, por unidad o por kilo); la app guarda el costo por unidad base.',
      'Los precios de venta viven en cada presentación (fría, al clima o precio único), no en un mapa antiguo de precios.',
      'Configura umbral de reabastecimiento y, si aplica, código de barras por presentación para ventas y compras con escáner en móvil.',
    ],
  ),
  HelpArticle(
    id: 'legacy_products',
    title: 'Migración de productos',
    summary:
        'Convierte productos antiguos al formato configurable y limpia datos legacy.',
    category: HelpCategory.products,
    audience: HelpAudience.editProducts,
    keywords: [
      'legacy',
      'antiguo',
      'migrar',
      'configurable',
      'prices',
      'costPerBoxCOP',
      'limpieza',
    ],
    bodyParagraphs: [
      'Tras una actualización importante, el dueño puede ver un aviso obligatorio para migrar productos al formato configurable.',
      'La migración convierte productos sin formato nuevo (presentaciones fijas unidad/sixpack/caja) al modelo actual con presentaciones propias.',
      'En productos ya migrados, la misma operación elimina campos antiguos que ya no se usan (mapa prices, costPerBoxCOP, márgenes legacy).',
      'Desde Productos, el dueño puede volver a ejecutar la migración con el icono de la barra; es segura e idempotente.',
      'Al terminar verás cuántos se migraron, cuántos se limpiaron y si hubo productos sin cambios.',
    ],
  ),
  HelpArticle(
    id: 'product_cost_model',
    title: 'Costo y precios del producto',
    summary:
        'Cómo se guarda el costo, cómo se calcula el valor del inventario y qué pasa al comprar.',
    category: HelpCategory.products,
    keywords: [
      'costo base',
      'costo referencia',
      'unidad base',
      'promedio',
      'precio venta',
      'presentación',
    ],
    bodyParagraphs: [
      'Al crear o editar un producto indicas el costo en una presentación de referencia (caja, unidad, litro, kilo…). La app normaliza ese valor a costo por unidad base (unidad, gramo o mililitro).',
      'Los precios de venta se guardan en cada presentación de venta, con precio frío, al clima o único según el producto.',
      'El valor del inventario y los márgenes usan el costo por unidad base, no campos antiguos duplicados.',
      'Al registrar una compra, la app puede recalcular el costo base con promedio ponderado y, si lo activas, ajustar los precios de venta manteniendo el margen de cada presentación.',
    ],
  ),

  // —— Ventas ——
  HelpArticle(
    id: 'register_sale',
    title: 'Registrar una venta',
    summary:
        'Pestaña Ventas: buscar producto, carrito y confirmar en la misma pantalla.',
    category: HelpCategory.sales,
    keywords: ['vender', 'venta', 'carrito', 'cobrar'],
    bodyParagraphs: [
      'Busca por nombre o escanea código (móvil): mientras escribes aparece un panel con coincidencias; al elegir una, el buscador se vacía para registrar el siguiente.',
      'Debajo del buscador, chips con productos recientes de hoy y los más vendidos de la semana agregan al carrito con un toque (guardan presentación y temperatura).',
      'El carrito y el checkout (pagos, descuento, fecha) están en la misma pantalla.',
      'Al confirmar se descuenta stock y se acredita la cuenta según cada tramo de pago.',
    ],
    illustrationAsset: HelpAssets.registerSale,
    illustrationCaption:
        'Pestaña Ventas: búsqueda, carrito y confirmación en la misma pantalla.',
  ),
  HelpArticle(
    id: 'sale_checkout',
    title: 'Carrito y cobro',
    summary: 'Métodos de pago, descuento en COP y confirmación de la venta.',
    category: HelpCategory.sales,
    keywords: ['pago', 'efectivo', 'banco', 'descuento', 'mixto', 'tramo'],
    bodyParagraphs: [
      'En el carrito ajusta cantidades con los botones − y + o escribiendo el número directamente.',
      'Puedes usar uno o dos métodos de pago (efectivo y/o banco en cuentas distintas).',
      'El descuento es por venta en COP; el campo Pagó con es informativo para calcular vuelto en efectivo.',
      'En ventas no se exige que la suma de tramos coincida exactamente con el total con descuento.',
    ],
  ),
  HelpArticle(
    id: 'sales_history',
    title: 'Historial de ventas',
    summary: 'Ventas por día, semana o mes con total del periodo y detalle.',
    category: HelpCategory.sales,
    keywords: ['historial ventas', 'periodo', 'reloj', 'lista ventas'],
    bodyParagraphs: [
      'Desde Ventas abre el historial (icono de reloj o lista en la barra).',
      'Elige periodo Día, Semana o Mes; el banner muestra el total de ese rango.',
      'Toca una venta para ver líneas, pagos y datos completos en pantalla de detalle.',
    ],
  ),
  HelpArticle(
    id: 'sales_history_filters',
    title: 'Filtros del historial de ventas',
    summary: 'Categoría, tipo de cuenta y operador (dueño y ayudantes).',
    category: HelpCategory.sales,
    keywords: ['filtro', 'categoría', 'ayudante', 'cuenta', 'mixto'],
    bodyParagraphs: [
      'En el historial usa el botón de filtros para periodo, categorías de producto y tipo de cuenta.',
      'El dueño puede filtrar por quién registró la venta (todos, dueño o cada ayudante).',
      'Puedes buscar ventas que incluyan un producto por nombre.',
    ],
  ),

  // —— Compras ——
  HelpArticle(
    id: 'register_purchase',
    title: 'Registrar una compra',
    summary: 'Pestaña Compras: surtido con costo y carga al inventario.',
    category: HelpCategory.purchases,
    audience: HelpAudience.registerPurchases,
    keywords: ['compra', 'surtido', 'entrada stock', 'proveedor'],
    bodyParagraphs: [
      'Busca productos con el mismo panel desplegable que en ventas; al elegir uno abres la hoja de línea.',
      'Agrega productos al carrito con cantidad (selector − / +), presentación y costo de la línea.',
      'En el resumen de compra debes indicar el proveedor (buscador o botón + para crear uno).',
      'Puedes editar cada línea con el ícono de lápiz o quitarla con la papelera antes de confirmar.',
      'Revisa métodos de pago y, si aplica, costo y precios al confirmar; el stock sube y las cuentas se debitan al guardar.',
      'La suma de los tramos de pago debe coincidir con el costo total de la compra.',
      'Al confirmar, el monto se suma a la deuda reconocida con ese proveedor; el egreso de dinero es solo el de las cuentas que elijas.',
    ],
    illustrationAsset: HelpAssets.registerPurchase,
    illustrationCaption:
        'Pestaña Compras: carrito, resumen y confirmación de surtido.',
  ),
  HelpArticle(
    id: 'weighted_average',
    title: 'Costo y precios al confirmar compra',
    summary:
        'Promedio ponderado de costo y actualización opcional de precios de venta.',
    category: HelpCategory.purchases,
    audience: HelpAudience.registerPurchases,
    keywords: [
      'promedio',
      'ponderado',
      'precio venta',
      'costo referencia',
      'costo base',
    ],
    bodyParagraphs: [
      'Al confirmar una compra, la app recalcula el costo por unidad base mezclando stock previo y el costo de la compra (promedio ponderado).',
      'También actualiza el costo en la presentación de referencia que usaste al configurar el producto (por ejemplo costo por caja).',
      'Si el cambio de costo es relevante (umbral 500 COP en la presentación de referencia), puedes activar por producto la actualización de precios de venta en sus presentaciones.',
      'Revisa la sección «Costo y precios al confirmar» en el resumen del carrito: verás el costo anterior y nuevo, y qué presentaciones cambiarían de precio.',
    ],
  ),
  HelpArticle(
    id: 'purchase_history',
    title: 'Historial de compras',
    summary: 'Compras por periodo con detalle de líneas y pagos.',
    category: HelpCategory.purchases,
    audience: HelpAudience.registerPurchases,
    keywords: ['historial compras', 'periodo compra'],
    bodyParagraphs: [
      'En Compras abre el historial desde la barra superior.',
      'Filtra por día, semana o mes como en ventas y abre cada compra para ver proveedor, líneas y tramos de pago.',
    ],
  ),

  // —— Fiados ——
  HelpArticle(
    id: 'debtors_list',
    title: 'Listado de deudores',
    summary: 'Clientes con fiados abiertos y saldo total pendiente.',
    category: HelpCategory.debts,
    keywords: ['listado deudores', 'saldo pendiente', 'buscar deudor'],
    bodyParagraphs: [
      'Muestra una fila por deudor con fiados activos; busca por nombre arriba.',
      'La tarjeta resume el total pendiente según la búsqueda.',
      'Nuevo fiado crea otra operación de crédito para un cliente.',
    ],
  ),
  HelpArticle(
    id: 'debtor_debts',
    title: 'Fiados de un cliente',
    summary: 'Todos los fiados de un deudor: con saldo, pagados o todos.',
    category: HelpCategory.debts,
    keywords: ['fiados cliente', 'filtro pagados', 'con saldo'],
    bodyParagraphs: [
      'Al tocar un deudor ves cada fiado por separado con filtros Con saldo, Pagados o Todos.',
      'Si cobras todo con filtro Con saldo, la app puede cambiar a Todos para no dejar la lista vacía.',
      'Edita nombre y teléfono del deudor desde el icono de lápiz.',
    ],
  ),
  HelpArticle(
    id: 'create_debt',
    title: 'Nuevo fiado',
    summary: 'Mercancía fiada: baja stock al confirmar; no se edita después.',
    category: HelpCategory.debts,
    keywords: ['crear fiado', 'líneas fiado', 'confirmación', 'inventario'],
    bodyParagraphs: [
      'Busca al deudor escribiendo su nombre; al elegirlo el buscador se limpia. Usa + para crear uno nuevo si no existe.',
      'Agrega líneas con producto (mismo buscador desplegable), presentación, cantidad (− / +) y precio pactado.',
      'Antes de guardar verás un resumen con impacto en inventario (stock actual → proyectado).',
      'Al confirmar baja el stock; para más mercancía fiada crea otro fiado, no agregues líneas al guardado.',
    ],
  ),
  HelpArticle(
    id: 'debt_payments',
    title: 'Abonos y cierre de fiado',
    summary:
        'Registrar abono, pagar total y cierre contable sin doble descuento de stock.',
    category: HelpCategory.debts,
    keywords: ['abono', 'cobrar fiado', 'pagar total', 'cerrar'],
    bodyParagraphs: [
      'Con saldo pendiente usa Registrar abono: cuenta de ingreso y monto.',
      'Pagar total liquida el resto con la cuenta seleccionada.',
      'Al llegar a cero el fiado se cierra; el historial de ventas registra trazabilidad sin volver a descontar stock.',
    ],
  ),
  HelpArticle(
    id: 'debt_pdf_export',
    title: 'Exportar PDF de cuenta',
    summary:
        'Estado de cuenta del deudor con fiados abiertos (productos y abonos).',
    category: HelpCategory.debts,
    keywords: ['pdf fiado', 'estado cuenta', 'whatsapp', 'exportar'],
    bodyParagraphs: [
      'En la pantalla del deudor usa Exportar o Descargar PDF según dispositivo.',
      'Incluye fiados con saldo, productos, precios, abonos con fechas y resumen de montos.',
      'En móvil puedes compartir por WhatsApp u otra app; en web se descarga el archivo.',
    ],
  ),

  // —— Conceptos ——
  HelpArticle(
    id: 'stock_units',
    title: 'Stock en unidades',
    summary: 'El inventario siempre se guarda en unidades base del producto.',
    category: HelpCategory.concepts,
    keywords: ['unidades', 'stock', 'caja', 'sixpack', 'conversion'],
    bodyParagraphs: [
      'Cada producto tiene unidades base (por ejemplo unidades o gramos).',
      'Una venta o compra en caja o sixpack convierte a unidades según el factor configurado.',
      'Las tarjetas muestran desglose caja / sixpack / unidad además del total.',
    ],
  ),
  HelpArticle(
    id: 'presentations',
    title: 'Presentaciones de venta',
    summary: 'Unidad, caja u otras con factor de conversión al stock.',
    category: HelpCategory.concepts,
    keywords: ['presentación', 'sixpack', 'factor', 'litro'],
    bodyParagraphs: [
      'Cada producto define las presentaciones en las que se vende o compra.',
      'El factor indica cuántas unidades base representa una unidad de esa presentación.',
      'Los precios de cada presentación se configuran en el producto; ventas, compras y fiados leen esas presentaciones directamente.',
    ],
  ),
  HelpArticle(
    id: 'temperature',
    title: 'Temperatura fría o al clima',
    summary:
        'Precios distintos por variación cuando el producto lo tiene activo.',
    category: HelpCategory.concepts,
    keywords: ['fría', 'caliente', 'clima', 'temperatura', 'variación'],
    bodyParagraphs: [
      'Si el producto tiene dos temperaturas, al vender o fiar eliges fría o al clima.',
      'Los precios en inventario se muestran en columnas según esa variación.',
    ],
  ),
  HelpArticle(
    id: 'mixed_payment',
    title: 'Pago mixto efectivo y banco',
    summary: 'Dos tramos en cuentas distintas en una misma venta o compra.',
    category: HelpCategory.concepts,
    keywords: ['mixto', 'dos cuentas', 'tramos', 'split'],
    bodyParagraphs: [
      'Pago mixto significa parte en efectivo y parte en banco o transferencia, cada tramo en su cuenta.',
      'En compras la suma de tramos debe igualar el total; en ventas puedes confirmar con uno o dos tramos.',
      'En historial, si el detalle está solo en subcolección, la tarjeta puede decir Pago mixto · ver detalle.',
    ],
  ),
];
