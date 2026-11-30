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

- **Notas de crédito en FEL**: se guardan como devoluciones en el módulo de Ventas.
- **Cliente `MOSTR`**: cliente genérico interno, ya creado, para vender a quien no está registrado. Si el cliente está registrado, conviene usar su clave para un mejor control.
