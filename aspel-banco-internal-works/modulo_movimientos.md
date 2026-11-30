# Módulo Movimientos y conceptos

Cubre los movimientos bancarios (cargos y abonos) de cada cuenta, sus partidas, sus conceptos y la cancelación. Se cruza con [cuentas bancarias](modulo_cuentas_bancarias.md) (saldo), con [conciliación](modulo_conciliacion.md) (marca `REVISADO`) y con [integración](modulo_integracion.md) (enlaces con SAE y COI).

## Flujo y documentos

- **Movimiento**: un registro en `MOVS{NN}` por cada cargo o abono de la cuenta `NN`. Clave: `NUM_REG`.
- **Concepto**: cada movimiento tiene un `CVE_CONCEP` de `COMD`. `COMD.TIPO` es `CARGO` (20 conceptos) o `ABONO` (24).
- **Signo**: `FACTOR` = -1 para conceptos `CARGO` y +1 para conceptos `ABONO`. Verificado en los 174 movimientos de la cuenta 2.
- **Partidas**: un movimiento puede tener partidas en `PARMOVS{NN}`, enlazadas por `NUM_MOV` = `NUM_REG`. En esta base, 22 movimientos tienen partidas y en todos la suma de `MONTO_DOC` es igual a `MONTO_TOT`.
- **Cancelación**: `STATUS` = `R` es registrado (vigente) y `C` es cancelado. El movimiento no se borra.

## Tablas

| Tabla | Descripción |
|---|---|
| MOVS{NN} | Movimientos de la cuenta `NN`. Clave: `NUM_REG`. Columnas clave: `CVE_CONCEP`, `FECHA`, `F_COBRO`, `MONTO_TOT`, `MONTO_EXT`, `MONEDA`, `T_CAMBIO`, `FACTOR`, `FORMAPAGO`, `STATUS`, `REF1`, `REF2`, `NUM_CHEQUE`, `CLPV`, `REVISADO`, `ASOCIADO`, `ACT_SAE`, `NUM_POL`, `TIP_POL`, `FECHA_POL`, `TRANS_COI`, `CONC_SAE` (más columnas de integración, ver [integración](modulo_integracion.md)) |
| PARMOVS{NN} | Partidas de un movimiento. Clave: `NUM_REGP`. `NUM_MOV` apunta a `MOVS{NN}.NUM_REG`. Columnas: `CVE_CONCEP`, `MONTO_DOC`, `MONTO_IVA`, `MONTO_EXT`, `ORDEN`, `DOCTO`, `PART_CLPV`, `PART_CTA_CONTAB_ASOC` |
| COMD | Conceptos de movimiento. Clave: `CVE_CONCEP`. Columnas: `TIPO`, `CONCEP`, `CONCEPSAE`, `CTA_CONTAB`, `ESTADO`, `IVA`, `CLASIFICACION`, `PLANTILLA` |
| CONTROLREGMOV | Último correlativo por cuenta. Clave: `CUENTA`. Columnas: `MOVIMIENTOS`, `PARTIDAS`, `UUIDS` |

## Reglas

- **Correlativos**: el siguiente `NUM_REG` de movimientos es `CONTROLREGMOV.MOVIMIENTOS` + 1; el de partidas es `PARTIDAS` + 1. Verificado en la cuenta 2: 187 y 25, iguales al máximo de `MOVS02.NUM_REG` y `PARMOVS02.NUM_REGP`.
- **Cancelar**: cambiar `STATUS` de `R` a `C`, nunca borrar el registro. Requiere confirmación.
- **Póliza COI**: `NUM_POL` y `TIP_POL` apuntan a una póliza de COI. Ver [integración](modulo_integracion.md).
