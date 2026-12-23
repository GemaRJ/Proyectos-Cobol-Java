* Mi proceso batch para validar y calcular ordenes de fondos
      *----------------------------------------------------------------*
      * 1. IDENTIFICATION DIVISIÓN: identifico el nombre del programa  *
      *    ante el compilador y el entorno de ejecución.               *
      *----------------------------------------------------------------*
      * DIVISION 1 de 4: IDENTIFICATION (quien es el programa)
      * PROGRAM-ID es el nombre del programa. Es obligatorio.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCULO-FONDOS.

      *----------------------------------------------------------------*
      * 2. ENVIRONMENT DIVISION: configuro la entrada y salida de      *
      *    datos enlazando los ficheros lógicos de COBOL con los       *
      *    archivos físicos (.txt), indicando que se leen linea a      *
      *    linea y asociando una variable FILE STATUS a cada uno.      *
      *----------------------------------------------------------------*
      * DIVISION 2 de 4: ENVIRONMENT (con que se conecta fuera)
      * SELECT da un nombre interno a cada fichero y ASSIGN dice cual
      * es el fichero real. LINE SEQUENTIAL = texto, linea a linea.
      * FILE STATUS guarda el resultado de cada operacion:
      * 00 = correcto, 10 = fin de fichero, otro valor = error.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARCH-ENTRADA ASSIGN TO "data/ordenes_entrada.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-ENT.
           SELECT ARCH-SALIDA ASSIGN TO "data/ordenes_salida.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-SAL.

      *----------------------------------------------------------------*
      * 3. DATA DIVISIÓN: defino toda la memoria del programa en dos   *
      *    secciones:                                                  *
      *    - FILE SECTION: estructura de los registros de cada fichero.*
      *    - WORKING-STORAGE SECTION: mis variables internas de        *
      *      control, campos de texto y variables numéricas.           *
      *----------------------------------------------------------------*
      * DIVISION 3 de 4: DATA (que datos guardo)
      * FD describe el registro (la linea) de cada fichero.
      * PIC X = texto. PIC 9 = numero. S = tiene signo.
      * V = coma decimal implicita (no ocupa espacio).
      * Z = oculta los ceros a la izquierda al mostrar.
      * VALUE = valor inicial.
       DATA DIVISION.
       FILE SECTION.
       FD  ARCH-ENTRADA.
       01  REG-ENTRADA          PIC X(300).

       FD  ARCH-SALIDA.
       01  REG-SALIDA           PIC X(300).

       WORKING-STORAGE SECTION.
      * Variables de control para estado de ficheros, fin y campos
       01  WS-FS-ENT            PIC XX VALUE "00".
       01  WS-FS-SAL            PIC XX VALUE "00".
       01  WS-FIN               PIC X  VALUE "N".
       01  WS-CAMPOS-CONT       PIC 9(2) VALUE 0.

      * Campos en texto donde vuelco cada trozo separado por ;
       01  WS-ID-ORDEN          PIC X(20).
       01  WS-COD-FONDO         PIC X(25).
       01  WS-TIPO-OP           PIC X(15).
       01  WS-PART-TXT          PIC X(25).
       01  WS-VL-TXT            PIC X(25).
       01  WS-EXTRA-TXT         PIC X(25).

      * Pongo la S para no perder negativos y amplio a 6 decimales;
      * el importe final lo dejo redondeado a 2 decimales
       01  WS-PART              PIC S9(9)V9(6) VALUE 0.
       01  WS-VL                PIC S9(9)V9(6) VALUE 0.
       01  WS-IMPORTE           PIC S9(12)V99  VALUE 0.
       01  WS-IMPORTE-EDIT      PIC Z(11)9.99.

      *----------------------------------------------------------------*
      * 4. PROCEDURE DIVISIÓN: aquí va toda la lógica ejecutable.      *
      *    Abro los ficheros comprobando que no fallen, recorro cada   *
      *    línea de entrada, valido formato, signo, rango y precisión  *
      *    y escribo siempre una línea de resultado en la salida.      *
      *----------------------------------------------------------------*
      * DIVISION 4 de 4: PROCEDURE (que hace el programa)
      * Pasos: abrir ficheros, leer linea a linea, procesar cada
      * orden, escribir el resultado y cerrar.
      * Un parrafo es un bloque con nombre que llamo con PERFORM.
       PROCEDURE DIVISION.
       INICIO.
      * Si falla al abrir algún fichero devuelvo 1 a Java
           OPEN INPUT ARCH-ENTRADA
           IF WS-FS-ENT NOT = "00"
               DISPLAY "Error abriendo entrada. Status: " WS-FS-ENT
               MOVE 1 TO RETURN-CODE
               STOP RUN
           END-IF

           OPEN OUTPUT ARCH-SALIDA
           IF WS-FS-SAL NOT = "00"
               DISPLAY "Error abriendo salida. Status: " WS-FS-SAL
               CLOSE ARCH-ENTRADA
               MOVE 1 TO RETURN-CODE
               STOP RUN
           END-IF

      * Leo el fichero secuencial hasta llegar al final
      * AT END se ejecuta cuando no quedan lineas. Las lineas en
      * blanco se saltan.
           PERFORM UNTIL WS-FIN = "S"
               READ ARCH-ENTRADA
                   AT END
                       MOVE "S" TO WS-FIN
                   NOT AT END
                       IF FUNCTION TRIM(REG-ENTRADA) NOT = SPACES
                           PERFORM PROCESAR-LINEA
                       END-IF
               END-READ
      * Un status distinto de 00 o 10 (fin) es un error de lectura
               IF WS-FS-ENT NOT = "00" AND NOT = "10"
                   DISPLAY "Error leyendo entrada. Status: " WS-FS-ENT
                   MOVE 1 TO RETURN-CODE
                   STOP RUN
               END-IF
           END-PERFORM

           CLOSE ARCH-ENTRADA
           CLOSE ARCH-SALIDA
           STOP RUN.

      * PROCESAR-LINEA: trata una orden. Primero limpio las variables
      * para no arrastrar datos de la linea anterior.
       PROCESAR-LINEA.
           MOVE SPACES TO WS-ID-ORDEN WS-COD-FONDO WS-TIPO-OP
                          WS-PART-TXT WS-VL-TXT WS-EXTRA-TXT
                          REG-SALIDA
           MOVE 0 TO WS-PART WS-VL WS-IMPORTE WS-CAMPOS-CONT

      * Separo los 5 campos (un sexto receptor detecta campos de mas)
      * UNSTRING corta la linea por cada ; y TALLYING cuenta
      * cuantos campos ha rellenado.
           UNSTRING FUNCTION TRIM(REG-ENTRADA) DELIMITED BY ";"
               INTO WS-ID-ORDEN
                    WS-COD-FONDO
                    WS-TIPO-OP
                    WS-PART-TXT
                    WS-VL-TXT
                    WS-EXTRA-TXT
               TALLYING IN WS-CAMPOS-CONT
           END-UNSTRING

           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-TIPO-OP))
               TO WS-TIPO-OP

      * Compruebo que vengan los 5 campos obligatorios
      * EXIT PARAGRAPH sale del parrafo y pasa a la siguiente linea.
           IF WS-CAMPOS-CONT NOT = 5
              OR WS-EXTRA-TXT NOT = SPACES
              OR FUNCTION TRIM(WS-ID-ORDEN) = SPACES
              OR FUNCTION TRIM(WS-COD-FONDO) = SPACES
              OR FUNCTION TRIM(WS-TIPO-OP) = SPACES
              OR FUNCTION TRIM(WS-PART-TXT) = SPACES
              OR FUNCTION TRIM(WS-VL-TXT) = SPACES
               PERFORM ARMAR-ERROR-CAMPOS
               PERFORM ESCRIBIR-SALIDA
               EXIT PARAGRAPH
           END-IF

      * Verifico que sean números validos antes de convertir
      * TEST-NUMVAL devuelve 0 si el texto es un numero valido y
      * NUMVAL lo convierte de texto a numero.
           IF FUNCTION TEST-NUMVAL(FUNCTION TRIM(WS-PART-TXT)) NOT = 0
              OR FUNCTION TEST-NUMVAL(FUNCTION TRIM(WS-VL-TXT)) NOT = 0
               PERFORM ARMAR-ERROR-NUMERO
               PERFORM ESCRIBIR-SALIDA
               EXIT PARAGRAPH
           END-IF

      * Controlo que no pasen de 9 dígitos enteros
           IF FUNCTION ABS(FUNCTION NUMVAL(FUNCTION TRIM(WS-PART-TXT)))
              >= 1000000000
           OR FUNCTION ABS(FUNCTION NUMVAL(FUNCTION TRIM(WS-VL-TXT)))
              >= 1000000000
               PERFORM ARMAR-ERROR-RANGO
               PERFORM ESCRIBIR-SALIDA
               EXIT PARAGRAPH
           END-IF

           COMPUTE WS-PART =
               FUNCTION NUMVAL(FUNCTION TRIM(WS-PART-TXT))
           COMPUTE WS-VL =
               FUNCTION NUMVAL(FUNCTION TRIM(WS-VL-TXT))

      * Si meten mas de 6 decimales lo rechazo sin recortar
           IF WS-PART NOT =
              FUNCTION NUMVAL(FUNCTION TRIM(WS-PART-TXT))
           OR WS-VL NOT =
              FUNCTION NUMVAL(FUNCTION TRIM(WS-VL-TXT))
               PERFORM ARMAR-ERROR-PRECISION
               PERFORM ESCRIBIR-SALIDA
               EXIT PARAGRAPH
           END-IF

      * Uso EVALUATE para asegurar que siempre se escriba salida
      * EVALUATE es como un switch: entra en la primera condicion que
      * se cumple. ROUNDED redondea y ON SIZE ERROR salta si el
      * resultado no cabe en la variable.
           EVALUATE TRUE
               WHEN WS-TIPO-OP NOT = "COMPRA"
                AND WS-TIPO-OP NOT = "VENTA"
                   STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                          FUNCTION TRIM(WS-COD-FONDO) ";"
                          FUNCTION TRIM(WS-TIPO-OP) ";"
                          "0.00;ERROR;OPERACION_NO_VALIDA"
                          DELIMITED BY SIZE INTO REG-SALIDA
                   END-STRING
               WHEN WS-PART <= 0 OR WS-VL <= 0
                   STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                          FUNCTION TRIM(WS-COD-FONDO) ";"
                          FUNCTION TRIM(WS-TIPO-OP) ";"
                          "0.00;ERROR;DATOS_INVALIDOS"
                          DELIMITED BY SIZE INTO REG-SALIDA
                   END-STRING
               WHEN OTHER
                   COMPUTE WS-IMPORTE ROUNDED = WS-PART * WS-VL
                       ON SIZE ERROR
                           PERFORM ARMAR-ERROR-IMPORTE
                       NOT ON SIZE ERROR
                           MOVE WS-IMPORTE TO WS-IMPORTE-EDIT
                           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                                  FUNCTION TRIM(WS-COD-FONDO) ";"
                                  FUNCTION TRIM(WS-TIPO-OP) ";"
                                  FUNCTION TRIM(WS-IMPORTE-EDIT) ";"
                                  "OK;CALCULADO"
                                  DELIMITED BY SIZE INTO REG-SALIDA
                           END-STRING
                   END-COMPUTE
           END-EVALUATE

           PERFORM ESCRIBIR-SALIDA.

      * ESCRIBIR-SALIDA: unico sitio donde escribo. Asi el control
      * de errores de escritura no se repite.
       ESCRIBIR-SALIDA.
           WRITE REG-SALIDA
           IF WS-FS-SAL NOT = "00"
               DISPLAY "Error escribiendo salida. Status: " WS-FS-SAL
               MOVE 1 TO RETURN-CODE
               STOP RUN
           END-IF.

      * Párrafos auxiliares para montar las lineas de error
      * STRING une varios textos en la linea de salida.
       ARMAR-ERROR-CAMPOS.
           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                  FUNCTION TRIM(WS-COD-FONDO) ";"
                  FUNCTION TRIM(WS-TIPO-OP) ";"
                  "0.00;ERROR;CAMPOS_INCOMPLETOS"
                  DELIMITED BY SIZE INTO REG-SALIDA
           END-STRING.

       ARMAR-ERROR-NUMERO.
           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                  FUNCTION TRIM(WS-COD-FONDO) ";"
                  FUNCTION TRIM(WS-TIPO-OP) ";"
                  "0.00;ERROR;NUMERO_NO_VALIDO"
                  DELIMITED BY SIZE INTO REG-SALIDA
           END-STRING.

       ARMAR-ERROR-RANGO.
           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                  FUNCTION TRIM(WS-COD-FONDO) ";"
                  FUNCTION TRIM(WS-TIPO-OP) ";"
                  "0.00;ERROR;NUMERO_FUERA_DE_RANGO"
                  DELIMITED BY SIZE INTO REG-SALIDA
           END-STRING.

       ARMAR-ERROR-PRECISION.
           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                  FUNCTION TRIM(WS-COD-FONDO) ";"
                  FUNCTION TRIM(WS-TIPO-OP) ";"
                  "0.00;ERROR;PRECISION_EXCEDIDA"
                  DELIMITED BY SIZE INTO REG-SALIDA
           END-STRING.

       ARMAR-ERROR-IMPORTE.
           STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                  FUNCTION TRIM(WS-COD-FONDO) ";"
                  FUNCTION TRIM(WS-TIPO-OP) ";"
                  "0.00;ERROR;IMPORTE_FUERA_DE_RANGO"
                  DELIMITED BY SIZE INTO REG-SALIDA
           END-STRING.