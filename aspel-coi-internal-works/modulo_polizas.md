# Módulo Pólizas y movimientos

Cubre las pólizas contables, sus partidas (movimientos) y la bitácora de operaciones. Se cruza con el [catálogo de cuentas](modulo_catalogo_cuentas.md) (cuenta de cada partida) y con [periodos y cierres](modulo_periodos_cierres.md) (periodo de cada póliza).

## Flujo y documentos

- **Tipos de póliza** (`TIPOSPOL01`): `Aj`, `Dr`, `Eg`, `Ig`, `Pr`. En 2020: `Dr` 31 pólizas, `Eg` 10, `Ig` 1, `Pr` 1, `Aj` 0.
- **Póliza**: encabezado en `POLIZAS`, con sus partidas en `AUXILIAR`. Se identifican por `TIPO_POLI` + `NUM_POLIZ` + `PERIODO` + `EJERCICIO`.
- **Partida**: se identifica por la póliza + `NUM_PART`. `NUM_PART` es el número de partida dentro de la póliza.
- **Periodos**: 1 a 12 son los meses. El periodo 13 es un periodo extra al final del año, para cierres contables y cuadres; en 2013 a 2019 tiene 1 o 2 pólizas por ejercicio. El periodo 14 no se usa.

## Tablas

Una tabla por ejercicio: nombre + `AA` + `01`.

| Tabla | Descripción |
|---|---|
| POLIZAS`AA`01 | Encabezado de pólizas. Clave: `TIPO_POLI`, `NUM_POLIZ`, `PERIODO`, `EJERCICIO`. Columnas: `FECHA_POL`, `CONCEP_PO`, `NUM_PART`, `CONTABILIZ`, `LOGAUDITA`, `NUMPARCUA`, `TIENEDOCUMENTOS`, `PROCCONTAB`, `ORIGEN` |
| AUXILIAR`AA`01 | Partidas. Clave: `TIPO_POLI`, `NUM_POLIZ`, `NUM_PART`, `PERIODO`, `EJERCICIO`. Columnas: `NUM_CTA`, `FECHA_POL`, `CONCEP_PO`, `DEBE_HABER` (`D` o `H`), `MONTOMOV`, `NUMDEPTO`, `TIPCAMBIO`, `CONTRAPAR`, `ORDEN`, `CCOSTOS`, `CGRUPOS` |
| REGPOL01 | Bitácora de operaciones sobre pólizas (458 registros). Clave: `TRANSACCIO` |
| DESIET01, OPEIET01, OPETER01 | Tablas de pólizas para IETU y operaciones de terceros (sin uso documentado en esta skill) |

## Reglas

- **Cuadre**: en cada póliza, la suma de `MONTOMOV` con `DEBE_HABER = 'D'` debe ser igual a la suma con `'H'`. Verificado: 0 pólizas descuadradas de 2013 a 2020.
- **Partidas sin póliza**: toda partida de 2020 tiene su encabezado en `POLIZAS2001`. Verificado: 0 huérfanas.
- **Folio**: el número de póliza es consecutivo por tipo, periodo y ejercicio. El último folio usado está en `FOLIOS01` (ver [reglas de integridad](reglas_integridad.md)). Verificado en 2020: los folios no tienen huecos.
- **Cancelación**: se hace con una póliza de contrapartida, con los mismos montos y signo contrario, que se registra en la bitácora de movimientos del sistema. La póliza original no se borra ni se modifica. La contrapartida toma un folio nuevo.
- **Contabilizada**: `CONTABILIZ` = `S` en las 43 pólizas de 2020.
