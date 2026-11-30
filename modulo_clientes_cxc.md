# Módulo Clientes y cuentas por cobrar (CxC)

Cubre clientes, sus saldos y conceptos de CxC, y los datos de mostrador y envío.
Se cruza con [ventas](modulo_ventas.md) (documentos, `DAT_MOSTR` y `DAT_ENVIO`).

## Tablas

| Tabla | Descripción |
|---|---|
| CLIE | Clientes. Clave: `CLAVE` |
| CLIE_CLIB | Campos libres de clientes |
| CUEN_M | Encabezado de cuentas por cobrar. Cliente: `CVE_CLIE`; concepto: `NUM_CPTO`; signo: `SIGNO` |
| CUEN_DET | Detalle de cuentas por cobrar. Clave: `ID_MOV` |
| CONC | Conceptos de cuentas por cobrar (`NUM_CPTO`, `SIGNO`) |
| INFCLI | Datos de clientes de mostrador (`MOSTR`), clave `CVE_INFO` = `DAT_MOSTR`: nombre, dirección, RFC y régimen fiscal |
| INFENVIO | Dirección de envío distinta a la de `CLIE01`, clave `CVE_INFO` = `DAT_ENVIO` (solo si `DAT_ENVIO` ≠ 0): nombre, dirección, guía y paquetería. No tiene teléfono ni correo |

## Reglas

- **Cliente en cuentas por cobrar**: `CUEN_M01.CVE_CLIE`.  que coincida con `CLIE01.CLAVE`.
- **Cliente `MOSTR`**: cliente genérico interno, ya creado, para vender a quien no está registrado. Si el cliente está registrado, conviene usar su clave para un mejor control.
