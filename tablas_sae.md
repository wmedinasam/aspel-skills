# Tablas de Aspel SAE

Los nombres van sin sufijo. Agregar los 2 dígitos de la empresa (`CLIE` → `CLIE01`). Las columnas citadas están comprobadas en `esquema.csv` (empresa 01). **[POR VERIFICAR]** indica que la tabla o columna existe, pero su significado o uso no está confirmado.

**Campos libres (`*_CLIB`)**: por defecto traen al menos 3 de texto y 3 numéricos. El usuario puede agregar más (texto, numérico, fecha o lógico), así que el tipo y el significado de cada `CAMPLIBn` varían entre empresas.

**Clave de documento**: encabezado por `TIP_DOC` + `CVE_DOC`; partida por `CVE_DOC` + `NUM_PAR`.

**Alcance actual**: solo empresa 01. Los campos libres varían entre empresas; antes de trabajar con otra, revisar su estructura.

## Generales
| Tabla | Descripción |
|---|---|
| MONED | Monedas y tipos de cambio (`NUM_MONED`, `TCAMBIO`) |

## Clientes y cuentas por cobrar
| Tabla | Descripción |
|---|---|
| CLIE | Clientes. Clave: `CLAVE` |
| CLIE_CLIB | Campos libres de clientes |
| CUEN_M | Encabezado de cuentas por cobrar. Cliente: `CVE_CLIE`; concepto: `NUM_CPTO`; signo: `SIGNO` |
| CUEN_DET | Detalle de cuentas por cobrar. Clave: `ID_MOV` |
| CONC | Conceptos de cuentas por cobrar (`NUM_CPTO`, `SIGNO`) **[POR VERIFICAR]** |
| INFCLI | Datos de clientes de mostrador (`MOSTR`), clave `CVE_INFO` = `DAT_MOSTR`: nombre, dirección, RFC y régimen fiscal |
| INFENVIO | Dirección de envío distinta a la de `CLIE01`, clave `CVE_INFO` = `DAT_ENVIO` (solo si `DAT_ENVIO` ≠ 0): nombre, dirección, guía y paquetería. No tiene teléfono ni correo |

## Proveedores y cuentas por pagar
| Tabla | Descripción |
|---|---|
| PROV | Proveedores. Clave: `CLAVE` |
| PROV_CLIB | Campos libres de proveedores |
| PAGA_M | Encabezado de cuentas por pagar |
| PAGA_DET | Detalle de cuentas por pagar |
| CONP | Conceptos de cuentas por pagar (`NUM_CPTO`, `SIGNO`) **[POR VERIFICAR]** |

## Inventarios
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

## Catálogos y fiscal
| Tabla | Descripción |
|---|---|
| VEND | Vendedores (`CVE_VEND`) |
| IMPU | Esquemas de impuestos (`CVE_ESQIMPU`) |
| CFDI | Comprobantes fiscales: `UUID`, `XML_DOC`, `FECHA_CANCELA`, `MOTIVO_CANC` |
| CFDI_REL | Relación entre CFDI: `UUID`, `TIP_REL`, `CVE_DOC`, `CVE_DOC_REL` |
| TBLCONTROL | Último consecutivo por tabla (`ID_TABLA`, `ULT_CVE`) **[POR VERIFICAR]** |

## Ventas
| Documento | Encabezado | Partidas | Libres de encabezado | Libres de partidas |
|---|---|---|---|---|
| Cotización | FACTC | PAR_FACTC | FACTC_CLIB | PAR_FACTC_CLIB |
| Pedido | FACTP | PAR_FACTP | FACTP_CLIB | PAR_FACTP_CLIB |
| Remisión | FACTR | PAR_FACTR | FACTR_CLIB | PAR_FACTR_CLIB |
| Factura | FACTF | PAR_FACTF | FACTF_CLIB | PAR_FACTF_CLIB |
| Devolución | FACTD | PAR_FACTD | FACTD_CLIB | PAR_FACTD_CLIB |

`TIP_DOC` en ventas (mayúscula): `C` = cotización (FACTC), `P` = pedido (FACTP), `R` = remisión (FACTR), `F` = factura (FACTF), `D` = devolución (FACTD). Otras letras **[POR VERIFICAR]**.

Las partidas de venta usan `PXS` como cantidad (**[POR VERIFICAR]** significado).

| Tabla | Descripción |
|---|---|
| FOLIOSF | Folios de documentos de venta: `TIP_DOC`, `FOLIODESDE`, `FOLIOHASTA`, `ULT_DOC` (último folio, lo actualiza SAE), `SERIE`, `AUTOANIO` |
| OBS_DOCF | Observaciones de documentos de venta y de sus partidas |
| DOCTOSIGF | Enlace partida a partida entre documentos de venta (`TIP_DOC`, `CVE_DOC`, `PARTIDA`, `TIP_DOC_E`, `CVE_DOC_E`, `PART_E`, `CANT_E`) **[POR VERIFICAR]** convención |

## Compras
| Documento | Encabezado | Partidas | Libres de encabezado | Libres de partidas |
|---|---|---|---|---|
| Compra | COMPC | PAR_COMPC | COMPC_CLIB | PAR_COMPC_CLIB |
| Orden de compra | COMPO | PAR_COMPO | COMPO_CLIB | PAR_COMPO_CLIB |
| Recepción **[POR VERIFICAR]** | COMPR | PAR_COMPR | COMPR_CLIB | PAR_COMPR_CLIB |
| Requisición **[POR VERIFICAR]** | COMPQ | PAR_COMPQ | COMPQ_CLIB | PAR_COMPQ_CLIB |
| Devolución | COMPD | PAR_COMPD | COMPD_CLIB | PAR_COMPD_CLIB |

`TIP_DOC` en compras va en **minúscula**: `c` = compra (COMPC), `o` = orden de compra (COMPO), `d` = devolución (COMPD), `r` = recepción (COMPR), `q` = requisición (COMPQ). Las partidas de compra usan `PXR` como cantidad (**[POR VERIFICAR]** significado).

| Tabla | Descripción |
|---|---|
| FOLIOSC | Folios de documentos de compra (`TIP_DOC`, `ULT_DOC`, `SERIE`, `AUTOANIO`) |
| OBS_DOCC | Observaciones de documentos de compra y de sus partidas |
| DOCTOSIGC | Enlace entre documentos de compra **[POR VERIFICAR]** convención |
