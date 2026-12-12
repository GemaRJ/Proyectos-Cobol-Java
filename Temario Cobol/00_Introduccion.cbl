*> =====================================================================
*> Archivo: 00_Introduccion.cbl
*> El nombre en PROGRAM-ID identifica el programa dentro de COBOL.
*> =====================================================================
*>
*> INTRODUCCIÓN A COBOL:
*> COBOL es un lenguaje orientado históricamente a la gestión empresarial,
*> banca, seguros y procesos por lotes (batch), muy valorado por su
*> precisión en cálculos numéricos y el tratamiento de ficheros.
*>
*> Características principales:
*> - Estructura por divisiones: IDENTIFICATION, ENVIRONMENT, DATA y PROCEDURE
*> - Tipado definido mediante cláusulas PIC (longitud y formato explícitos)
*> - Alta precisión decimal para importes y operaciones financieras
*> - Muy habitual en procesamiento de ficheros y lógica de negocio
*>
*> Regla mental por bloques:
*> - IDENTIFICATION: identificas el programa y conectas
*> - ENVIRONMENT: (referencias) ficheros externos; aquí NO se leen todavía los datos.
*> - DATA: defines moldes de ficheros (FD) y variables (WORKING-STORAGE);
*>   aquí tampoco se ejecutan lecturas ni cálculos, solo se preparan.
*> - PROCEDURE: aquí sí se abren ficheros, se leen líneas, se valida,
*>   se calcula y se escribe.
*>
*> Comentarios en COBOL:
*> - Comentario en bloque o línea completa: empieza con "*>" en la línea
*>   (en formato fijo clásico también se usa "*" en la columna 7).
*> - Comentario en línea (al final de una instrucción): se escribe "*>"
*>   detrás de la sentencia o variable en la misma línea.
*> =====================================================================

IDENTIFICATION DIVISION.
*> Obligatoria al inicio: indica el nombre del programa.
PROGRAM-ID. INTRODUCCION-COBOL.

ENVIRONMENT DIVISION.
*> Configuración del entorno y conexión con recursos externos (archivos).
*> En este bloque solo se asocian/referencian los ficheros y su estado
*> (FILE STATUS), no se leen los registros todavía.
*> Si trabajas con ficheros de texto línea a línea, en FILE-CONTROL se
*> suele indicar: SELECT ... ASSIGN TO "ruta.txt"
*>                ORGANIZATION IS LINE SEQUENTIAL
*>                FILE STATUS IS WS-FS-...
*> (FS = File Status: código de 2 caracteres, "00" = operación correcta).

DATA DIVISION.
*> Declaración de formatos de fichero y variables. Aquí solo se declaran
*> estructuras y moldes PIC; el contenido real se lee/escribe en PROCEDURE.
*>
*> FILE SECTION:
*> - FD (File Description): describe el fichero asociado en ENVIRONMENT.
*> - Debajo de FD va el registro (01 ...) con el tamaño de línea.
*>
*> WORKING-STORAGE SECTION:
*> - Variables internas de trabajo del programa (por convenio WS-...).
*> - También se guardan aquí variables de control como el File Status
*>   (WS-FS-...) y banderas de fin de fichero (WS-FIN).

WORKING-STORAGE SECTION.

*> EJEMPLO DE VARIABLES (cláusula PIC)
*> PIC X(30)  -> texto (alfanumérico) de hasta 30 caracteres
*> PIC 9(4)   -> número entero de hasta 4 dígitos
*> PIC 9(3)V99-> número con 3 enteros y 2 decimales (V = decimal implícito)
*> PIC X      -> un solo carácter (útil para indicadores tipo S/N)
01 WS-TEXTO          PIC X(30)     VALUE "Soy un dato tipo texto".
01 WS-NUMERO         PIC 9(4)      VALUE 5.
01 WS-DECIMAL        PIC 9(3)V99   VALUE 1.50.
01 WS-ACTIVO         PIC X         VALUE "S".

*> Variables con formato de salida (edición) para mostrar números limpios
*> Z oculta ceros a la izquierda; .99 muestra punto y dos decimales
01 WS-DECIMAL-EDIT   PIC Z(2)9.99.

*> Variables para pedir datos por consola
01 WS-NOMBRE-USR     PIC X(30)     VALUE SPACES.
01 WS-CORREO-USR     PIC X(50)     VALUE SPACES.
01 WS-EDAD-TXT       PIC X(3)      VALUE SPACES.
01 WS-EDAD-NUM       PIC 9(3)      VALUE 0.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> MOSTRAR VALORES POR CONSOLA (equivalente a System.out.println)
    DISPLAY WS-TEXTO.
    DISPLAY WS-NUMERO.
    DISPLAY WS-DECIMAL.
    DISPLAY WS-ACTIVO.

    *> SALIDA CON FORMATO (pasamos el decimal a variable editada)
    MOVE WS-DECIMAL TO WS-DECIMAL-EDIT.
    DISPLAY "El nombre es " FUNCTION TRIM(WS-NOMBRE-USR)
            " | Decimal formateado: " FUNCTION TRIM(WS-DECIMAL-EDIT).

    *> PEDIR DATOS POR CONSOLA (equivalente a Scanner en Java)
    *> En COBOL se usa ACCEPT para leer lo que escribe el usuario
    DISPLAY "¿Cuál es tu nombre? ".
    ACCEPT WS-NOMBRE-USR.

    DISPLAY "¿Cuál es tu correo? ".
    ACCEPT WS-CORREO-USR.

    DISPLAY "¿Cuál es tu edad? ".
    ACCEPT WS-EDAD-TXT.
    *> FUNCTION NUMVAL convierte el texto leído a valor numérico
    COMPUTE WS-EDAD-NUM = FUNCTION NUMVAL(FUNCTION TRIM(WS-EDAD-TXT)).

    DISPLAY "Nombre ingresado: " FUNCTION TRIM(WS-NOMBRE-USR).
    DISPLAY "Correo ingresado: " FUNCTION TRIM(WS-CORREO-USR).
    DISPLAY "Edad ingresada: " WS-EDAD-NUM.

    *> Finaliza la ejecución del programa
    STOP RUN.