IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCULO-FONDOS. *> Nombre interno del programa

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           *> Conecta ARCH-ENTRADA con el archivo físico que escribe Java

           SELECT ARCH-ENTRADA ASSIGN TO "data/ordenes_entrada.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-ENT.

           *> Conecta ARCH-SALIDA con el archivo donde se guardarán resultados

           SELECT ARCH-SALIDA ASSIGN TO "data/ordenes_salida.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-SAL.

       DATA DIVISION.
       FILE SECTION.
       *> Estructura de línea para el archivo de entrada (hasta 300 chars)
       FD  ARCH-ENTRADA.
       01  REG-ENTRADA          PIC X(300).

       *> Estructura de línea para el archivo de salida (hasta 300 chars)
       FD  ARCH-SALIDA.
       01  REG-SALIDA           PIC X(300).

       WORKING-STORAGE SECTION.
       *> Variables de control de archivos y fin de lectura
       01  WS-FS-ENT            PIC XX VALUE "00". *> "00" = estado OK
       01  WS-FS-SAL            PIC XX VALUE "00".
       01  WS-FIN               PIC X  VALUE "N".  *> "N" = seguir, "S" = fin

       *> Campos recibidos en texto separados por ";"
       01  WS-ID-ORDEN          PIC X(20).
       01  WS-COD-FONDO         PIC X(25).
       01  WS-TIPO-OP           PIC X(10).
       01  WS-PART-TXT          PIC X(25).
       01  WS-VL-TXT            PIC X(25).

       *> Campos numéricos para operar (V = posición decimal implícita)
       01  WS-PART              PIC 9(9)V99 VALUE 0.
       01  WS-VL                PIC 9(9)V99 VALUE 0.
       01  WS-IMPORTE           PIC 9(12)V99 VALUE 0.
       *> Formato de salida sin ceros sobrantes a la izquierda y con 2 decimales
       01  WS-IMPORTE-EDIT      PIC Z(11)9.99.

       PROCEDURE DIVISION.
       INICIO.
           *> Abre entrada para leer y salida para escribir
           OPEN INPUT ARCH-ENTRADA
           OPEN OUTPUT ARCH-SALIDA

           *> Si no se pudo abrir bien el archivo de entrada, corta aquí
           IF WS-FS-ENT NOT = "00"
               DISPLAY "Error abriendo ordenes_entrada.txt. Status: " WS-FS-ENT
               CLOSE ARCH-ENTRADA
               CLOSE ARCH-SALIDA
               STOP RUN
           END-IF

           *> Lee línea a línea hasta llegar al final del archivo ("S")
           PERFORM UNTIL WS-FIN = "S"
               READ ARCH-ENTRADA INTO REG-ENTRADA
                   AT END
                       MOVE "S" TO WS-FIN
                   NOT AT END
                       *> Ignora líneas en blanco
                       IF FUNCTION TRIM(REG-ENTRADA) NOT = SPACES
                           PERFORM PROCESAR-LINEA
                       END-IF
               END-READ
           END-PERFORM

           *> Cierra ambos archivos y termina el programa
           CLOSE ARCH-ENTRADA
           CLOSE ARCH-SALIDA
           STOP RUN.

       PROCESAR-LINEA.
           *> Limpia variables de texto y salida antes de procesar la línea
           MOVE SPACES TO WS-ID-ORDEN WS-COD-FONDO WS-TIPO-OP
                          WS-PART-TXT WS-VL-TXT REG-SALIDA
           *> Reinicia acumuladores numéricos a 0
           MOVE 0 TO WS-PART WS-VL WS-IMPORTE

           *> Separa los 5 campos usando ";" como delimitador
           UNSTRING FUNCTION TRIM(REG-ENTRADA) DELIMITED BY ";"
               INTO WS-ID-ORDEN
                    WS-COD-FONDO
                    WS-TIPO-OP
                    WS-PART-TXT
                    WS-VL-TXT
           END-UNSTRING

           *> Normaliza tipo de operación a mayúsculas y sin espacios
           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-TIPO-OP))
               TO WS-TIPO-OP

           *> Convierte participaciones y valor liquidativo de texto a número
           COMPUTE WS-PART = FUNCTION NUMVAL(FUNCTION TRIM(WS-PART-TXT))
           COMPUTE WS-VL   = FUNCTION NUMVAL(FUNCTION TRIM(WS-VL-TXT))

           *> Valida operación y que las cantidades sean mayores que cero
           IF WS-TIPO-OP NOT = "COMPRA" AND WS-TIPO-OP NOT = "VENTA"
               STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                      FUNCTION TRIM(WS-COD-FONDO) ";"
                      FUNCTION TRIM(WS-TIPO-OP) ";"
                      "0.00;ERROR;OPERACION_NO_VALIDA"
                      DELIMITED BY SIZE INTO REG-SALIDA
               END-STRING
           ELSE IF WS-PART <= 0 OR WS-VL <= 0
               STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                      FUNCTION TRIM(WS-COD-FONDO) ";"
                      FUNCTION TRIM(WS-TIPO-OP) ";"
                      "0.00;ERROR;DATOS_INVALIDOS"
                      DELIMITED BY SIZE INTO REG-SALIDA
               END-STRING
           ELSE
               *> Calcula el importe redondeando a 2 decimales y arma la salida
               COMPUTE WS-IMPORTE ROUNDED = WS-PART * WS-VL
               MOVE WS-IMPORTE TO WS-IMPORTE-EDIT
               STRING FUNCTION TRIM(WS-ID-ORDEN) ";"
                      FUNCTION TRIM(WS-COD-FONDO) ";"
                      FUNCTION TRIM(WS-TIPO-OP) ";"
                      FUNCTION TRIM(WS-IMPORTE-EDIT) ";"
                      "OK;CALCULADO"
                      DELIMITED BY SIZE INTO REG-SALIDA
               END-STRING
           END-IF

           *> Escribe la línea resultante en ordenes_salida.txt
           WRITE REG-SALIDA.