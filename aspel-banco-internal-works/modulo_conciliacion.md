# Módulo Conciliación bancaria

Cubre los cortes de conciliación de cada cuenta y la marca de revisión de cada movimiento. Se cruza con [movimientos](modulo_movimientos.md) y [cuentas bancarias](modulo_cuentas_bancarias.md).

## Tablas

| Tabla | Descripción |
|---|---|
| CTECONC | Cortes de conciliación (73 filas). Clave: `NUM_REG`, `NUM_CTA`. Columnas: `FECHA_REG`, `FECHA_INICIO`, `FECHA_FIN`, `TOT_CARGOS`, `TOT_ABONOS`, `SALDO` |
| MOVAUX | Auxiliar de conciliación (sin filas en esta base). Clave: `NUM_REG` |
| MOVAUX2 | Relación de auxiliar con movimiento (sin filas en esta base). Clave: `NUM_CTA`, `NUM_MOV_AUX`, `NUM_REG_MOV` |

## Reglas

- **Corte**: cada fila de `CTECONC` es un corte de una cuenta, con su rango `FECHA_INICIO` a `FECHA_FIN` y su `SALDO`. El último corte de la cuenta 2 termina el 2020-10-31 con saldo 36 077.13, igual al saldo calculado de sus movimientos.
- **Marca de revisión**: `MOVS.REVISADO` guarda el `NUM_REG` del corte en el que se revisó el movimiento. En esta base, 173 de 174 movimientos tienen marca y el otro es el único con `REVISADO` = 0.
- **Fechas fuera de rango**: en 4 movimientos la fecha queda antes del inicio del corte que los revisó (por ejemplo, un movimiento de enero revisado en un corte de marzo). Por eso el rango de fechas no es una regla estricta.
- **Correlativo**: el siguiente `NUM_CTECONC` es `CONTROL.CTCTECONC` + 1. Hoy vale 77, igual al máximo de `CTECONC.NUM_REG`.
