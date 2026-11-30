# Módulo Cuentas bancarias

Cubre las cuentas bancarias de la empresa, su saldo inicial, el siguiente número de cheque y los beneficiarios. Se cruza con [movimientos](modulo_movimientos.md) (todo movimiento pertenece a una cuenta) y con [conciliación](modulo_conciliacion.md) (saldo de corte).

## Tablas

| Tabla | Descripción |
|---|---|
| CTAS | Cuentas bancarias (2 filas en esta base). Clave: `NUM_REG`. Columnas: `NUM_CTA`, `STATUS`, `BANCO`, `SUCURSAL`, `MONEDA`, `CTA_CONTAB`, `DIA_CORTE`, `SIG_CHEQUE`, `FECH_APER`, `CLABE`, `PLAZA`, `CVE_BANCO`, `NOMBRE_CTA`, `SALDO_INI`, `ESBANCOEXT` |
| BENEF | Beneficiarios de pagos (5 filas). Clave: `NUM_REG`. Columnas: `NOMBRE`, `RFC`, `CTA_CONTAB`, `TIPO`, `BANCO`, `SUCURSAL`, `CUENTA`, `CLABE`, `ESBANCOEXT`, `BANCODESC` |
| FORMPAGO | Formas de pago. Clave: `NUM_REG` |
| MONEDA | Monedas. Clave: `NUM_REG` |
| HISTOR | Tipos de cambio históricos por moneda y fecha |

## Reglas

- **Cuenta en uso**: en esta base la cuenta 2 es la única con movimientos (`STATUS` = 1). La cuenta 1 está vacía (`STATUS` = 0). Cada tabla `MOVS{NN}` corresponde a la cuenta `NN`.
- **Saldo actual**: `CTAS.SALDO_INI` + suma de `FACTOR` × `MONTO_TOT` de los movimientos de la cuenta. Verificado en la cuenta 2: 36 077.13, igual al `SALDO` del último corte de [conciliación](modulo_conciliacion.md).
- **Siguiente cheque**: `CTAS.SIG_CHEQUE` es el número del próximo cheque. En la cuenta 2 vale 5 y el mayor `NUM_CHEQUE` registrado es 4.
- **Moneda de la cuenta**: `CTAS.MONEDA` apunta a `MONEDA.NUM_REG`. Los movimientos de esta base están todos en la moneda 1 (GTQ).
- **Formas de pago**: `FORMPAGO` describe las formas de pago. El valor exacto que guarda cada movimiento en `MOVS.FORMAPAGO` no tiene un mapeo confirmado; no asumirlo.
