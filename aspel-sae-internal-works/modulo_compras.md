# Módulo Compras

Cubre requisiciones, órdenes de compra, recepciones, compras y devoluciones de compra.
Se cruza con [inventarios](modulo_inventarios.md) (movimientos), [proveedores y CxP](modulo_proveedores_cxp.md) (proveedor y saldo) y [reglas comunes](reglas_integridad.md) (folios, enlaces, parciales, cancelación).

## Flujo y documentos

**Flujo de compra**: alta del proveedor → alta del producto → documento de compra (orden de compra, requisición o compra) → cobro.
| Documento | Propósito |
|---|---|
| Orden de compra | Propuesta de compra pendiente de autorización|
| Requisición | Solicitud de compra |
| Compra | Documento de compra final |
| Devolución de compra | Se devuelven productos al proveedor |

## Autorización de órdenes de compra

- Las autorizaciones de Ordenes de Compra no vienen nativas del sistema, se requiere un sistema externo que consuma la información de SAE  y desde un Frontend autorice las ordenes, actualmente lo que se hace es que al guardar una Orden de Compra se desarrolló un trigger AFTER INSERT que hace update a la columna BLOQ='S' de la tabla COMPO para bloquear el documento y no pueda enlazarse a un documento de compra hasta que se autorice desde el sistema externo, una vez autorizado se hace un update a la columna BLOQ='N' para permitir enlazarlo a un documento de compra.

## Cadena de compra

- Cadena de compra: Orden de compra → Requisición → Recepción → Compra.
- La orden de compra es el único documento sin documento previo enlazado.
- Solo afectan inventario las recepciones y las compras. Si una compra viene de una recepción, la compra ya no afecta inventario, para que el movimiento no se haga dos veces.
- Las partidas de servicio no afectan inventario en la recepción ni en la compra.
- Las devoluciones de compra solo pueden enlazar recepciones o compras.

## Cuentas contables en las partidas

Si la empresa usa la [integración con COI](modulo_integracion_coi.md), la partida puede ser una cuenta contable (`CVE_ART`) con su departamento (`NUM_ALM` - 500). Esa combinación debe existir en `MULT`.

## Tablas

| Documento | Encabezado | Partidas | Libres de encabezado | Libres de partidas |
|---|---|---|---|---|
| Compra | COMPC | PAR_COMPC | COMPC_CLIB | PAR_COMPC_CLIB |
| Orden de compra | COMPO | PAR_COMPO | COMPO_CLIB | PAR_COMPO_CLIB |
| Recepción  | COMPR | PAR_COMPR | COMPR_CLIB | PAR_COMPR_CLIB |
| Requisición  | COMPQ | PAR_COMPQ | COMPQ_CLIB | PAR_COMPQ_CLIB |
| Devolución | COMPD | PAR_COMPD | COMPD_CLIB | PAR_COMPD_CLIB |

`TIP_DOC` en compras va en **minúscula**: `c` = compra (COMPC), `o` = orden de compra (COMPO), `d` = devolución (COMPD), `r` = recepción (COMPR), `q` = requisición (COMPQ). Las partidas de compra usan `PXR` para la cantidad pendiente.

| Tabla | Descripción |
|---|---|
| FOLIOSC | Folios de documentos de compra (`TIP_DOC`, `ULT_DOC`, `SERIE`, `AUTOANIO`) |
| OBS_DOCC | Observaciones de documentos de compra y de sus partidas |
| DOCTOSIGC | Enlace partida a partida entre documentos de compra. Misma estructura que `DOCTOSIGF` |
