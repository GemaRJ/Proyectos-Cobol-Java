# Proyectos-Cobol-Java

En este repositorio integro una aplicación **Java** con un programa **COBOL** (compilado con **GnuCOBOL**) para procesar órdenes de fondos de inversión (`COMPRA` y `VENTA`) a través de ficheros separados por punto y coma (`;`).

## Qué he construido y cómo se organiza

* `ordenes-fondos-cobol-java/src/Main.java`: punto de entrada donde preparo una lista de órdenes de ejemplo y lanzo el procesamiento.
* `ordenes-fondos-cobol-java/src/model/OrdenFondo.java`: modelo con los datos de cada orden (`idOrden`, `codigoFondo`, `tipoOperacion`, `participaciones`, `valorLiquidativo`).
* `ordenes-fondos-cobol-java/src/util/FormateadorArchivo.java`: clase encargada de escribir el fichero de órdenes en formato `;` y leer las líneas generadas.
* `ordenes-fondos-cobol-java/src/service/GestorFondosCobol.java`: crea la carpeta `data/`, escribe la entrada, añade `GNUCOBOL_BIN` al `Path` del proceso y ejecuta el binario COBOL mediante `ProcessBuilder`.
* `ordenes-fondos-cobol-java/cobol/calculo_fondos.cbl`: lee `data/ordenes_entrada.txt`, comprueba que la operación y los valores numéricos sean válidos, calcula el importe redondeado y escribe `data/ordenes_salida.txt`.

## Requisitos

* **Java** (JDK 24 o compatible con mi configuración del proyecto).
* **GnuCOBOL** instalado en el equipo, con su carpeta `bin` disponible.

## Cómo lo configuro y ejecuto

1. Configuro la variable de entorno **`GNUCOBOL_BIN`** apuntando a la carpeta `bin` de mi instalación de GnuCOBOL.
2. Compilo o verifico el ejecutable en `ordenes-fondos-cobol-java/cobol/calculo_fondos.exe` (por ejemplo, con `cobc -x calculo_fondos.cbl -o calculo_fondos.exe` dentro de la carpeta `cobol`).
3. Ejecuto `Main.java` usando `ordenes-fondos-cobol-java` como directorio de trabajo (*Working directory*).

## Formato de los ficheros

### Entrada (`data/ordenes_entrada.txt`)

Cada línea sigue este esquema:

```text
ID_ORDEN;CODIGO_FONDO;TIPO_OPERACION;PARTICIPACIONES;VALOR_LIQUIDATIVO
