# Módulo Integración de compras con COI

Cubre las cuentas y los departamentos de Aspel COI cargados en SAE para que cada partida de compra lleve su cuenta contable y su centro de costo desde la orden de compra.
Se cruza con [compras](modulo_compras.md) (partidas), [inventarios](modulo_inventarios.md) (`INVE`, `MULT`, `ALMACENES`) y la skill `aspel-coi-internal-works` (cuentas y pólizas).

**Alcance**: es una implementación propia, no comportamiento nativo de SAE. Antes de aplicar estas reglas, comprobar que la empresa la usa; si no se sabe, preguntar.

## Equivalencias

| COI | SAE | Conversión |
|---|---|---|
| Cuenta de detalle (`CUENTAS{AA}01`, `TIPO = 'D'`) | `INVE01.CVE_ART`, dado de alta como servicio | De SAE a COI: quitar separadores, rellenar con ceros a la derecha hasta 20 caracteres y agregar el nivel como carácter 21 |
| Departamento (`DEPTOS01.DEPTO`) | `ALMACENES01.CVE_ALM` | `CVE_ALM = DEPTO + 500`. Al integrar: `NUMDEPTO = NUM_ALM - 500` |
| Cuenta autorizada en un departamento | Fila de `MULT01` (`CVE_ART`, `CVE_ALM`) | Ver [Cuentas permitidas](#cuentas-permitidas-por-centro-de-costo) |

Ejemplo: partida con `CVE_ART` = `1-1-1-100` y `NUM_ALM` = 502 → cuenta `111100000000000000004` (`111100` + 14 ceros + nivel `4`), departamento 2.

## Cuentas

- Solo se cargan las cuentas de detalle, las que reciben partidas en las pólizas. Las acumulativas no se cargan.
- `CVE_ART` conserva el separador definido en COI y omite los ceros de relleno y el nivel.
- El nivel es el número de segmentos de `CVE_ART`. Los ceros dentro de un segmento se conservan.
- La máscara se lee de `PARAMEMP01` de COI (`DIGCTA1`..`DIGCTA9`); no deducirla del ejemplo.
- Validar que la cuenta resultante exista en `CUENTAS{AA}01` del ejercicio con `TIPO = 'D'`. Si no existe, detenerse y preguntar.
- `CVE_ART` admite 16 caracteres, incluidos los separadores. Si una cuenta no cabe, no truncarla: preguntar.
- Se dan de alta como servicio (`INVE01.TIPO_ELE`; comprobar el código en la base). No generan movimientos en `MINVE01`, pero sí tienen filas en `MULT01`.

## Departamentos

- El 500 evita que los departamentos choquen con los almacenes físicos, que sí tienen productos. Departamento 1 = almacén 501.
- Restar 500 solo si `NUM_ALM` > 500 y `NUM_ALM - 500` existe en `DEPTOS01` de COI. Nunca a un almacén físico.
- El centro de costo sale de cada partida (`PAR_COMP*.NUM_ALM`), no del encabezado (`COMP*.NUM_ALMA`). Un documento puede repartirse en varios departamentos.
- En COI va en `AUXILIAR{AA}01.NUMDEPTO`, no en `CCOSTOS` ni `CGRUPOS`.

## Cuentas permitidas por centro de costo

`MULT01` es el catálogo de cuentas por centro de costo. Una fila (`CVE_ART`, `CVE_ALM`) significa que la cuenta se puede usar en ese departamento; así se impide usarla donde no corresponde.

- **Alta de una cuenta**: crearla en `INVE01` y asignarla en `MULT01` a los almacenes de los departamentos autorizados. Crearla solo en `INVE01` no basta.
- **Antes de insertar una partida**: validar que exista la fila de `MULT01` para su `CVE_ART` y `NUM_ALM`. Si falta, detenerse y preguntar. No crear la asignación para que la partida pase: su ausencia puede ser la restricción deseada.
- La fila expresa autorización, no existencias: no usar `EXIST` para decidir.

Cuentas permitidas en un departamento:
```sql
SELECT M.CVE_ART, I.DESCR
FROM MULT01 M
JOIN INVE01 I ON I.CVE_ART = M.CVE_ART
WHERE M.CVE_ALM = 500 + @Depto
ORDER BY M.CVE_ART;
```

Partidas de órdenes de compra con una combinación no autorizada (cambiar `COI60Empre01` por la base de COI de la empresa; requiere que ambas bases estén en el mismo servidor):
```sql
SELECT P.CVE_DOC, P.NUM_PAR, P.CVE_ART, P.NUM_ALM
FROM PAR_COMPO01 P
JOIN COI60Empre01.dbo.DEPTOS01 D ON D.DEPTO = P.NUM_ALM - 500
WHERE P.NUM_ALM > 500
  AND NOT EXISTS (
    SELECT 1 FROM MULT01 M
    WHERE M.CVE_ART = P.CVE_ART AND M.CVE_ALM = P.NUM_ALM
  );
```

## Flujo hacia la póliza

Orden de compra (cuenta y departamento por partida) → recepción, si la hay → compra → póliza en COI.

La póliza se genera por una de dos vías, y en ambas se restan los 500 al almacén:
- **Interfaz de COI**: desde el mismo Aspel SAE hacia COI.
- **Herramienta externa**: genera el XML de la póliza, que se carga manualmente en COI. El formato del XML no está documentado aquí: preguntar, no inventarlo.

No insertar la póliza por SQL ni modificar `INTCOI01` (ver [reglas de integridad](reglas_integridad.md)).
