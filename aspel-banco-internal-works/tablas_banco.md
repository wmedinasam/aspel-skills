# Tablas comunes de Aspel BANCO

Verificado contra `BAN40EMPRE01` (versión 4.0, empresa 01) y `esquema.csv`.

**Nombres de tabla**: las tablas generales no llevan sufijo (`CTAS`, `COMD`, `BENEF`). Las tablas de movimientos llevan como sufijo de 2 dígitos el número de cuenta bancaria: `MOVS02` es la cuenta 2. Ver [movimientos](modulo_movimientos.md). La empresa va solo en el nombre de la base (`BAN40EMPRE01`).

**Campos libres**: esta base no tiene columnas `*_CLIB` ni `CAMPLIB*`.

**Alcance actual**: solo la empresa 01 (`PARAMEMP`, 1 fila).

Las tablas de cada módulo están en su archivo `modulo_*.md` (ver [SKILL.md](SKILL.md)).

## Generales y catálogos

| Tabla | Clave | Descripción |
|---|---|---|
| PARAMEMP | `IDEMP` | Parámetros de la empresa (1 fila). Ver [integración](modulo_integracion.md) |
| CONTROL | (sin clave) | Contadores generales (1 fila), entre ellos `CTCTECONC`, último corte de conciliación |
| CONTROLREGMOV | `CUENTA` | Último `NUM_REG` de movimientos (`MOVIMIENTOS`) y de partidas (`PARTIDAS`) por cuenta |
| COMD | `CVE_CONCEP` | Conceptos de movimiento (44). Ver [movimientos](modulo_movimientos.md) |
| FORMPAGO | `NUM_REG` | Formas de pago: 1 Efectivo, 2 Cheque, 3 Transferencia, 4 Otros |
| MONEDA | `NUM_REG` | Monedas (9), con `TIPOCAMBIO` de referencia. La moneda 1 es quetzales (GTQ) |
| HISTOR | `MONEDA`, `FECHA` | Historial de tipos de cambio (1 593 filas) |
| SEMAFORO | (sin clave) | Tabla de 1 fila (`HISTANCE`) |
