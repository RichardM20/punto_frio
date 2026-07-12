# Módulo Cobra diarios

Préstamos en efectivo con plan de cuotas, desembolso desde cuenta financiera, abonos con acreditación en cuenta y export PDF.

**Última revisión:** julio 2026 (abonos libres, recalculo de cuotas pendientes, tope de cuotas por transacción Firestore, pruebas de estrés, botón PDF en resumen).

## Colecciones

- `loan_borrowers` — deudores (nombre, dirección, teléfono, geo opcional, `operator_user_id`)
- `daily_loans` — cabecera del préstamo
- `daily_loans/{id}/installments` — plan de cuotas (capital + interés por fila)
- `daily_loans/{id}/payments` — abonos

## Rutas

- `/daily_lending` — listado de deudores
- `/borrower_loans/:borrowerId` — préstamos del deudor
- `/daily_loan_create/:borrowerId` — nuevo préstamo
- `/daily_loan/:loanId` — detalle y abonos

## Permiso

`access_daily_lending` en `users/{uid}.permissions` (dueño siempre tiene acceso). Ayudante ve solo deudores/préstamos con su `operator_user_id`.

## Formulario — nuevo préstamo

### Modos de monto

| Modo UI | Enum | Comportamiento |
|---------|------|----------------|
| **Por porcentaje** | `DailyLoanAmountInputMode.principal` | Usuario indica capital a prestar + % por cuota + plazo. |
| **Sin porcentaje** | `DailyLoanAmountInputMode.totalDue` | Usuario indica **total a cobrar**; no se muestra campo de %; interés 0; el total es capital y se reparte en cuotas iguales. |

### Plazo y cuotas

- Selector **Plazo:** Diario / Semanal / Quincenal / Mensual (`DailyLoanTermUnit`).
- Un solo campo numérico: **N días / semanas / quincenas / meses**.
- **Número de cuotas = N** (1 cuota por unidad de plazo). No hay campo aparte de «número de cuotas».
- **Tope de cuotas:** `DailyLendingFirestoreService.maxInstallmentCount` = **366** (≈ un año de cuotas diarias). Firestore limita cada transacción a **500 escrituras**; `createLoan` y `registerPayment` escriben ~N cuotas + docs auxiliares en una sola transacción. Si el plazo supera el tope, `createLoan` rechaza con `ValidationFailure` antes de abrir la transacción.

### Cuenta de desembolso

- `CreateLoanController` preselecciona la **primera cuenta activa** del catálogo (`FinancialAccountsController.accounts`) si el usuario no elige otra.

### Tipo de interés (eliminado en UI)

- Ya no existe selector Fijo / Variable en creación.
- Préstamos nuevos persisten `interest_mode: fixed` en Firestore.
- Préstamos **legacy** con `interest_mode: variable` siguen cobrándose con devengo diario en `registerPayment` (`DailyLoanCalculator.variableAccruedInterestCop`).

## Cálculo (`DailyLoanCalculator`)

Fuente: `lib/core/utils/financial/daily_loan_calculator.dart`.

### Interés por cuota (modo por porcentaje)

- **Interés de cada cuota** = `capital_prestado × (% / 100)` — siempre sobre el **capital original**, no sobre saldo pendiente.
- **Capital de cada cuota** = reparto uniforme del principal (`splitCopEvenly`).
- **Total cuota** = capital cuota + interés cuota (constante en todas las cuotas salvo redondeo COP en la última fila de capital).

**Ejemplo:** 500.000 COP, 10 %, 5 meses → 5 cuotas de 100.000 + 50.000 = **150.000** cada una; total a cobrar **750.000**.

Plazo diario/semanal/quincenal/mensual usa la misma regla de interés por cuota; solo cambian fechas de vencimiento (`termDays`: días = N, semanas = N×7, quincenas = N×15, meses = N×30).

### Modo sin porcentaje

- `interestRatePercent = 0`.
- Total ingresado = capital desembolsado; cuotas = reparto igual del total sin línea de interés en preview/detalle (`amount_input_mode: total_due`, `hideInterestBreakdown`).

### Persistencia del plan

- Cada fila en `installments` guarda `capital_cop`, `interest_cop`, `total_cop`, `is_estimated: false` (plan definitivo, no estimado).

## Detalle del préstamo y abonos

- **Loading:** `LoanDetailLoadingView` (skeleton); reutilizado en listado de préstamos del deudor.
- **Cuota sugerida:** `daily_loan_installment_utils.dart` — reparte `paid_amount_cop` secuencialmente; fila actual tappable; el formulario muestra la cuota sugerida como referencia.
- **Abonos libres:** el dueño puede registrar un monto mayor o menor que la cuota sugerida, hasta el saldo pendiente total. Tras cada abono, `registerPayment` recalcula y persiste los montos de las cuotas pendientes (`buildPendingInstallmentAmountUpdates`).
- **Cierre automático:** si el abono iguala el saldo pendiente, el préstamo pasa a `paid` en la misma acción de pago.
- **UI de pago:** sheet/modal con campo editable de monto y cuenta de ingreso. Botones en detalle: **Pagar cuota** (cuota sugerida) y **Pagar préstamo** (saldo total prefijado). Un solo botón **Pagar cuota** dentro del formulario.
- **PDF en detalle:** botón **Descargar PDF** / **Exportar PDF** en la tarjeta de resumen junto al saldo pendiente (ya no en el AppBar).
- **Abonos parciales:** UI muestra PARCIAL / pagado en verde según abonos acumulados.
- **`PaymentMethodAccountSelector`:** al cambiar método, preselecciona primera cuenta válida del tipo.

## Listado Cobra diarios

- Búsqueda por nombre, teléfono y dirección del deudor (`DailyLendingController` + `DailyLendingBorrowerSearchField`).

## PDF

- `DailyLoanStatementPdfBuilder` — estado de cuenta (`export_daily_loan_statement_pdf.dart`).
- Tabla unificada **Estado de pagos** (reemplaza plan de cuotas y abonos por separado): una fila por cuota con columnas **Fecha cuota**, **Cuota**, **Interés %** (si el préstamo no es modo «Por total»), **Fecha abono** (con hora), **Abono** y **Saldo pendiente** decreciente.
- Reparto de abonos calculado en `buildDailyLoanStatementScheduleRows` (`daily_loan_statement_schedule_utils.dart`): abonos cronológicos aplicados en orden de cuota; la fecha de abono es la del último pago que afectó esa cuota.
- Fila final con **Total abonado** y **Saldo pendiente**; nota: `Saldo pendiente = Total del préstamo - abonos acumulados`.

## UI compartida (inputs)

- `CustomTextField`, `PriceInputField` y `CustomDropdownHideUnderline` usan **`fillColor: AppDesignColors.surface`** y borde `outlineVariant` (radio 8) para alineación visual en formularios del módulo.

## Tests

- `test/daily_loan_calculator_test.dart` — interés por cuota (ej. 500k / 10 % / 5 cuotas), derivación capital desde total, `splitCopEvenly`.
- `test/daily_loan_installment_utils_test.dart` — cuota sugerida, validación de abonos libres y recalculo de cuotas pendientes.
- `test/daily_lending_register_payment_fake_firestore_test.dart` — abono libre, recalculo persistido y cierre del préstamo.
- `test/daily_lending_stress_fake_firestore_test.dart` — estrés con 366 cuotas, rechazo sobre el tope, 60 abonos secuenciales sin drift y liquidación en un solo abono sobre préstamo de 200 cuotas.
- `test/daily_loan_statement_schedule_utils_test.dart` — reparto cuota+abono+saldo para PDF.
- `test/daily_loan_statement_pdf_test.dart` — generación de PDF de estado de cuenta.

## Diseño Stitch (mockups)

Exportar y refinar UI: [`docs/stitch_daily_lending/README.md`](stitch_daily_lending/README.md) — prompts en [`docs/stitch_daily_lending/DEEPSEEK_DESIGN_BRIEF.md`](stitch_daily_lending/DEEPSEEK_DESIGN_BRIEF.md).
