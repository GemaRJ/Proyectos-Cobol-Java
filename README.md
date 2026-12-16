# Proyectos-Cobol-Java

En este repositorio integro una aplicación **Java** con un programa **COBOL** (compilado con **GnuCOBOL**) para procesar órdenes de fondos de inversión (`COMPRA` y `VENTA`) en modo batch mediante ficheros delimitados por punto y coma (`;`).

## Qué he construido y cómo se organiza

* `ordenes-fondos-cobol-java/src/Main.java`: punto de entrada donde preparo una lista de órdenes de ejemplo y lanzo el procesamiento.
* `ordenes-fondos-cobol-java/src/model/OrdenFondo.java`: modelo con los datos de cada orden (`idOrden`, `codigoFondo`, `tipoOperacion`, `participaciones`, `valorLiquidativo`).
* `ordenes-fondos-cobol-java/src/util/FormateadorArchivo.java`: clase encargada de escribir el fichero de órdenes en formato `;` y leer las líneas generadas.
* `ordenes-fondos-cobol-java/src/service/GestorFondosCobol.java`: crea la carpeta `data/`, escribe la entrada, añade `GNUCOBOL_BIN` al `PATH` del proceso y ejecuta el binario COBOL mediante `ProcessBuilder`.
* `ordenes-fondos-cobol-java/cobol/calculo_fondos.cbl`: programa COBOL que lee `data/ordenes_entrada.txt`, comprueba que la operación y los valores numéricos sean válidos, calcula el importe redondeado (`COMPUTE ... ROUNDED`) y escribe `data/ordenes_salida.txt`.

## Requisitos

* **Java:** JDK 24 (o compatible con mi configuración del proyecto).
* **GnuCOBOL:** instalado en el equipo, con su carpeta `bin` disponible.

## Cómo lo configuro y compilo

### 1. Configurar la variable de entorno `GNUCOBOL_BIN`
Configuro `GNUCOBOL_BIN` apuntando a la carpeta `bin` de mi instalación de GnuCOBOL para que Java encuentre el entorno de ejecución al lanzar el binario:

```powershell
# Ejemplo en Windows (PowerShell)
$env:GNUCOBOL_BIN = "C:\GnuCOBOL\bin"
```

### 2. Compilar el programa COBOL
Me sitúo dentro de la carpeta `cobol` y genero el ejecutable con `cobc`:

```bash
cd ordenes-fondos-cobol-java/cobol
cobc -x calculo_fondos.cbl -o calculo_fondos.exe
```

### 3. Compilar la aplicación Java
Desde la carpeta raíz del módulo (`ordenes-fondos-cobol-java`), compilo las clases en `out/`:

```bash
cd ..
javac -d out src/model/*.java src/util/*.java src/service/*.java src/Main.java
```

## Cómo lo ejecuto

Ejecuto `Main` usando `ordenes-fondos-cobol-java` como directorio de trabajo (*Working Directory*), tanto desde el IDE como desde la terminal:

```bash
java -cp out Main
```

## Formato de los ficheros

### Entrada (`data/ordenes_entrada.txt`)
Cada línea sigue este esquema:

```text
ID_ORDEN;CODIGO_FONDO;TIPO_OPERACION;PARTICIPACIONES;VALOR_LIQUIDATIVO
```

Ejemplo:

```text
ORD001;ES0114842038;COMPRA;12.50;104.25
ORD002;ES0114842038;VENTA;-5.00;104.25
```

### Salida (`data/ordenes_salida.txt`)
En el proceso batch valido cada registro de forma independiente sin detener la ejecución ante datos inválidos, devolviendo el importe calculado o el estado del error:

```text
ORD001;ES0114842038;COMPRA;12.50;104.25;1303.13;OK;CALCULADO
ORD002;ES0114842038;VENTA;-5.00;104.25;0.00;ERROR;DATOS_INVALIDOS
```
