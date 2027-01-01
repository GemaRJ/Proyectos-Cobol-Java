# Proyectos-Cobol-Java

En este repositorio integro una aplicación **Java** con un programa **COBOL** (compilado con **GnuCOBOL**) para procesar órdenes de fondos de inversión (`COMPRA` y `VENTA`) en modo *batch* mediante ficheros delimitados por punto y coma (`;`).

Además, incluyo el **modelado relacional equivalente en SQL (MySQL / MariaDB)** para documentar y practicar la persistencia normalizada de los mismos datos en phpMyAdmin.

## Estructura del repositorio

```text
Proyectos-Cobol-Java/
├── ordenes-fondos-cobol-java/
│   ├── cobol/
│   │   ├── calculo_fondos.cbl            # Validación y cálculo batch en COBOL
│   │   └── calculo_fondos.exe            # Ejecutable compilado con GnuCOBOL
│   ├── data/
│   │   ├── ordenes_entrada.txt           # Fichero de entrada generado por Java
│   │   └── ordenes_salida.txt            # Fichero de salida generado por COBOL
│   ├── docs/
│   │   └── esquema-relacional.jpeg       # Diagrama del modelo relacional SQL
│   ├── sql/
│   │   ├── 01_crear_y_cargar_bd.sql      # BD, tablas y carga de ORD001-ORD007
│   │   └── 02_consultas_practica.sql     # Consultas JOIN, GROUP BY, HAVING, LEFT JOIN
│   └── src/
│       ├── Main.java                     # Punto de entrada y órdenes de prueba
│       ├── model/
│       │   └── OrdenFondo.java           # Modelo de datos (BigDecimal)
│       ├── service/
│       │   └── GestorFondosCobol.java    # Orquesta ficheros y lanza COBOL
│       └── util/
│           └── FormateadorArchivo.java   # Lectura y escritura delimitada por ";"
└── README.md
```

## Esquema de flujo del proceso batch

```text
[ Java ]
  Main.java
    └─► GestorFondosCobol.java (ProcessBuilder + GNUCOBOL_BIN)
          │
          ├─► FormateadorArchivo.java (BigDecimal.toPlainString())
          │         │
          │         ▼
          │   data/ordenes_entrada.txt   (ID;FONDO;OP;PART;VL)
          │         │
          ▼         ▼
[ COBOL ]  calculo_fondos.cbl / .exe
             Valida estructura, signo, rango y precisión
             Calcula importe redondeado (COMPUTE ... ROUNDED)
                    │
                    ▼
              data/ordenes_salida.txt    (ID;FONDO;OP;IMPORTE;ESTADO;DETALLE)
                    │
                    ▼
[ Java ]   FormateadorArchivo.java ──► Muestra resultado por consola

-------------------------------------------------------------------
[ Capa SQL independiente (MySQL / phpMyAdmin) ]
  sql/01_crear_y_cargar_bd.sql  ──► FONDO (1:N) ORDEN_FONDO (1:1) RESULTADO_ORDEN
  sql/02_consultas_practica.sql ──► Consultas JOIN / GROUP BY / HAVING / LEFT JOIN
```

## Qué he construido y cómo se organiza

- `ordenes-fondos-cobol-java/src/Main.java`: punto de entrada donde preparo la lista de órdenes de ejemplo —incluidos casos límite (cantidad a cero, negativos, operación no permitida, más de 2 decimales y desbordamiento del importe con `IMPORTE_FUERA_DE_RANGO`)— y lanzo el procesamiento.
- `ordenes-fondos-cobol-java/src/model/OrdenFondo.java`: modelo con los datos de cada orden (`idOrden`, `codigoFondo`, `tipoOperacion`, `participaciones`, `valorLiquidativo`) usando `BigDecimal`.
- `ordenes-fondos-cobol-java/src/util/FormateadorArchivo.java`: clase encargada de escribir el fichero de entrada en formato `;` (con `toPlainString()`) y leer las líneas generadas.
- `ordenes-fondos-cobol-java/src/service/GestorFondosCobol.java`: crea la carpeta `data/`, escribe la entrada, añade `GNUCOBOL_BIN` al `PATH` del proceso con `File.pathSeparator` y ejecuta el binario COBOL mediante `ProcessBuilder`.
- `ordenes-fondos-cobol-java/cobol/calculo_fondos.cbl`: programa COBOL que lee `data/ordenes_entrada.txt`, valida estructura, formato, signo, rango y precisión, calcula el importe redondeado (`COMPUTE ... ROUNDED` con `ON SIZE ERROR`) y escribe `data/ordenes_salida.txt`.
- `ordenes-fondos-cobol-java/sql/01_crear_y_cargar_bd.sql`: script MySQL/MariaDB que crea la base de datos `ordenes_fondos_proyecto` (`utf8mb4`), las 3 tablas normalizadas (`FONDO`, `ORDEN_FONDO`, `RESULTADO_ORDEN`) y carga los datos de prueba (`ORD001`–`ORD007`).
- `ordenes-fondos-cobol-java/sql/02_consultas_practica.sql`: consultas SQL de verificación y práctica (`SELECT`, `INNER JOIN`, `GROUP BY`, `HAVING`, `LEFT JOIN`) con nombres completos de tabla.
- `ordenes-fondos-cobol-java/docs/esquema-relacional.jpeg`: diagrama visual del esquema relacional y sus cardinalidades.

## Requisitos

- **Java:** JDK 24 (o compatible con mi configuración del proyecto).
- **GnuCOBOL:** instalado en el equipo, con su carpeta `bin` disponible.
- **MySQL / MariaDB y phpMyAdmin** *(opcional)*: solo para reproducir la base de datos y ejecutar los scripts de `sql/`.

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

Contenido real de ejemplo:

```text
ORD001;FONDO-INT-01;COMPRA;10.50;20.00
ORD002;FONDO-EUR-02;VENTA;5.00;35.40
ORD003;FONDO-INT-01;COMPRA;0.00;20.00
ORD004;FONDO-EUR-02;VENTA;-5.00;35.40
ORD005;FONDO-INT-01;TRASPASO;10.00;20.00
ORD006;FONDO-INT-01;COMPRA;12.3456;20.00
ORD007;FONDO-INT-01;COMPRA;999999999;999999999
```

### Salida (`data/ordenes_salida.txt`)

En el proceso *batch* valido cada registro de forma independiente sin detener la ejecución ante datos inválidos. Cada línea de entrada genera siempre una línea de salida, con este esquema:

```text
ID_ORDEN;CODIGO_FONDO;TIPO_OPERACION;IMPORTE;ESTADO;DETALLE
```

Salida real obtenida:

```text
ORD001;FONDO-INT-01;COMPRA;210.00;OK;CALCULADO
ORD002;FONDO-EUR-02;VENTA;177.00;OK;CALCULADO
ORD003;FONDO-INT-01;COMPRA;0.00;ERROR;DATOS_INVALIDOS
ORD004;FONDO-EUR-02;VENTA;0.00;ERROR;DATOS_INVALIDOS
ORD005;FONDO-INT-01;TRASPASO;0.00;ERROR;OPERACION_NO_VALIDA
ORD006;FONDO-INT-01;COMPRA;246.91;OK;CALCULADO
ORD007;FONDO-INT-01;COMPRA;0.00;ERROR;IMPORTE_FUERA_DE_RANGO
```

## Validaciones

| Caso | Estado | Detalle |
| :--- | :---: | :--- |
| Participaciones o valor liquidativo `<= 0` (incluye negativos) | `ERROR` | `DATOS_INVALIDOS` |
| Operación distinta de `COMPRA` / `VENTA` | `ERROR` | `OPERACION_NO_VALIDA` |
| Número no válido (`abc`, `1,5`) | `ERROR` | `NUMERO_NO_VALIDO` |
| Más de 6 decimales | `ERROR` | `PRECISION_EXCEDIDA` |
| Más de 9 dígitos enteros | `ERROR` | `NUMERO_FUERA_DE_RANGO` |
| Importe que no cabe en el campo de salida | `ERROR` | `IMPORTE_FUERA_DE_RANGO` |
| Faltan o sobran campos | `ERROR` | `CAMPOS_INCOMPLETOS` |

## Decisiones técnicas

- Participaciones y valor liquidativo son `PIC S9(9)V9(6)`: con signo (sin la `S`, `FUNCTION NUMVAL` perdía el negativo al guardarse) y con 6 decimales, porque en fondos se opera con más de 2.
- Si un número perdería decimales al guardarse, se rechaza con `PRECISION_EXCEDIDA` en lugar de truncarlo en silencio.
- El importe final se redondea a 2 decimales con `COMPUTE ... ROUNDED` y se controla el desbordamiento con `ON SIZE ERROR`.
- En Java uso `BigDecimal` construido desde `String` (en lugar de `double`) y `toPlainString()` para evitar errores de coma flotante y notación científica antes de escribir el fichero.

## Errores que fui encontrando y cómo los pulí

- **Pérdida del signo negativo en `WS-PART`:** en la primera versión estaba definido como `PIC 9(9)V99` (sin signo). Al guardar el resultado de `FUNCTION NUMVAL`, un valor negativo perdía el `-`, quedaba en positivo y se colaba como orden válida (`ORD004`, con `-5.00 × 35.40`, habría devuelto `177.00` como `OK` en lugar de rechazarse). Lo corregí añadiendo `S` (`PIC S9(9)V9(6)` también en `WS-VL`) y dejando el caso `ORD004` en los datos de prueba para verificar que devuelve `ERROR;DATOS_INVALIDOS`.
- **Truncamiento silencioso de decimales:** con `V99`, unas participaciones como `12.3456` se recortaban a `12.34` sin avisar. Amplié `WS-PART` y `WS-VL` a 6 decimales (`V9(6)`), añadí una comprobación comparando la variable ya guardada con `FUNCTION NUMVAL(...)` para rechazar con `ERROR;PRECISION_EXCEDIDA` si se superan los 6 decimales, y añadí el caso `ORD006` (`12.3456 × 20.00`), que conserva los decimales y redondea solo el importe final a `246.91`.
- **Validaciones previas y continuidad del lote en COBOL:** además de comprobar que vengan los 5 campos (`UNSTRING ... TALLYING` → `CAMPOS_INCOMPLETOS`), añadí `FUNCTION TEST-NUMVAL` antes de convertir (`NUMERO_NO_VALIDO`), control de máximo 9 dígitos enteros (`NUMERO_FUERA_DE_RANGO`), `ON SIZE ERROR` en el cálculo (`IMPORTE_FUERA_DE_RANGO`, cubierto con `ORD007`: `999999999 × 999999999`, cuyos valores caben en la entrada pero desbordan el campo de salida), filtrado de líneas vacías y control de apertura de ficheros con `FILE STATUS` devolviendo `RETURN-CODE = 1` a Java si falla.
- **Precisión y portabilidad en Java:** construyo los `BigDecimal` desde `String` en `Main.java` y los exporto con `toPlainString()` en `FormateadorArchivo.java`; además, en `GestorFondosCobol.java` añado `GNUCOBOL_BIN` al entorno usando `File.pathSeparator` para no depender únicamente del separador de Windows.
- **Directorio de trabajo (*Working Directory*):** si se ejecuta `Main` desde la raíz `Proyectos-Cobol-Java/` en vez de `ordenes-fondos-cobol-java/`, se crea `data/` fuera del módulo y no encuentra `cobol/calculo_fondos.exe`. Por eso dejo documentado ejecutarlo siempre desde `ordenes-fondos-cobol-java`.

## Modelado relacional en SQL (MySQL / phpMyAdmin)

> **Nota:** En la versión actual del proyecto, Java y COBOL se comunican mediante los ficheros `data/ordenes_entrada.txt` y `data/ordenes_salida.txt`. Esta sección documenta el **equivalente relacional normalizado** de esos datos en MySQL/MariaDB (phpMyAdmin) para práctica y validación con SQL.

### Diagrama del esquema

![Esquema relacional del proyecto Órdenes de Fondos](ordenes-fondos-cobol-java/docs/esquema-relacional.jpeg)

### Tablas y relaciones

Al pasar los ficheros planos a un modelo relacional se evita repetir `codigo_fondo` y `tipo_operacion` en la salida (normalización), quedando **3 tablas** sin necesidad de tabla intermedia:

- **`FONDO` (`codigo_fondo` PK):** catálogo maestro de fondos (`FONDO-INT-01` y `FONDO-EUR-02`).
- **`ORDEN_FONDO` (`id_orden` PK, `codigo_fondo` FK):** recoge cada línea de `data/ordenes_entrada.txt` enviada por Java.
- **`RESULTADO_ORDEN` (`id_orden` PK y FK):** recoge cada línea de `data/ordenes_salida.txt` generada por `calculo_fondos.cbl`, sin duplicar `codigo_fondo` ni `tipo_operacion`.

| Origen | Destino | Cardinalidad | Motivo |
| :--- | :--- | :---: | :--- |
| `FONDO.codigo_fondo` | `ORDEN_FONDO.codigo_fondo` | **1:N** | Un fondo recibe muchas órdenes; cada orden pertenece a un único fondo. |
| `ORDEN_FONDO.id_orden` | `RESULTADO_ORDEN.id_orden` | **1:1** | Cada orden de entrada produce exactamente una línea de salida (`id_orden` es PK y FK). |

*(No se añaden restricciones `CHECK` en `ORDEN_FONDO` para poder cargar también las órdenes inválidas de prueba `ORD003`, `ORD004` y `ORD005`, igual que llegan en el fichero de entrada antes de que COBOL las valide. En `ORD007`, los valores de entrada sí caben en `DECIMAL(15,6)` y lo que desborda es el cálculo del importe respecto a `DECIMAL(14,2)`, por lo que se registra con `0.00` y `ERROR;IMPORTE_FUERA_DE_RANGO` en `RESULTADO_ORDEN`.)*

### Equivalencia de tipos COBOL (`PIC`) a SQL

| Campo en `calculo_fondos.cbl` | `PIC` en COBOL | Tipo en SQL | Motivo |
| :--- | :--- | :--- | :--- |
| `WS-ID-ORDEN` | `PIC X(20)` | `VARCHAR(20)` | Hasta 20 caracteres alfanuméricos. |
| `WS-COD-FONDO` | `PIC X(25)` | `VARCHAR(25)` | Hasta 25 caracteres alfanuméricos. |
| `WS-TIPO-OP` | `PIC X(15)` | `VARCHAR(15)` | Hasta 15 caracteres (`COMPRA`, `VENTA`, `TRASPASO`). |
| `WS-PART` | `PIC S9(9)V9(6)` | `DECIMAL(15,6)` | 9 enteros + 6 decimales = 15 dígitos (admite negativos como `ORD004` y el tope entero de `ORD007`). |
| `WS-VL` | `PIC S9(9)V9(6)` | `DECIMAL(15,6)` | 9 enteros + 6 decimales = 15 dígitos. |
| `WS-IMPORTE` | `PIC S9(12)V99` | `DECIMAL(14,2)` | 12 enteros + 2 decimales = 14 dígitos (importe redondeado). |

### Cómo reproducirlo en phpMyAdmin

1. Abrir phpMyAdmin y entrar en la pestaña **SQL** o **Importar**.
2. Ejecutar `ordenes-fondos-cobol-java/sql/01_crear_y_cargar_bd.sql`.
3. Seleccionar `ordenes_fondos_proyecto` en el panel izquierdo y comprobar las filas: `FONDO` (2), `ORDEN_FONDO` (7) y `RESULTADO_ORDEN` (7).
4. En **Más → Diseñador**, comprobar las relaciones (`FONDO` 1:N `ORDEN_FONDO` 1:1 `RESULTADO_ORDEN`).
5. Ejecutar `ordenes-fondos-cobol-java/sql/02_consultas_practica.sql` para lanzar las consultas de verificación.

### Consultas de verificación

```sql
-- Reconstruir la salida completa cruzando la relación 1:1 sin duplicar columnas
SELECT
    ORDEN_FONDO.id_orden,
    ORDEN_FONDO.codigo_fondo,
    ORDEN_FONDO.tipo_operacion,
    ORDEN_FONDO.participaciones,
    ORDEN_FONDO.valor_liquidativo,
    RESULTADO_ORDEN.importe_calculado,
    RESULTADO_ORDEN.estado_proceso,
    RESULTADO_ORDEN.detalle_proceso
FROM ORDEN_FONDO
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
ORDER BY ORDEN_FONDO.id_orden ASC;

-- Total de importe calculado en órdenes válidas por fondo
SELECT
    FONDO.codigo_fondo,
    COUNT(ORDEN_FONDO.id_orden) AS total_ordenes_validas,
    SUM(RESULTADO_ORDEN.importe_calculado) AS importe_total_calculado
FROM FONDO
INNER JOIN ORDEN_FONDO
    ON FONDO.codigo_fondo = ORDEN_FONDO.codigo_fondo
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
WHERE RESULTADO_ORDEN.estado_proceso = 'OK'
GROUP BY FONDO.codigo_fondo
ORDER BY FONDO.codigo_fondo ASC;
```
