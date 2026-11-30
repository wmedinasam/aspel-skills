# Reglas de integridad de Aspel BANCO

Reglas de los movimientos bancarios. Verificadas contra `BAN40EMPRE01`. Las propias de cada módulo están en su `modulo_*.md`.

## Protocolo de escritura
Aplicar antes de todo INSERT, UPDATE o DELETE:

1. Confirmar empresa, base de datos y número de cuenta bancaria (sufijo de `MOVS`, `PARMOVS` y `UUIDTIMBRES`).
2. Comprobar tablas y columnas en `INFORMATION_SCHEMA.COLUMNS` o en `esquema.csv`.
3. Consultar triggers de la tabla destino (`SELECT * FROM sys.triggers WHERE parent_id = OBJECT_ID('TABLA')`).
4. Si ni este archivo ni los módulos implicados cubren la operación, detenerse y preguntar. No inferir la regla.
5. Mostrar el SQL y pedir confirmación.
6. Ejecutar en una transacción con rollback ante cualquier error, primero en una copia de la base.

## Llaves y claves foráneas
| Tabla | Clave primaria |
|---|---|
| CTAS, BENEF, FORMPAGO, MONEDA | `NUM_REG` |
| MOVS{NN} | `NUM_REG` |
| PARMOVS{NN} | `NUM_REGP` |
| CTECONC | `NUM_REG`, `NUM_CTA` |
| UUIDTIMBRES{NN} | `NUM_REGU` |
| COMD | `CVE_CONCEP` |

Claves foráneas: `PARMOVS{NN}.NUM_MOV` → `MOVS{NN}.NUM_REG` y `UUIDTIMBRES{NN}.NUM_REGP` → `PARMOVS{NN}.NUM_REGP`. Hay 4 claves foráneas en total (para cuentas 01 y 02).

## Saldo
`CTAS.SALDO_INI` + Σ(`FACTOR` × `MONTO_TOT`) = saldo de la cuenta. Un movimiento que no respete el `FACTOR` de su concepto descuadra el saldo.

## Correlativos
- Movimientos y partidas: `CONTROLREGMOV`, por cuenta.
- Cortes de conciliación: `CONTROL.CTCTECONC`.
- Cheques: `CTAS.SIG_CHEQUE`.
No insertar sin actualizar el correlativo correspondiente en la misma transacción.

## Cancelación
Cambiar `STATUS` de `R` a `C`. Nunca borrar el movimiento. Requiere confirmación.

## Campos libres
Esta base no tiene campos libres (`*_CLIB` ni `CAMPLIB*`).
