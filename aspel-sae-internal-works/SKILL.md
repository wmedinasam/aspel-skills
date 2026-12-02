---
name: aspel-sae-internal-works
description: "Usar cuando se consulte, desarrolle o integre con Aspel SAE o su base de datos (SAE80Empre01, CLIE01, FACTF01, INVE01...): ventas, compras, inventarios, clientes, proveedores, cuentas por cobrar (CxC), cuentas por pagar (CxP) o integración de compras con COI."
metadata:
  version: "1.0.0"
---
# Aspel SAE: funcionamiento interno

## Qué archivo leer
Leer solo los archivos de las filas que apliquen a la tarea:

| Si la tarea trata de... | Leer |
|---|---|
| Cotización, pedido, remisión, factura, devolución de venta, FEL/CFDI, vendedores (`FACT*`, `FOLIOSF`, `DOCTOSIGF`) | [modulo_ventas.md](modulo_ventas.md) |
| Requisición, orden, recepción, compra, devolución de compra (`COMP*`, `FOLIOSC`, `DOCTOSIGC`) | [modulo_compras.md](modulo_compras.md) |
| Productos, existencias, almacenes, kits, lotes (`INVE`, `MULT`, `MINVE`) | [modulo_inventarios.md](modulo_inventarios.md) |
| Clientes, `MOSTR`, saldos por cobrar (`CLIE`, `CUEN_*`, `CONC`) | [modulo_clientes_cxc.md](modulo_clientes_cxc.md) |
| Proveedores, saldos por pagar (`PROV`, `PAGA_*`, `CONP`) | [modulo_proveedores_cxp.md](modulo_proveedores_cxp.md) |
| Cuentas de COI como artículos, departamentos como almacenes (501, 502...), póliza de compras | [modulo_integracion_coi.md](modulo_integracion_coi.md) |
| Moneda, impuestos, campos libres, convenciones de nombres | [tablas_sae.md](tablas_sae.md) |
| Enlaces, folios, cantidades parciales, estado o cancelación de documentos | [reglas_integridad.md](reglas_integridad.md) |
| Consecutivos (`TBLCONTROL`) e `ID_TABLA` | [tblcontrol_ids.md](tblcontrol_ids.md) |
| Columnas y tipos exactos (solo empresa 01) | Buscar la tabla en [esquema.csv](esquema.csv) (`grep '^FACTF01,' esquema.csv`), sin leerlo completo |

- **Si la tarea cruza módulos**, leer todos los implicados. Facturar: ventas + inventarios + clientes/CxC. Comprar: compras + inventarios + proveedores/CxP. Contabilizar compras: compras + integración con COI + skill `aspel-coi-internal-works`.
- **Antes de INSERT, UPDATE o DELETE**, leer siempre [reglas_integridad.md](reglas_integridad.md), además de los módulos implicados.

## Instrucciones
1. Identificar el nombre de la base y el sufijo de la empresa; si no se conocen, preguntar.
2. Asumir MS SQL Server salvo que se indique otro motor.
3. No inventar tablas, columnas ni reglas: si no están documentadas, comprobarlas en el esquema o preguntar.
4. Por ahora solo se trabaja con la empresa 01. Los campos libres (`*_CLIB`) varían entre empresas, así que antes de tocar otra revisar su estructura.

## Generalidades
- Sistema de administración empresarial que solo se instala en Windows; en otro sistema operativo requiere una máquina virtual con Windows.
- Módulos: Ventas, Compras, Inventarios, Clientes y cuentas por cobrar, Proveedores y cuentas por pagar. Hay tablas propias de cada módulo y tablas compartidas.
- No cuenta con API propia para conectarse a su base de datos.
- Los usuarios que pueden ingresar y operar Aspel SAE no se guardan en la base de datos, se guardan en el sistema operativo Windows en una carpeta definida por el implementador de Aspel llamada DAC, dentro de esa carpeta hay una carpeta llamada Perfiles la cual contiene los perfiles de usuario encriptados, por lo que no hay tablas de usuarios ni contraseñas en la base de datos.
- Aspel SAE es un sistema modular modalidad cliente-servidor, por lo que puede instalarse en un servidor (Windows) y conectarse desde varias estaciones de trabajo. La base de datos se encuentra en el servidor y las estaciones de trabajo se conectan a ella mediante por red interna o vpn.

## Base de datos
- **Motor**: MS SQL Server por defecto. También puede usar Paradox (versiones 4.0 y 4.6) o Firebird (versión 5.0 en adelante).
- **Multiempresa**: hasta 99 empresas, cada una con su propia base de datos y tablas.
- **Nombre**: `SAE<versión>Empre<empresa>`. `SAE80Empre01` es la empresa 01 en la versión 8.0; `SAE90Empre02`, la 02 en la 9.0. El usuario puede cambiar este nombre.
- **Sufijo de tablas**: los 2 dígitos del número de empresa. En la empresa 01, `CLIE` es `CLIE01`.

## Reglas de seguridad

**solo lectura por defecto** Nuna ejecutes `INSERT`, `UPDATE`, `DELETE` ni `TRUNCATE` directamente en las tablas de SAE sin confirmación explícita del usuario. Las inserciones directas sin actualizar tablas de control (`TBLCONTROL{EMP}`, `FOLIOSF{EMP}`) corrompen la integridad referencial.
**Validación de llaves y folios:** Antes de sugerir cargas o importaciones, verifica que no existan conflictos de llave primaria (ej. `CVE_DOC` en encabezados o `NUM_PAR` en partidas).
**Precisión en claves:** Las claves de clientes (`CLAVE`) y proveedores en SAE suelen llevar espacios rellenos a la izquierda hasta completar 10 caracteres (ej. `'         1'`). Considera `LTRIM(RTRIM(CLAVE))` en las consultas.
**PROHIBIDO alterar el esquema de Aspel SAE:**
   - Nunca crear, modificar o eliminar columnas, índices, triggers, vistas o llaves foráneas sobre las tablas nativas de Aspel (`*{EMP}`), ya que esto rompe los procesos de reinstalación, traducción de archivos y actualización de versiones de Aspel.
   - Si una herramienta externa requiere persistir estados propios (ej. UUID de FEL, logs de sincronización, tokens), debe usar **campos libres nativos (`*_CLIB{EMP}`)** o una **base de datos/esquema separado**, nunca alterar tablas core o esperar a que te indique si el usuario ha creado campos libres para guardar esa información.
