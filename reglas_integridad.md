# Reglas de integridad de Aspel SAE

Reglas comunes a varios módulos. Las propias de cada uno están en su `modulo_*.md`; el efecto en inventario, en [modulo_inventarios.md](modulo_inventarios.md).

## Protocolo de escritura
Aplicar antes de todo INSERT, UPDATE o DELETE:

1. Confirmar empresa, base de datos y sufijo de tablas.
2. Comprobar tablas y columnas en `INFORMATION_SCHEMA.COLUMNS` (SQL Server) o en `esquema.csv`.
3. Consultar triggers de la tabla destino (`SELECT * FROM sys.triggers WHERE parent_id = OBJECT_ID('TABLA')`). Un trigger puede modificar inventarios o saldos sin que el SQL lo muestre.
4. Si ni este archivo ni los módulos implicados cubren la operación (folios, cancelaciones, costos, CxC/CxP...), detenerse y preguntar. No inferir la regla.
5. Mostrar el SQL y pedir confirmación.
6. Ejecutar en una transacción con rollback ante cualquier error, primero en una copia de la base.

## Claves y llaves
- **Documento**: encabezado por `TIP_DOC` + `CVE_DOC`; partida por `CVE_DOC` + `NUM_PAR`. `TIP_DOC` en ventas (mayúscula): `C` = cotización, `P` = pedido, `R` = remisión, `F` = factura, `D` = devolución. En compras va en minúscula: `c`, `o`, `d`, `r`, `q`. Al filtrar compras, usar la letra exacta.
- **Cliente o proveedor en documentos**: `CVE_CLPV` (encabezado de venta y compra).  que coincida con `CLIE01.CLAVE` o `PROV01.CLAVE`.

## Enlaces entre documentos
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

## Cancelación
- Encabezados: `STATUS` indica el estado del documento:
  - `C` = cancelado
  - `E` = emitido
  - `O` = original: emitido que aún no se imprime desde el sistema
- `FECHA_CANCELA` guarda la fecha de cancelación.

## Folios
- Folios de venta: `FOLIOSF`. Folios de compra: `FOLIOSC`. Campos: `TIP_DOC`, `FOLIODESDE`, `FOLIOHASTA`, `ULT_DOC`, `SERIE`, `AUTOANIO`.
- El encabezado guarda `SERIE`, `FOLIO` y `AUTOANIO`.
- SAE actualiza `ULT_DOC` cada vez que se ingresa un documento nuevo desde el sistema.
- Una inserción desde fuera de Aspel SAE (SQL directo) **siempre** debe actualizar `ULT_DOC` a mano, en la misma transacción que el INSERT. Si no, el folio choca con la integridad de SAE.
- No reutilizar folios.

## Campos libres
- Leer la estructura de cada `*_CLIB` de la empresa antes de usar un `CAMPLIBn`. El tipo puede variar.

## TABLA TBLCONTROL
- ID_TABLA = 67 (BITA01): Si una herramienta externa inserta movimientos que SAE audita (como cancelaciones, cambios de precios o movimientos al inventario), debe incrementar ULT_CVE donde ID_TABLA = 67 e insertar el registro correspondiente en BITA01 con ese CVE_BITA para no romper la bitácora del sistema.

- ID_TABLA = 75 (INTCOI01): Nunca modificar ni reutilizar CVE_INTCOI manualmente; es el puente de contabilización hacia Aspel COI.

- Bloqueo transaccional: Al obtener el siguiente consecutivo de TBLCONTROL01, el código generado por el agente siempre debe hacerlo dentro de una transacción con hint de bloqueo (UPDATE TBLCONTROL01 WITH (UPDLOCK, ROWLOCK) SET ULT_CVE = ULT_CVE + 1 OUTPUT INSERTED.ULT_CVE WHERE ID_TABLA = @IdTabla) para evitar colisiones si un usuario opera SAE al mismo tiempo.
