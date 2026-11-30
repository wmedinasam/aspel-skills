# TBLCONTROL: ID_TABLA por tabla

`TBLCONTROL01` guarda el último consecutivo (`ULT_CVE`) de cada tabla, indexado por `ID_TABLA`. Solo empresa 01. Sin sufijo en los nombres de tabla; agregar `01`.

**Verificación**: "Confirmado" = `ULT_CVE` coincide exactamente con el `MAX()` de la columna clave de esa tabla (consulta de solo lectura, SAE80Empre01). "[POR VERIFICAR]" = solo coincide el número de filas o el valor no coincide exacto.

## Confirmados

| ID_TABLA | Tabla | Columna comparada | ULT_CVE | Módulo |
|---|---|---|---|---|
| 6 | CONP | `NUM_CPTO` | 38 | Cuentas por pagar |
| 14 | IMPU | `CVE_ESQIMPU` | 11 | Catálogos y fiscal |
| 20 | CUEN_DET (observaciones) | `CVE_OBS` | 55474 | Cuentas por cobrar |
| 21 | OPAGA | `CVE_OBS` | 198 | Cuentas por pagar |
| 44 | MINVE | `NUM_MOV` | 1192192 | Inventarios |
| 48 | LTPD | `REG_LTPD` | 53752 | Inventarios |
| 49 | OLTPD | `CVE_OBS` | 16 | Inventarios |
| 51 | AUTORIZAC | `CVE_AUT` | 304 | General |
| 52 | OCLI | `CVE_OBS` | 288 | Clientes |
| 54 | OINVE | `CVE_OBS` | 1 | Inventarios |
| 55 | OMINVE | `CVE_OBS` | 9400 | Inventarios |
| 56 | OBS_DOCF | `CVE_OBS` | 97156 | Ventas |
| 57 | OBS_DOCC | `CVE_OBS` | 43239 | Compras |
| 58 | INFCLI | `CVE_INFO` | 7433 | Clientes (mostrador `MOSTR`) |
| 61 | AFACT | `CVE_AFACT` | 384 | General |
| 62 | BITA | `CVE_BITA` | 963612 | General (bitácora) |
| 63 | PRECIO_X_PROD | `CVE_PRECIO` | 7 | Inventarios |
| 65 | OPROV | `CVE_OBS` | 6 | Proveedores |
| 66 | POLI | `CVE_POLIT` | 382 | Inventarios |
| 68 | ALMACENES | `CVE_ALM` | 1004 | Inventarios |
| 70 | INFENVIO | `CVE_INFO` | 193646 | Clientes (envío) |
| 71 | ACOMP | `CVE_ACOMP` | 444 | General |
| 72 | CNSEST | `CVE_ESTAD` | 441 | General |
| 76 | CONS_PER | `CVE_CONS` | 725 | General |

## Probables [POR VERIFICAR]

Coinciden en número de filas, pero no hay una columna clave comparada.

| ID_TABLA | Tabla | ULT_CVE | Motivo |
|---|---|---|---|
| 0 | CLIE | 56854 | CLIE01 tiene 56866 filas; no coincide exacto (posibles bajas) |
| 9 | ZONA | 1847 | ZONA01 tiene 1847 filas |
| 12 | PROV | 5968 | PROV01 tiene 5969 filas; no coincide exacto |
| 59 | CONTAC | 85 | CONTAC01 tiene 85 filas |
| 60 | CONTAP | 2 | CONTAP01 tiene 2 filas |
| 74 | LISTPRODSUST | 23 | LISTPRODSUST01 tiene 23 filas |

## Sin uso en esta empresa

Los IDs con `ULT_CVE` = 0 no tienen consecutivo asignado: tabla vacía o sin uso en la empresa 01. Ejemplos: 1, 3, 7, 8, 10, 11, 13, 15 a 19, 22 a 30, 33 a 38, 40 a 43, 45 a 47, 50, 53, 64, 77 a 81.

## Tablas `PROD_` no documentadas

`PROD_TBLCONTROL01` existe (`esquema.csv:4545`) con 14 filas, pero aquí no se mapea. Es de producción.

## Reglas de escritura

No modificar `TBLCONTROL01` directamente sin confirmación. Un `INSERT` externo debe actualizar el `ULT_CVE` de la tabla correspondiente en la misma transacción (ver `reglas_integridad.md`, Protocolo de escritura y Folios).

