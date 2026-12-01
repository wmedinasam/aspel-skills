# Módulo Inventarios

Cubre productos, existencias, almacenes, movimientos, lotes y kits, y qué documentos mueven inventario.
Se cruza con [ventas](modulo_ventas.md) y [compras](modulo_compras.md) (documentos que mueven inventario).

## Tablas

| Tabla | Descripción |
|---|---|
| INVE | Productos. Clave: `CVE_ART`. Existencia total: `EXIST`. Pendientes por surtir: `PEND_SURT`. Costo promedio: `COSTO_PROM` |
| INVE_CLIB | Campos libres de inventarios |
| ALMACENES | Almacenes |
| MULT | Existencias por almacén (`CVE_ART`, `CVE_ALM`, `EXIST`) |
| MINVE | Movimientos de inventario. Clave: `CVE_ART`, `ALMACEN`, `NUM_MOV`. Concepto: `CVE_CPTO`; signo: `SIGNO`; folio: `CVE_FOLIO` |
| CONM | Conceptos de movimiento de inventario (`CVE_CPTO`, `TIPO_MOV`, `SIGNO`) |
| LTPD | Lotes y pedimentos de productos |
| KITS | Componentes de kits: `CVE_ART` (kit), `CVE_PROD` (componente), `CANTIDAD` |

## Efecto en inventario
| Documento | Mueve inventario | Nota |
|---|---|---|
| Cotización | No | |
| Pedido | No | Actualiza `PEND_SURT` en `INVE01` |
| Remisión | Sí, salida | |
| Factura directa, o desde cotización o pedido | Sí, salida | |
| Factura desde remisión | No | La remisión ya hizo el movimiento; no duplicarlo |
| Devolución de venta con productos | Sí, entrada | |
| Devolución de venta enlazada a factura, solo con servicios | No | Ajuste de precio: afecta solo la cuenta por cobrar del cliente |
| Devolución de compra | Sí, salida | |

- Existencia total: `INVE01.EXIST`. Por almacén: `MULT01.EXIST`.
- Cada movimiento queda en `MINVE01` con `CVE_CPTO` (concepto en `CONM01`), `SIGNO` y `CVE_FOLIO`.
- **Cuentas y departamentos de COI**: si la empresa usa la [integración de compras con COI](modulo_integracion_coi.md), hay artículos de servicio que son cuentas contables y almacenes mayores a 500 que son departamentos. Sus filas en `MULT01` son cuentas autorizadas por departamento, no existencias, y no tienen `MINVE01`. Excluirlas de los reportes de existencias, sin tratarlas como error ni borrarlas.
- **Movimiento de inventario**: `MINVE01` por `CVE_ART`, `ALMACEN` y `NUM_MOV`.
