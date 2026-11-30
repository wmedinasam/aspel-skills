# Módulo Ventas

Cubre cotizaciones, pedidos, remisiones, facturas, devoluciones de venta, FEL/CFDI y vendedores.
Se cruza con [inventarios](modulo_inventarios.md) (movimientos), [clientes y CxC](modulo_clientes_cxc.md) (cliente y saldo) y [reglas comunes](reglas_integridad.md) (folios, enlaces, parciales, cancelación).

## Flujo y documentos

**Flujo de venta**: alta del cliente → alta del producto → documento de venta (cotización, pedido, remisión o factura) → pago.

| Documento | Propósito |
|---|---|
| Cotización | Propuesta de venta |
| Pedido | Solicitud de venta |
| Remisión | Entrega de productos al cliente (envío) |
| Factura | Cobro de productos al cliente |
| Devolución de venta | El cliente devuelve productos o, si solo incluye servicios y está enlazada a una factura, se ajusta el precio |

## Tablas

| Documento | Encabezado | Partidas | Libres de encabezado | Libres de partidas |
|---|---|---|---|---|
| Cotización | FACTC | PAR_FACTC | FACTC_CLIB | PAR_FACTC_CLIB |
| Pedido | FACTP | PAR_FACTP | FACTP_CLIB | PAR_FACTP_CLIB |
| Remisión | FACTR | PAR_FACTR | FACTR_CLIB | PAR_FACTR_CLIB |
| Factura | FACTF | PAR_FACTF | FACTF_CLIB | PAR_FACTF_CLIB |
| Devolución | FACTD | PAR_FACTD | FACTD_CLIB | PAR_FACTD_CLIB |

`TIP_DOC` en ventas (mayúscula): `C` = cotización (FACTC), `P` = pedido (FACTP), `R` = remisión (FACTR), `F` = factura (FACTF), `D` = devolución (FACTD). Otras letras **[POR VERIFICAR]**.

Las partidas de venta usan `PXS` para la cantidad pendiente por surtir.

| Tabla | Descripción |
|---|---|
| FOLIOSF | Folios de documentos de venta: `TIP_DOC`, `FOLIODESDE`, `FOLIOHASTA`, `ULT_DOC` (último folio, lo actualiza SAE), `SERIE`, `AUTOANIO` |
| OBS_DOCF | Observaciones de documentos de venta y de sus partidas |
| DOCTOSIGF | Enlace partida a partida entre documentos de venta. `CANT_E` = cantidad aplicada en el documento actual. Ver «Cantidades parciales» en [reglas_integridad.md](reglas_integridad.md) |
| VEND | Vendedores (`CVE_VEND`) |
| CFDI | Comprobantes fiscales: `UUID`, `XML_DOC`, `FECHA_CANCELA`, `MOTIVO_CANC` solo lo usa MX |
| CFDI_REL | Relación entre CFDI: `UUID`, `TIP_REL`, `CVE_DOC`, `CVE_DOC_REL` solo lo usa MX |

## Cadena de venta

- Cadena de venta: Cotización → Pedido → Remisión → Factura.
- La factura puede ser directa o venir de una cotización, un pedido o una remisión.
- La cotización es el único documento sin documento previo enlazado.

## Facturación electrónica (FEL)

- Facturación electrónica (FEL) y complementos fiscales: se integran con el módulo de Ventas, pero no hay tablas propias de FEL, la facturación electrónica integrada en el sistema solamente se hace para MX, para otros países se requiere un sistema externo que consuma la información de SAE y genere los XML/JSON correspondientes y enviarlos a un GFACE (proveedor encargado de firmar los documentos electrónicos) y enviarlos a SAT, DGII o Hacienda segun el país.
- **Notas de crédito en FEL**: se guardan como devoluciones en el módulo de Ventas.
- Documentos timbrados: la cancelación fiscal queda en `CFDI.FECHA_CANCELA` y `CFDI.MOTIVO_CANC`. **[POR VERIFICAR]** si cancelar un CFDI cambia el documento.

## Cliente de mostrador (`MOSTR`) y dirección de envío
- `DAT_MOSTR` (entero) del encabezado de venta guarda un `CVE_INFO`.
- Documentos con `MOSTR`: los datos del cliente están en `INFCLI01` (nombre, dirección, RFC y régimen fiscal), con clave `DAT_MOSTR` = `CVE_INFO`.
- `DAT_ENVIO` (entero) del encabezado indica la dirección de envío:
  - `DAT_ENVIO` = 0: el envío va a la dirección registrada en `CLIE01`.
  - `DAT_ENVIO` ≠ 0: el usuario indicó en Aspel SAE una dirección distinta. Se guarda en `INFENVIO01` con clave `CVE_INFO` = `DAT_ENVIO`.
