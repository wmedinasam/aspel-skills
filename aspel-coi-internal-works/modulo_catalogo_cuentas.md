# Módulo Catálogo de cuentas

Cubre las cuentas contables, su código, su estructura y sus saldos por ejercicio. Lo usan [pólizas](modulo_polizas.md) (cuenta de cada partida) y [periodos y cierres](modulo_periodos_cierres.md) (traspaso de saldos).

## Tablas

Una tabla por ejercicio: `CUENTAS` + `AA` + `01` (ej. `CUENTAS2001` = 2020). Mismo patrón para `SALDOS` y `PRESUP`.

| Tabla | Descripción |
|---|---|
| CUENTAS`AA`01 | Catálogo de cuentas del ejercicio. Clave: `NUM_CTA`. Columnas: `STATUS`, `TIPO`, `NOMBRE`, `CTA_PAPA`, `CTA_RAIZ`, `NIVEL`, `CTA_COMP`, `NATURALEZA`, `DEPTSINO`, `BANDMULTI`, `BANDAJT` |
| SALDOS`AA`01 | Saldos por cuenta y ejercicio. Clave: `NUM_CTA`, `EJERCICIO`. `INICIAL` (saldo inicial), `CARGOnn` / `ABONOnn` (movimientos del periodo `nn`, `nn` = 01 a 14) y sus equivalentes en moneda extranjera (`CARGOEXnn`, `ABONOEXnn`) |
| PRESUP`AA`01 | Presupuesto por cuenta (`EJERCICIO`, `NUM_CTA`) |
| PRESUPDP`AA`01 | Presupuesto por cuenta y departamento (`EJERCICIO`, `NUM_CTA`, `DEPTO`) |
| CTAING01 | Cuentas de ingreso con tratamiento de IVA e ISR (`CUENTA`, `TIPO`, `IVADEFAULT`, `PORCENTAJEIVA`, `PORCENTAJEISR`, `INCLUYEIVA`) |
| CTARUB01 | Rubros de estados financieros (`RUBRO`, `CUENTA`, `SEGPAPA`) |
| CTATER01 | Cuentas de terceros (`CUENTA`) |

## Reglas

- **Código de cuenta**: `NUM_CTA` tiene 21 caracteres. El último carácter es el nivel (1 a 9). En esta empresa `NIVELACTU` = 5 y `DIGCTA1`..`DIGCTA5` = 1, 1, 1, 2, 3 dígitos por nivel. Los demás caracteres son ceros de relleno.
- **Tipo de cuenta**: `TIPO = 'D'` es cuenta de detalle (afectable, recibe partidas). `TIPO = 'A'` es acumulativa (agrupa a sus hijas por `CTA_PAPA` y no recibe partidas). En 2020: 537 cuentas `D` y 151 `A`.
- **Saldo de acumulativa**: es la suma de sus cuentas hijas directas. Verificado en 151 de 151 cuentas en 2020.
- **Saldo de detalle**: `CARGOnn` y `ABONOnn` son la suma de las partidas de `AUXILIAR` de ese periodo. Verificado en las 537 cuentas `D` de 2020.
- **Estatus**: `STATUS` = `A` (activa) en las 688 cuentas de 2020.
- **Naturaleza**: `NATURALEZA` = 0 en todas las cuentas de 2013 a 2020. El signo lo dan `DEBE_HABER` (`D`/`H`) de la partida, no esta columna.
- **Centros de costo**: `CCOSTOS` y `CGRUPOS` en las partidas no se usan en esta empresa (todas 0, catálogos vacíos).
- **Cuenta inexistente**: toda partida de 2020 apunta a una cuenta que existe en `CUENTAS2001`. No insertar partidas con cuentas fuera del catálogo.
