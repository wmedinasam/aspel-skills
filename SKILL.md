---
name: aspel-sae-internal-works
description: "Usar cuando se consulte, desarrolle o integre con Aspel SAE o su base de datos (SAE80Empre01, CLIE01, FACTF01, INVE01...): ventas, compras, inventarios, clientes, proveedores, cuentas por cobrar (CxC) o cuentas por pagar (CxP)."
---
# Aspel SAE: funcionamiento interno

## Qué archivo leer
- **Nombres de tablas o cualquier consulta SQL**: [tablas_sae.md](tablas_sae.md).
- **Columnas y tipos exactos**: [esquema.csv](esquema.csv) (solo empresa 01 por ahora).
- **Enlaces, efecto en inventario y siempre antes de INSERT, UPDATE o DELETE**: [reglas_integridad.md](reglas_integridad.md).
- **Consecutivos (`TBLCONTROL`) y `ID_TABLA` por tabla**: [tblcontrol_ids.md](tblcontrol_ids.md).

## Instrucciones
1. Identificar el nombre de la base y el sufijo de la empresa; si no se conocen, preguntar.
2. Asumir MS SQL Server salvo que se indique otro motor.
3. No inventar tablas, columnas ni reglas: si no están documentadas, comprobarlas en el esquema o preguntar.
4. Por ahora solo se trabaja con la empresa 01. Los campos libres (`*_CLIB`) varían entre empresas, así que antes de tocar otra revisar su estructura.

## Generalidades
- Sistema de administración empresarial que solo se instala en Windows; en otro sistema operativo requiere una máquina virtual con Windows.
- Módulos: Ventas, Compras, Inventarios, Clientes y cuentas por cobrar, Proveedores y cuentas por pagar. Hay tablas propias de cada módulo y tablas compartidas.
- No cuenta con API propia para conectarse a su base de datos.
- Facturación electrónica (FEL) y complementos fiscales: se integran con el módulo de Ventas, pero no hay tablas propias de FEL, la facturación electrónica integrada en el sistema solamente se hace para MX, para otros países se requiere un sistema externo que consuma la información de SAE y genere los XML/JSON correspondientes y enviarlos a un GFACE (proveedor encargado de firmar los documentos electrónicos) y enviarlos a SAT, DGII o Hacienda segun el país.
- Las autorizaciones de Ordenes de Compra no vienen nativas del sistema, se requiere un sistema externo que consuma la información de SAE  y desde un Frontend autorice las ordenes, actualmente lo que se hace es que al guardar una Orden de Compra se desarrolló un trigger AFTER INSERT que hace update a la columna BLOQ='S' de la tabla COMPO para bloquear el documento y no pueda enlazarse a un documento de compra hasta que se autorice desde el sistema externo, una vez autorizado se hace un update a la columna BLOQ='N' para permitir enlazarlo a un documento de compra.
- Los usuarios que pueden ingresar y operar Aspel SAE no se guardan en la base de datos, se guardan en el sistema operativo Windows en una carpeta definida por el implementador de Aspel llamada DAC, dentro de esa carpeta hay una carpeta llamada Perfiles la cual contiene los perfiles de usuario encriptados, por lo que no hay tablas de usuarios ni contraseñas en la base de datos.

## Base de datos
- **Motor**: MS SQL Server por defecto. También puede usar Paradox (versiones 4.0 y 4.6) o Firebird (versión 5.0 en adelante).
- **Multiempresa**: hasta 99 empresas, cada una con su propia base de datos y tablas.
- **Nombre**: `SAE<versión>Empre<empresa>`. `SAE80Empre01` es la empresa 01 en la versión 8.0; `SAE90Empre02`, la 02 en la 9.0. El usuario puede cambiar este nombre.
- **Sufijo de tablas**: los 2 dígitos del número de empresa. En la empresa 01, `CLIE` es `CLIE01`.

## Reglas de negocio
**Flujo de venta**: alta del cliente → alta del producto → documento de venta (cotización, pedido, remisión o factura) → pago.

| Documento | Propósito |
|---|---|
| Cotización | Propuesta de venta |
| Pedido | Solicitud de venta |
| Remisión | Entrega de productos al cliente (envío) |
| Factura | Cobro de productos al cliente |
| Devolución de venta | El cliente devuelve productos o, si solo incluye servicios y está enlazada a una factura, se ajusta el precio |


**Flujo de compra**: alta del proveedor → alta del producto → documento de compra (orden de compra, requisición o compra) → cobro.
| Documento | Propósito |
|---|---|
| Orden de compra | Propuesta de compra pendiente de autorización|
| Requisición | Solicitud de compra |
| Compra | Documento de compra final |
| Devolución de compra | Se devuelven productos al proveedor |

**solo lectura por defecto** Nuna ejecutes `INSERT`, `UPDATE`, `DELETE` ni `TRUNCATE` directamente en las tablas de SAE sin confirmación explícita del usuario. Las inserciones directas sin actualizar tablas de control (`TBLCONTROL{EMP}`, `FOLIOSF{EMP}`) corrompen la integridad referencial.
**Validación de llaves y folios:** Antes de sugerir cargas o importaciones, verifica que no existan conflictos de llave primaria (ej. `CVE_DOC` en encabezados o `NUM_PAR` en partidas).
**Precisión en claves:** Las claves de clientes (`CLAVE`) y proveedores en SAE suelen llevar espacios rellenos a la izquierda hasta completar 10 caracteres (ej. `'         1'`). Considera `LTRIM(RTRIM(CLAVE))` en las consultas.
**PROHIBIDO alterar el esquema de Aspel SAE:**
   - Nunca crear, modificar o eliminar columnas, índices, triggers, vistas o llaves foráneas sobre las tablas nativas de Aspel (`*{EMP}`), ya que esto rompe los procesos de reinstalación, traducción de archivos y actualización de versiones de Aspel.
   - Si una herramienta externa requiere persistir estados propios (ej. UUID de FEL, logs de sincronización, tokens), debe usar **campos libres nativos (`*_CLIB{EMP}`)** o una **base de datos/esquema separado**, nunca alterar tablas core o esperar a que te indique si el usuario ha creado campos libres para guardar esa información.

- **Notas de crédito en FEL**: se guardan como devoluciones en el módulo de Ventas.
- **Cliente `MOSTR`**: cliente genérico interno, ya creado, para vender a quien no está registrado. Si el cliente está registrado, conviene usar su clave para un mejor control.
