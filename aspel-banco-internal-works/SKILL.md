---
name: aspel-banco-internal-works
description: Usar cuando se consulte, desarrolle o integre con Aspel BANCO o su base de datos (BAN40EMPRE01): Movimientos Bancarios, Cuentas Bancarias, Conciliación Bancaria, Estados de Cuenta, Reportes Bancarios, etc.
metadata:
  version: "1.0.0"
---
# Aspel BANCO: funcionamiento interno

## Qué archivo leer
Leer solo los archivos de las filas que apliquen a la tarea:

| Si la tarea trata de... | Leer |
|---|---|
| Cuentas bancarias, saldo inicial, siguiente cheque, beneficiarios, formas de pago, monedas y tipos de cambio | [modulo_cuentas_bancarias.md](modulo_cuentas_bancarias.md) |
| Movimientos (cargos y abonos), conceptos, partidas, correlativos, cancelación | [modulo_movimientos.md](modulo_movimientos.md) |
| Conciliación bancaria, cortes, marca `REVISADO` | [modulo_conciliacion.md](modulo_conciliacion.md) |
| Enlaces con SAE y COI, parámetros de integración, CFDI (UUID) | [modulo_integracion.md](modulo_integracion.md) |
| Convención de nombres, tablas generales, campos libres | [tablas_banco.md](tablas_banco.md) |
| Claves, llaves foráneas, saldo, correlativos, cancelación | [reglas_integridad.md](reglas_integridad.md) |
| Columnas y tipos exactos (solo empresa 01) | Buscar la tabla en [esquema.csv](esquema.csv) (`grep '^MOVS02,' esquema.csv`), sin leerlo completo |

- **Si la tarea cruza módulos**, leer todos los implicados. Registrar un pago: movimientos + cuentas bancarias + integración (si se liga a SAE o COI).
- **Antes de INSERT, UPDATE o DELETE**, leer siempre [reglas_integridad.md](reglas_integridad.md), además de los módulos implicados.

## Instrucciones
1. Identificar el nombre de la base y el número de cuenta bancaria; si no se conocen, preguntar.
2. Asumir MS SQL Server.
3. No inventar tablas, columnas ni reglas: si no están documentadas, comprobarlas en [esquema.csv](esquema.csv) o en la base (`INFORMATION_SCHEMA.COLUMNS`), o preguntar.
4. Por ahora solo se trabaja con la empresa 01. La base BAN40EMPRE01 no tiene campos libres; si otra empresa los tiene, revisar su estructura antes de tocarla.

## Generalidades
- Se instala solo en Windows; en otro sistema operativo requiere una máquina virtual con Windows.
- No cuenta con API propia para conectarse a su base de datos.
- Los usuarios que pueden ingresar y operar Aspel BANCO no se guardan en la base de datos, se guardan en el sistema operativo Windows en una carpeta definida por el implementador de Aspel llamada DAC, dentro de esa carpeta hay una carpeta llamada Perfiles la cual contiene los perfiles de usuario encriptados, por lo que no hay tablas de usuarios ni contraseñas en la base de datos.
- Aspel BANCO es un sistema modular modalidad cliente-servidor, por lo que puede instalarse en un servidor (Windows) y conectarse desde varias estaciones de trabajo. La base de datos se encuentra en el servidor y las estaciones de trabajo se conectan a ella mediante red interna o VPN.

## Base de datos
- **Motor**: MS SQL Server.
- **Multiempresa**: hasta 99 empresas, cada una con su propia base de datos y tablas.
- **Nombre**: `BAN<VERSIÓN>EMPRE<EMPRESA>`. `BAN40EMPRE01` es la empresa 01 en la versión 4.0; `BAN40EMPRE02`, la 02 en la misma versión. El usuario puede cambiar este nombre.
- **Sufijo de tablas**: las tablas generales no llevan sufijo (`CTAS`, `COMD`, `BENEF`). Las tablas de movimientos llevan como sufijo de 2 dígitos el número de cuenta bancaria: `MOVS02`, `PARMOVS02` y `UUIDTIMBRES02` son de la cuenta 2. La empresa va solo en el nombre de la base.

## Reglas de seguridad

**Solo lectura por defecto.** No ejecutes `INSERT`, `UPDATE`, `DELETE` ni `TRUNCATE` directamente en las tablas de BANCO sin confirmación explícita del usuario. Un movimiento mal registrado descuadra el saldo y los correlativos.
**Validación de llaves y correlativos:** antes de sugerir cargas o importaciones, verifica que no existan conflictos de llave primaria (`NUM_REG` en `MOVS{NN}`, `NUM_REGP` en `PARMOVS{NN}`) y actualiza `CONTROLREGMOV` en la misma transacción. Ver [reglas_integridad.md](reglas_integridad.md).
**Saldo:** toda escritura debe mantener `CTAS.SALDO_INI` + Σ(`FACTOR` × `MONTO_TOT`) igual al saldo de la cuenta.
**Cancelación:** cambiar `STATUS` de `R` a `C`, nunca borrar el movimiento. Requiere confirmación.
**PROHIBIDO alterar el esquema de Aspel BANCO:**
   - Nunca crear, modificar o eliminar columnas, índices, triggers, vistas o llaves foráneas sobre las tablas nativas de Aspel (`*{EMP}` o `MOVS{NN}`), ya que esto rompe los procesos de reinstalación, traducción de archivos y actualización de versiones de Aspel.
   - Si una herramienta externa requiere persistir estados propios (ej. UUID, logs de sincronización, tokens), debe usar **campos libres nativos (`*_CLIB{EMP}`)** o una **base de datos/esquema separado**, nunca alterar tablas core. En BAN40EMPRE01 no hay campos libres, así que usar una base separada.
