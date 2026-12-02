---
name: aspel-coi-internal-works
description: "Usar cuando se consulte, desarrolle o integre con Aspel COI o su base de datos (COI80Empre01): movimientos contables, cuentas contables, catálogo de cuentas, pólizas, estados financieros, reportes contables, etc."
metadata:
  version: "1.0.0"
---

# Aspel COI: funcionamiento interno

## Qué archivo leer
Leer solo los archivos de las filas que apliquen a la tarea:

| Si la tarea trata de... | Leer |
|---|---|
| Catálogo de cuentas, cuentas afectables, naturaleza, saldos por cuenta | [modulo_catalogo_cuentas.md](modulo_catalogo_cuentas.md) |
| Pólizas, partidas o movimientos, tipos de póliza, cancelación | [modulo_polizas.md](modulo_polizas.md) |
| Ejercicios, periodos, saldos iniciales, cierres y aperturas, segmentos o centros de costo | [modulo_periodos_cierres.md](modulo_periodos_cierres.md) |
| Moneda, catálogos generales, convenciones de nombres | [tablas_coi.md](tablas_coi.md) |
| Cuadre, folios, claves, cancelación de documentos | [reglas_integridad.md](reglas_integridad.md) |
| Columnas y tipos exactos (solo empresa 01) | Buscar la tabla en [esquema.csv](esquema.csv) (`grep '^POLIZAS2001,' esquema.csv`), sin leerlo completo |

- **Si la tarea cruza módulos**, leer todos los implicados. Registrar una póliza: pólizas + catálogo de cuentas + periodos.
- **Antes de INSERT, UPDATE o DELETE**, leer siempre [reglas_integridad.md](reglas_integridad.md), además de los módulos implicados.

## Instrucciones
1. Identificar el nombre de la base y el sufijo de la empresa; si no se conocen, preguntar.
2. Asumir MS SQL Server.
3. No inventar tablas, columnas ni reglas: si no están documentadas, comprobarlas en [esquema.csv](esquema.csv) o en la base (`INFORMATION_SCHEMA.COLUMNS`), o preguntar.
4. Por ahora solo se trabaja con la empresa 01. La base COI60Empre01 no tiene campos libres; si otra empresa los tiene, revisar su estructura antes de tocarla.

## Generalidades
- Se instala solo en Windows; en otro sistema operativo requiere una máquina virtual con Windows.
- No cuenta con API propia para conectarse a su base de datos.
- Los usuarios que pueden ingresar y operar Aspel COI no se guardan en la base de datos, se guardan en el sistema operativo Windows en una carpeta definida por el implementador de Aspel llamada DAC, dentro de esa carpeta hay una carpeta llamada Perfiles la cual contiene los perfiles de usuario encriptados, por lo que no hay tablas de usuarios ni contraseñas en la base de datos.
- Aspel COI es un sistema modular modalidad cliente-servidor, por lo que puede instalarse en un servidor (Windows) y conectarse desde varias estaciones de trabajo. La base de datos se encuentra en el servidor y las estaciones de trabajo se conectan a ella mediante red interna o VPN.

## Base de datos
- **Motor**: MS SQL Server.
- **Multiempresa**: hasta 99 empresas, cada una con su propia base de datos y tablas.
- **Nombre**: `COI<versión>Empre<empresa>`. `COI60Empre01` es la empresa 01 en la versión 6.0; `COI60Empre02`, la 02 en la misma versión. El usuario puede cambiar este nombre.
- **Sufijo de tablas**: los 2 dígitos del número de empresa. En la empresa 01, cada tabla termina en `01`. Las tablas de ejercicio llevan además el año (2 dígitos) antes del sufijo: `POLIZAS2001` es el ejercicio 2020 de la empresa 01.

## Reglas de seguridad

**Solo lectura por defecto.** No ejecutes `INSERT`, `UPDATE`, `DELETE` ni `TRUNCATE` directamente en las tablas de COI sin confirmación explícita del usuario. Escribir pólizas sin respetar folios, saldos y cuadre corrompe la contabilidad. La base no tiene llaves foráneas ni triggers: la integridad la mantiene la aplicación COI.
**Validación de llaves y folios:** antes de sugerir cargas o importaciones, verifica que no existan conflictos de llave primaria. En `POLIZAS` y `AUXILIAR` la llave es `TIPO_POLI`, `NUM_POLIZ`, `PERIODO`, `EJERCICIO` (más `NUM_PART` en partidas). Ver [reglas_integridad.md](reglas_integridad.md).
**Cuadre:** no insertes una póliza descuadrada. Debe = haber exacto.
**Cancelación:** se hace con una póliza de contrapartida (montos con signo contrario, folio nuevo). Nunca borrar ni modificar la póliza original; la bitácora del sistema debe quedar completa.
**PROHIBIDO alterar el esquema de Aspel COI:**
   - Nunca crear, modificar o eliminar columnas, índices, triggers, vistas o llaves foráneas sobre las tablas nativas de Aspel (`*{EMP}`), ya que esto rompe los procesos de reinstalación, traducción de archivos y actualización de versiones de Aspel.
   - Si una herramienta externa requiere persistir estados propios (ej. UUID, logs de sincronización, tokens), debe usar **campos libres nativos (`*_CLIB{EMP}`)** o una **base de datos/esquema separado**, nunca alterar tablas core. En COI60Empre01 no hay campos libres, así que usar una base separada.
