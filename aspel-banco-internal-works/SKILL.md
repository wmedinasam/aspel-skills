---
name: aspel-banco-internal-works
description: Usar cuando se consulte, desarrolle o integre con Aspel BANCO o su base de datos (BAN40EMPRE01): Movimientos Bancarios, Cuentas Bancarias, Conciliación Bancaria, Estados de Cuenta, Reportes Bancarios, etc.
---
# Aspel BANCO: funcionamiento interno

## Qué archivo leer

## Instrucciones

## Generalidades
- Se instala solo en Windows; en otro sistema operativo requiere una máquina virtual con Windows.
- No cuenta con API propia para conectarse a su base de datos.
- Los usuarios que pueden ingresar y operar Aspel BANCO no se guardan en la base de datos, se guardan en el sistema operativo Windows en una carpeta definida por el implementador de Aspel llamada DAC, dentro de esa carpeta hay una carpeta llamada Perfiles la cual contiene los perfiles de usuario encriptados, por lo que no hay tablas de usuarios ni contraseñas en la base de datos.
- Aspel BANCO es un sistema modular modalidad cliente-servidor, por lo que puede instalarse en un servidor (Windows) y conectarse desde varias estaciones de trabajo. La base de datos se encuentra en el servidor y las estaciones de trabajo se conectan a ella mediante red interna o VPN.

## Base de datos
- **Motor**: MS SQL Server.
- **Multiempresa**: hasta 99 empresas, cada una con su propia base de datos y tablas.
- **Nombre**: `BAN<VERSIÓN>EMPRE<EMPRESA>`. `BAN40EMPRE01` es la empresa 01 en la versión 4.0; `BAN40EMPRE02`, la 02 en la misma versión. El usuario puede cambiar este nombre.
- **Sufijo de tablas**: los 2 dígitos del número de empresa. En la empresa 01, cada tabla termina en `01`.

## Reglas de seguridad
