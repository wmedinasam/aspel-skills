# Reglas de integridad de Aspel SAE

## Protocolo de escritura
Aplicar antes de todo INSERT, UPDATE o DELETE:

1. Confirmar empresa, base de datos y sufijo de tablas.
2. Comprobar tablas y columnas en `INFORMATION_SCHEMA.COLUMNS` (SQL Server) o en `esquema.csv`.
3. Consultar triggers de la tabla destino (`SELECT * FROM sys.triggers WHERE parent_id = OBJECT_ID('TABLA')`). Un trigger puede modificar inventarios o saldos sin que el SQL lo muestre.
4. Si este archivo no cubre la operación (folios, cancelaciones, costos, CxC/CxP...), detenerse y preguntar. No inferir la regla.
5. Mostrar el SQL y pedir confirmación.
6. Ejecutar en una transacción con rollback ante cualquier error, primero en una copia de la base.

## Claves y llaves
- **Documento**: encabezado por `TIP_DOC` + `CVE_DOC`; partida por `CVE_DOC` + `NUM_PAR`. `TIP_DOC` en ventas (mayúscula): `C` = cotización, `P` = pedido, `R` = remisión, `F` = factura, `D` = devolución. En compras va en minúscula: `c`, `o`, `d`, `r`, `q`. Al filtrar compras, usar la letra exacta.
- **Cliente o proveedor en documentos**: `CVE_CLPV` (encabezado de venta y compra).  que coincida con `CLIE01.CLAVE` o `PROV01.CLAVE`.
- **Cliente en cuentas por cobrar**: `CUEN_M01.CVE_CLIE`.  que coincida con `CLIE01.CLAVE`.
- **Movimiento de inventario**: `MINVE01` por `CVE_ART`, `ALMACEN` y `NUM_MOV`.

## Enlaces entre documentos
- Cadena de venta: Cotización → Pedido → Remisión → Factura.
- La factura puede ser directa o venir de una cotización, un pedido o una remisión.
- La cotización es el único documento sin documento previo enlazado.
- No se puede eliminar un documento que tiene un documento enlazado.
- En el encabezado: `ENLAZADO`, `TIP_DOC_ANT` + `DOC_ANT` (documento previo) y `TIP_DOC_SIG` + `DOC_SIG` (documento siguiente).  cuál lado guarda cada dato.
- Por partida: `DOCTOSIGF` (ventas) y `DOCTOSIGC` (compras). Ambas tienen la misma estructura.

## Cantidades parciales
- Cada fila de `DOCTOSIGF` enlaza una partida de un documento con una partida de otro documento.
- `CANT_E` = cantidad que se aplica en el documento actual.
- En la partida origen, la cantidad que no se ha aplicado queda en `PXS` (ventas) o `PXR` (compras).
- Invariante: suma de `CANT_E` de los enlaces desde una partida origen + su `PXS` o `PXR` = cantidad original de esa partida.
- Ejemplo: pedido de 10 uni de PR001 (`PXS` = 10). Factura de 5: fila con `CANT_E` = 5, `PXS` del pedido queda en 5. Segunda factura de 5 enlazada al mismo pedido: segunda fila con `CANT_E` = 5, `PXS` queda en 0. Dos filas con `CANT_E` = 5 suman 10.
- `PARTIDA` = partida origen (del documento anterior). `PART_E` = partida del documento nuevo que la enlaza.
- Una inserción desde fuera de Aspel SAE debe restar `CANT_E` de `PXS`/`PXR` de la partida origen en la misma transacción que el INSERT, igual que con `ULT_DOC`. No dejar `PXS`/`PXR` negativo.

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

## Cancelación
- Encabezados: `STATUS` indica el estado del documento:
  - `C` = cancelado
  - `E` = emitido
  - `O` = original: emitido que aún no se imprime desde el sistema
- `FECHA_CANCELA` guarda la fecha de cancelación.
- Documentos timbrados: la cancelación fiscal queda en `CFDI.FECHA_CANCELA` y `CFDI.MOTIVO_CANC`. **[POR VERIFICAR]** si cancelar un CFDI cambia el documento.

## Folios
- Folios de venta: `FOLIOSF`. Folios de compra: `FOLIOSC`. Campos: `TIP_DOC`, `FOLIODESDE`, `FOLIOHASTA`, `ULT_DOC`, `SERIE`, `AUTOANIO`.
- El encabezado guarda `SERIE`, `FOLIO` y `AUTOANIO`.
- SAE actualiza `ULT_DOC` cada vez que se ingresa un documento nuevo desde el sistema.
- Una inserción desde fuera de Aspel SAE (SQL directo) **siempre** debe actualizar `ULT_DOC` a mano, en la misma transacción que el INSERT. Si no, el folio choca con la integridad de SAE.
- No reutilizar folios.

## Cliente de mostrador (`MOSTR`) y dirección de envío
- `DAT_MOSTR` (entero) del encabezado de venta guarda un `CVE_INFO`.
- Documentos con `MOSTR`: los datos del cliente están en `INFCLI01` (nombre, dirección, RFC y régimen fiscal), con clave `DAT_MOSTR` = `CVE_INFO`.
- `DAT_ENVIO` (entero) del encabezado indica la dirección de envío:
  - `DAT_ENVIO` = 0: el envío va a la dirección registrada en `CLIE01`.
  - `DAT_ENVIO` ≠ 0: el usuario indicó en Aspel SAE una dirección distinta. Se guarda en `INFENVIO01` con clave `CVE_INFO` = `DAT_ENVIO`.

## Campos libres
- Leer la estructura de cada `*_CLIB` de la empresa antes de usar un `CAMPLIBn`. El tipo puede variar.

## TABLA TBLCONTROL
- ID_TABLA = 67 (BITA01): Si una herramienta externa inserta movimientos que SAE audita (como cancelaciones, cambios de precios o movimientos al inventario), debe incrementar ULT_CVE donde ID_TABLA = 67 e insertar el registro correspondiente en BITA01 con ese CVE_BITA para no romper la bitácora del sistema.

- ID_TABLA = 75 (INTCOI01): Nunca modificar ni reutilizar CVE_INTCOI manualmente; es el puente de contabilización hacia Aspel COI.

- Bloqueo transaccional: Al obtener el siguiente consecutivo de TBLCONTROL01, el código generado por el agente siempre debe hacerlo dentro de una transacción con hint de bloqueo (UPDATE TBLCONTROL01 WITH (UPDLOCK, ROWLOCK) SET ULT_CVE = ULT_CVE + 1 OUTPUT INSERTED.ULT_CVE WHERE ID_TABLA = @IdTabla) para evitar colisiones si un usuario opera SAE al mismo tiempo.

