# Tablas comunes de Aspel SAE

Los nombres van sin sufijo. Agregar los 2 dígitos de la empresa (`CLIE` → `CLIE01`). Las columnas citadas están comprobadas en `esquema.csv` (empresa 01). **[POR VERIFICAR]** indica que la tabla o columna existe, pero su significado o uso no está confirmado.

**Campos libres (`*_CLIB`)**: por defecto traen al menos 3 de texto y 3 numéricos. El usuario puede agregar más (texto, numérico, fecha o lógico), así que el tipo y el significado de cada `CAMPLIBn` varían entre empresas.

**Clave de documento**: encabezado por `TIP_DOC` + `CVE_DOC`; partida por `CVE_DOC` + `NUM_PAR`.

**Alcance actual**: solo empresa 01. Los campos libres varían entre empresas; antes de trabajar con otra, revisar su estructura.

Las tablas de cada módulo están en su archivo `modulo_*.md` (ver [SKILL.md](SKILL.md)).

## Generales y catálogos

| Tabla | Descripción |
|---|---|
| MONED | Monedas y tipos de cambio (`NUM_MONED`, `TCAMBIO`) |
| IMPU | Esquemas de impuestos (`CVE_ESQIMPU`) |
| TBLCONTROL | Último consecutivo por tabla (`ID_TABLA`, `ULT_CVE`). Mapa de IDs en [tblcontrol_ids.md](tblcontrol_ids.md) |
