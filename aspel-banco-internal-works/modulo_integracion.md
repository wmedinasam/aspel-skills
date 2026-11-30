# Módulo Integración SAE, COI y CFDI

Cubre los enlaces de los movimientos bancarios con Aspel SAE y Aspel COI, los parámetros de integración de la empresa y los UUID de CFDI. Se cruza con [movimientos](modulo_movimientos.md).

## Parámetros de la empresa

`PARAMEMP` tiene 1 fila (`IDEMP` = 1). Valores relevantes en esta base:
- Integración con COI: `INT_COI` = S y `COI_LINEA` = S. `VER_COI` = 60.
- Integración con SAE: `INT_SAE` = S, `SAE_CXP` = S, `SAE_CXC` = S. `VER_SAE` = 50.
- `EMPRESA_SAE` = 1 y `EMPRESA_COI` = 1. `SAEESMULTIMON` = S. `COI_SOLO_CHEQ` = N.

## Enlace con SAE

- `MOVS.ASOCIADO` clasifica el movimiento: `B` (banco, 168), `C` (cliente, 2) o `P` (proveedor, 4).
- `ACT_SAE` = `S` solo aparece en movimientos `C` o `P` (6 de 6). Esos movimientos tienen `CONC_SAE` > 0.
- `CLPV` guarda la clave del cliente o proveedor, con el mismo formato que `CLIE01`/`PROV01` de SAE.
- `SAE_COI` está en 0 en todos los movimientos.

## Enlace con COI

- `TRANS_COI` = `REGPOL01.TRANSACCIO` de `COI60Empre01`. Coinciden 166 de 166 movimientos con valor.
- `NUM_POL` y `TIP_POL` apuntan a la póliza de COI. La póliza es `TIPO_POLI` = `TIP_POL`, `NUM_POLIZ` = `NUM_POL` (ambos con espacios a la izquierda, comparar sin espacios), `PERIODO` = mes de `FECHA_POL` y `EJERCICIO` = año de `FECHA_POL`. Coinciden 11 de 11 movimientos de 2020 con póliza.
- `FECHA_POL` es la fecha de la póliza, distinta de `FECHA` (fecha del movimiento).

## CFDI (UUID)

`UUIDTIMBRES01` y `UUIDTIMBRES02` guardan el UUID de cada CFDI por partida. Sin filas en esta base. El enlace es por `NUM_REGP` a `PARMOVS{NN}`.
