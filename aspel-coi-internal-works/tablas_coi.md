# Tablas comunes de Aspel COI

Verificado contra `COI60Empre01` (versión 6.0, empresa 01) y `esquema.csv`.

**Nombres de tabla**: las tablas de ejercicio llevan el año antes del sufijo de empresa. `POLIZAS2001` = pólizas del ejercicio 2020 de la empresa 01. El año va en 2 dígitos (`13` = 2013 ... `20` = 2020) y el sufijo `01` es la empresa. Las tablas sin año solo llevan el sufijo (`CONTROL01`, `FOLIOS01`).

**Ejercicios en esta base**: 2013 a 2020. Cada ejercicio tiene su juego de tablas `*13*` ... `*20*`.

**Campos libres**: esta base no tiene columnas `*_CLIB` ni `CAMPLIB*`. No hay campos libres que usar.

**Alcance actual**: solo empresa 01. `PARAMEMP04` existe en la base (IDEMP = 4) pero no se documenta aquí.

Las tablas de cada módulo están en su archivo `modulo_*.md` (ver [SKILL.md](SKILL.md)).

## Generales y catálogos

| Tabla | Columnas clave | Descripción |
|---|---|---|
| PARAMEMP01 | `IDEMP` (62 columnas) | Parámetros de la empresa: máscara de cuentas (`DIGCTA1`..`DIGCTA9`, `NIVELACTU`), `MESCIERRE`, `CCOSTOS`, `CGRUPOS`, `CTAIVA`, `CTABANCO`, datos fiscales |
| CONTROL01 | (9 contadores) | Contadores generales: `CTMONEDAS`, `CTDEPTOS`, `CTREGPOL`, `CCOSTOS`, `CGRUPOS`, etc. |
| MONEDAS01 | `MONEDA` | Monedas: `NOMBRE`, `PREFIJO`, `TIPOCAMBIO`, `MONTO` (2 filas en esta empresa) |
| HISTOR01 | `MONEDA`, `FECHA` | Historial de tipos de cambio (`TIPCAMBIO`) |
| INPC01 | `EJERCICIO` | Índice de precios por mes (`MES1`..`MES12`) |
| TIPOSPOL01 | `TIPO` | Tipos de póliza: `Aj`, `Dr`, `Eg`, `Ig`, `Pr` |
| FOLIOS01 | `TIPPOL`, `EJERCICIO` | Correlativos por tipo de póliza y ejercicio: `FOLIO01` enero ... `FOLIO12` diciembre, `FOLIO13` periodo 13 de cierre. `ASIG01`..`ASIG14` son para la asignación de presupuesto en `PRESUPDP` por departamento; esta empresa no la usa, por eso están en 0. Ver [reglas de integridad](reglas_integridad.md) |
| REGPOL01 | `TRANSACCIO` | Bitácora de operaciones sobre pólizas (`TIPOPOL`, `NUMPOL`, `FECHAPOL`, `OPERACION`, `STATUS`) |
| ADMPER01 | `PERIODO`, `EJERCICIO` | Estado de cada periodo (ver [periodos y cierres](modulo_periodos_cierres.md)) |
| DEPTOS01 | `DEPTO` | Departamentos (`DESCRIP`) |
| CCOSTOS01 | `ID` | Centros de costo (vacía en esta empresa) |
| CGRUPOS01 | `ID` | Grupos de costo (vacía en esta empresa) |
| CONCEPTO01 | `CONCEPTO` | Conceptos de póliza |
| RANGOS01 | `RANGO` | Rangos (`DESCRIP`) |
| RFCTER01 | `RFCIDFISC` | Terceros con RFC |
| TIPACTIV01 | `CLAVE` | Tipos de activo fijo (13 filas) |
