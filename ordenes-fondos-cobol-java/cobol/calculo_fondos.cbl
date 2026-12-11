IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCULO-FONDOS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARCH-ENTRADA ASSIGN TO "data/ordenes_entrada.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-ENT.
           SELECT ARCH-SALIDA ASSIGN TO "data/ordenes_salida.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS-SAL.

       DATA DIVISION.
       FILE SECTION.
       FD  ARCH-ENTRADA.
       01  REG-ENTRADA          PIC X(300).

       FD  ARCH-SALIDA.
       01  REG-SALIDA           PIC X(300).

       WORKING-STORAGE SECTION.
       01  WS-FS-ENT            PIC XX VALUE "00".
       01  WS-FS-SAL            PIC XX VALUE "00".
       01  WS-FIN               PIC X  VALUE "N".

       01  WS-ID-ORDEN          PIC X(20).
       01  WS-COD-FONDO         PIC X(25).
       01  WS-TIPO-OP           PIC X(10).
       01  WS-PART-TXT          PIC X(25).
       01  WS-VL-TXT            PIC X(25).

       01  WS-PART              PIC 9(9)V99 VALUE 0.
       01  WS-VL                PIC 9(9)V99 VALUE 0.
       01  WS-IMPORTE           PIC 9(12)V99 VALUE 0.
       01  WS-IMPORTE-EDIT      PIC Z(11)9.99.

       PROCEDURE DIVISION.
       INICIO.
           OPEN INPUT ARCH-ENTRADA
           OPEN OUTPUT ARCH-SALIDA

           IF WS-FS-ENT NOT = "00"
               DISPLAY "Error abriendo ordenes_entrada.txt. Status: " WS-FS-ENT
               CLOSE ARCH-ENTRADA
               CLOSE ARCH-SALIDA
               STOP RUN
           END-IF

           PERFORM UNTIL WS-FIN = "S"
               READ ARCH-ENTRADA INTO REG-ENTRADA
                   AT END
                       MOVE "S" TO WS-FIN
                   NOT AT END
                       IF FUNCTION TRIM(REG-ENTRADA) NOT = SPACES
                           PERFORM PROCESAR-LINEA
                       END-IF
               END-READ
           END-PERFORM

           CLOSE ARCH-ENTRADA
           CLOSE ARCH-SALIDA
           STOP RUN.

       PROCESAR-LINEA.
           MOVE SPACES TO WS-ID-ORDEN WS-COD-FONDO WS-TIPO-OP
                          WS-PART-TXT WS-VL-TXT REG-SALIDA
           MOVE 0 TO WS-PART WS-VL WS-IMPORTE

           UNSTRING FUNCTION TRIM(REG-ENTRADA) DELIMITED BY ";"
               INTO WS-ID-ORDEN
                    WS-COD-FONDO
                    WS-TIPO-OP
                    WS-PART-TXT
                    WS-VL-TXT
           END-UNSTRING

           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-TIPO-OP))
               TO WS-TIPO-OP

           COMPUTE WS-PART = FUNCTION NUMVAL(FUNCTION TRIM(WS-PART-TXT))
           COMPUTE WS-VL   = FUNCTION NUMVAL(FUNCTION TRIM(WS-VL-TXT))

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

           WRITE REG-SALIDA.
           