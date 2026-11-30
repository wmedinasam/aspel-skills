# Reglas de integridad de Aspel COI

Reglas de los módulos de COI. Verificadas contra `COI60Empre01`. Las propias de cada módulo están en su `modulo_*.md`.

## Protocolo de escritura
Aplicar antes de todo INSERT, UPDATE o DELETE:

1. Confirmar empresa, base de datos y ejercicio (ver [tablas comunes](tablas_coi.md) para el sufijo de año).
2. Comprobar tablas y columnas en `INFORMATION_SCHEMA.COLUMNS` o en `esquema.csv`.
3. Consultar triggers de la tabla destino (`SELECT * FROM sys.triggers WHERE parent_id = OBJECT_ID('TABLA')`). En COI60Empre01 no hay triggers.
4. Si ni este archivo ni los módulos implicados cubren la operación, detenerse y preguntar. No inferir la regla.
5. Mostrar el SQL y pedir confirmación.
6. Ejecutar en una transacción con rollback ante cualquier error, primero en una copia de la base.

## Integridad referencial
La base no tiene llaves foráneas (0 en `sys.foreign_keys`) ni triggers. La integridad (cuadre, saldos, folios) la mantiene la aplicación COI, así que una escritura directa puede dejar datos inconsistentes sin ningún error de SQL.

## Claves y llaves
| Tabla | Clave primaria |
|---|---|
| POLIZAS`AA`01 | `TIPO_POLI`, `NUM_POLIZ`, `PERIODO`, `EJERCICIO` |
| AUXILIAR`AA`01 | `TIPO_POLI`, `NUM_POLIZ`, `NUM_PART`, `PERIODO`, `EJERCICIO` |
| CUENTAS`AA`01 | `NUM_CTA` |
| SALDOS`AA`01 | `NUM_CTA`, `EJERCICIO` |
| FOLIOS01 | `TIPPOL`, `EJERCICIO` |
| ADMPER01 | `PERIODO`, `EJERCICIO` |
| REGPOL01 | `TRANSACCIO` |

## Cuadre de pólizas
Debe = haber exacto. Verificado: 0 pólizas descuadradas de 2013 a 2020.

## Folios
`FOLIOS01` guarda, por tipo de póliza y ejercicio, el último folio usado en cada periodo: `FOLIO01` es enero, `FOLIO02` febrero, ..., `FOLIO12` diciembre, `FOLIO13` el periodo 13 de cierre. `FOLIO14` no se usa. Al insertar una póliza, el folio nuevo es el último más uno del mismo tipo, periodo y ejercicio. Verificado en 2020: el valor de `FOLIOnn` coincide con el máximo `NUM_POLIZ` del periodo, sin huecos.

## Cancelación
Se cancela con una póliza de contrapartida: mismos montos con signo contrario, con folio nuevo. Queda registrada en la bitácora de movimientos del sistema. No borrar ni modificar la póliza original.

## Campos libres
Esta base no tiene campos libres (`*_CLIB` ni `CAMPLIB*`).
