# Módulo Cobra diarios

Préstamos en efectivo con interés fijo (mensual) o variable (devengo diario), desembolso desde cuenta financiera, abonos con acreditación en cuenta y export PDF.

## Colecciones

- `loan_borrowers` — deudores (nombre, dirección, teléfono, geo opcional, `operator_user_id`)
- `daily_loans` — cabecera del préstamo
- `daily_loans/{id}/installments` — plan de cuotas
- `daily_loans/{id}/payments` — abonos

## Rutas

- `/daily_lending` — listado
- `/borrower_loans/:borrowerId` — préstamos del deudor
- `/daily_loan_create/:borrowerId` — nuevo préstamo
- `/daily_loan/:loanId` — detalle y abonos

## Permiso

`access_daily_lending` en `users/{uid}.permissions` (dueño siempre tiene acceso).

## Cálculo

- **Fijo:** `interés = capital × (%/100) × meses` (`días ÷ 30` si plazo en días)
- **Variable:** devengo diario `saldo × (%/100/30) × días` desde último evento

Ver `lib/core/utils/financial/daily_loan_calculator.dart`.

## Diseño Stitch (mockups)

Exportar y refinar UI: [`docs/stitch_daily_lending/README.md`](stitch_daily_lending/README.md) — prompts en [`docs/stitch_daily_lending/DEEPSEEK_DESIGN_BRIEF.md`](stitch_daily_lending/DEEPSEEK_DESIGN_BRIEF.md).
