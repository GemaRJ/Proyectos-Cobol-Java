# Proyectos-Cobol-Java

Integración entre una aplicación **Java** y un programa **COBOL** (compilado con **GnuCOBOL**) para el procesamiento batch de órdenes de fondos de inversión (`COMPRA` y `VENTA`) mediante intercambio de ficheros delimitados por punto y coma (`;`).

## Estructura del proyecto

* `ordenes-fondos-cobol-java/src/Main.java`: punto de entrada que prepara un lote de órdenes de ejemplo y lanza el procesamiento.
* `ordenes-fondos-cobol-java/src/model/OrdenFondo.java`: modelo de datos de cada orden (`idOrden`, `codigoFondo`, `tipoOperacion`, `participaciones`, `valorLiquidativo`).
* `ordenes-fondos-cobol-java/src/util/FormateadorArchivo.java`: lectura y escritura de registros en formato delimitado por `;`.
* `ordenes-fondos-cobol-java/src/service/GestorFondosCobol.java`: crea el directorio `data/`, genera el fichero de entrada, añade `GNUCOBOL_BIN` al `PATH` del proceso y ejecuta el binario COBOL mediante `ProcessBuilder`.
* `ordenes-fondos-cobol-java/cobol/calculo_fondos.cbl`: programa batch en COBOL que lee `data/ordenes_entrada.txt`, valida el tipo de operación y los campos numéricos, calcula el importe con redondeo decimal (`COMPUTE ... ROUNDED`) y escribe el resultado en `data/ordenes_salida.txt`.

## Requisitos

* **Java:** JDK 24 (o compatible).
* **GnuCOBOL:** instalado en el equipo con acceso a su carpeta `bin`.

## Configuración y compilación

### 1. Configurar la variable de entorno `GNUCOBOL_BIN`
Define `GNUCOBOL_BIN` apuntando a la ruta `bin` de tu instalación de GnuCOBOL para que Java localice su entorno de ejecución al lanzar el binario:

```powershell
# Ejemplo en Windows (PowerShell)
$env:GNUCOBOL_BIN = "C:\GnuCOBOL\bin"
```

### 2. Compilar el programa COBOL
Sitúate en la carpeta `cobol` y genera el ejecutable con `cobc`:

```bash
cd ordenes-fondos-cobol-java/cobol
cobc -x calculo_fondos.cbl -o calculo_fondos.exe
```

### 3. Compilar la aplicación Java
Desde la carpeta raíz del módulo (`ordenes-fondos-cobol-java`), compila las clases en `out/`:

```bash
cd ..
javac -d out src/model/*.java src/util/*.java src/service/*.java src/Main.java
```

## Ejecución

Usa `ordenes-fondos-cobol-java` como directorio de trabajo (*Working Directory*), tanto si lo ejecutas desde tu IDE como desde consola:

```bash
java -cp out Main
```

## Formato de los ficheros

### Entrada (`data/ordenes_entrada.txt`)
Cada línea sigue el esquema:

```text
ID_ORDEN;CODIGO_FONDO;TIPO_OPERACION;PARTICIPACIONES;VALOR_LIQUIDATIVO
```

Ejemplo:

```text
ORD001;ES0114842038;COMPRA;12.50;104.25
ORD002;ES0114842038;VENTA;-5.00;104.25
```

### Salida (`data/ordenes_salida.txt`)
El proceso batch valida cada registro de forma independiente sin interrumpir la ejecución ante datos erróneos, devolviendo el importe calculado o el motivo de rechazo:

```text
ORD001;ES0114842038;COMPRA;12.50;104.25;1303.13;OK;CALCULADO
ORD002;ES0114842038;VENTA;-5.00;104.25;0.00;ERROR;DATOS_INVALIDOS
```
