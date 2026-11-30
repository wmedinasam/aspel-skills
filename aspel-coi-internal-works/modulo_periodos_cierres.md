# Módulo Ejercicios, periodos y cierres

Cubre ejercicios y periodos contables, el estado de cada periodo, el traspaso de saldos entre ejercicios y los centros de costo. Se cruza con [pólizas](modulo_polizas.md) (periodo de cada póliza) y con el [catálogo de cuentas](modulo_catalogo_cuentas.md) (saldos por periodo).

## Tablas

| Tabla | Descripción |
|---|---|
| ADMPER01 | Estado de cada periodo y ejercicio. Clave: `PERIODO`, `EJERCICIO`. Columnas: `CERRADO`, `ORDENADO`, `REQTRASP`, `CTPOLIZAS` |
| SALDOS`AA`01 | Saldos iniciales (`INICIAL`) y movimientos por periodo (ver [catálogo de cuentas](modulo_catalogo_cuentas.md)) |
| CCOSTOS01, CGRUPOS01 | Centros de costo y grupos de costo (vacías en esta empresa) |

## Reglas

- **Periodos**: 1 a 12 son los meses. El periodo 13 es un periodo extra al final del año, para cierres contables y cuadres. El periodo 14 no se usa. En 2020 solo hay periodos 1 a 11 en `ADMPER01`.
- **Estado del periodo**: `CERRADO` = 1 es cerrado y `CERRADO` = 0 es abierto. En 2020, los periodos 1 a 10 están cerrados y el 11 está abierto.
- **Traspaso de saldos**: el saldo inicial del ejercicio siguiente es el saldo final del anterior. `INICIAL` (ejercicio `n+1`) = `INICIAL` (ejercicio `n`) + suma de `CARGOnn` − suma de `ABONOnn` (periodos 01 a 14). Verificado: 688 de 688 cuentas, de 2019 a 2020.
- **No insertar en periodos cerrados**: no escribir pólizas en un periodo con `CERRADO` = 1 sin confirmación.
- **Centros de costo**: no se usan en esta empresa. No asignar `CCOSTOS` ni `CGRUPOS` en partidas sin confirmar primero que el catálogo tenga datos.
