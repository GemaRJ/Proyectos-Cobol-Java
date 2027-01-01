USE ordenes_fondos_proyecto;

-- ============================================================
-- CONSULTAS BÁSICAS
-- ============================================================

-- Ver qué tablas existen en la base de datos
SHOW TABLES FROM ordenes_fondos_proyecto;

-- Resultado esperado (3 tablas):
-- +-----------------------------------+
-- | Tables_in_ordenes_fondos_proyecto |
-- +-----------------------------------+
-- | FONDO                             |
-- | ORDEN_FONDO                       |
-- | RESULTADO_ORDEN                   |
-- +-----------------------------------+

-- Ver los datos de una tabla concreta
SELECT * FROM ordenes_fondos_proyecto.ORDEN_FONDO;

-- Resultado esperado (6 filas):
-- +----------+--------------+----------------+-----------------+-------------------+
-- | id_orden | codigo_fondo | tipo_operacion | participaciones | valor_liquidativo |
-- +----------+--------------+----------------+-----------------+-------------------+
-- | ORD001   | FONDO-INT-01 | COMPRA         |       10.500000 |         20.000000 |
-- | ORD002   | FONDO-EUR-02 | VENTA          |        5.000000 |         35.400000 |
-- | ORD003   | FONDO-INT-01 | COMPRA         |        0.000000 |         20.000000 |
-- | ORD004   | FONDO-EUR-02 | VENTA          |       -5.000000 |         35.400000 |
-- | ORD005   | FONDO-INT-01 | TRASPASO       |       10.000000 |         20.000000 |
-- | ORD006   | FONDO-INT-01 | COMPRA         |       12.345600 |         20.000000 |
-- +----------+--------------+----------------+-----------------+-------------------+


-- ============================================================
-- CONSULTAS DE PRÁCTICA
-- ============================================================

-- 1. Muestra el id_orden, codigo_fondo, tipo_operacion, importe_calculado y
-- detalle_proceso de todas las órdenes del fondo 'FONDO-INT-01' cuyo
-- estado_proceso sea 'ERROR', ordenadas por id_orden de forma ascendente.

SELECT ORDEN_FONDO.id_orden,
       ORDEN_FONDO.codigo_fondo,
       ORDEN_FONDO.tipo_operacion,
       RESULTADO_ORDEN.importe_calculado,
       RESULTADO_ORDEN.detalle_proceso
FROM ORDEN_FONDO
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
WHERE ORDEN_FONDO.codigo_fondo = 'FONDO-INT-01'
  AND RESULTADO_ORDEN.estado_proceso = 'ERROR'
ORDER BY ORDEN_FONDO.id_orden ASC;

-- Resultado esperado (2 filas):
-- +----------+--------------+----------------+-------------------+---------------------+
-- | id_orden | codigo_fondo | tipo_operacion | importe_calculado | detalle_proceso     |
-- +----------+--------------+----------------+-------------------+---------------------+
-- | ORD003   | FONDO-INT-01 | COMPRA         |              0.00 | DATOS_INVALIDOS     |
-- | ORD005   | FONDO-INT-01 | TRASPASO       |              0.00 | OPERACION_NO_VALIDA |
-- +----------+--------------+----------------+-------------------+---------------------+

-- 2. Muestra el id_orden, codigo_fondo, participaciones, importe_calculado y
-- estado_proceso de las órdenes cuyo tipo_operacion sea 'COMPRA' y su
-- estado_proceso sea 'OK', ordenadas por importe_calculado de mayor a menor.

SELECT ORDEN_FONDO.id_orden,
       ORDEN_FONDO.codigo_fondo,
       ORDEN_FONDO.participaciones,
       RESULTADO_ORDEN.importe_calculado,
       RESULTADO_ORDEN.estado_proceso
FROM ORDEN_FONDO
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
WHERE ORDEN_FONDO.tipo_operacion = 'COMPRA'
  AND RESULTADO_ORDEN.estado_proceso = 'OK'
ORDER BY RESULTADO_ORDEN.importe_calculado DESC;

-- Resultado esperado (2 filas):
-- +----------+--------------+-----------------+-------------------+----------------+
-- | id_orden | codigo_fondo | participaciones | importe_calculado | estado_proceso |
-- +----------+--------------+-----------------+-------------------+----------------+
-- | ORD006   | FONDO-INT-01 |       12.345600 |            246.91 | OK             |
-- | ORD001   | FONDO-INT-01 |       10.500000 |            210.00 | OK             |
-- +----------+--------------+-----------------+-------------------+----------------+

-- 3. Muestra cada codigo_fondo y cuántas órdenes tiene en total
-- (sin importar si están en 'OK' o 'ERROR'), ordenado por codigo_fondo ascendente.

SELECT ORDEN_FONDO.codigo_fondo,
       COUNT(*) AS total_ordenes
FROM ORDEN_FONDO
GROUP BY ORDEN_FONDO.codigo_fondo
ORDER BY ORDEN_FONDO.codigo_fondo ASC;

-- Resultado esperado (2 filas):
-- +--------------+---------------+
-- | codigo_fondo | total_ordenes |
-- +--------------+---------------+
-- | FONDO-EUR-02 |             2 |
-- | FONDO-INT-01 |             4 |
-- +--------------+---------------+

-- 4. Muestra cada tipo_operacion y cuántas órdenes hay de cada tipo en
-- ORDEN_FONDO, ordenado por tipo_operacion ascendente.

SELECT ORDEN_FONDO.tipo_operacion,
       COUNT(*) AS ordenes_totales
FROM ORDEN_FONDO
GROUP BY ORDEN_FONDO.tipo_operacion
ORDER BY ORDEN_FONDO.tipo_operacion ASC;

-- Resultado esperado (3 filas):
-- +----------------+-----------------+
-- | tipo_operacion | ordenes_totales |
-- +----------------+-----------------+
-- | COMPRA         |               3 |
-- | TRASPASO       |               1 |
-- | VENTA          |               2 |
-- +----------------+-----------------+

/*
-- 5. Ejemplo teórico de WHERE con IS NULL (no ejecutable en ordenes_fondos_proyecto).
-- La tabla ORDEN_INTERNACIONAL no forma parte de 01_crear_y_cargar_bd.sql; se deja
-- como referencia porque todas las columnas de este proyecto son NOT NULL.

SELECT ORDEN_INTERNACIONAL.id_orden,
       ORDEN_INTERNACIONAL.estado_orden,
       ORDEN_INTERNACIONAL.fecha_valor
FROM ORDEN_INTERNACIONAL
WHERE ORDEN_INTERNACIONAL.fecha_valor IS NULL
ORDER BY ORDEN_INTERNACIONAL.id_orden ASC;

-- Resultado esperado en ese esquema externo (3 filas):
-- +----------+--------------+-------------+
-- | id_orden | estado_orden | fecha_valor |
-- +----------+--------------+-------------+
-- | OI04     | PENDIENTE    | NULL        |
-- | OI05     | ANULADA      | NULL        |
-- | OI06     | PENDIENTE    | NULL        |
-- +----------+--------------+-------------+
*/

-- 6. Ejemplo de SUM con GROUP BY (sin HAVING).
-- Muestra cada codigo_fondo y el importe total calculado de sus órdenes válidas
-- (estado_proceso = 'OK'), ordenado de mayor a menor importe total.

SELECT ORDEN_FONDO.codigo_fondo,
       SUM(RESULTADO_ORDEN.importe_calculado) AS importe_total_calculado
FROM ORDEN_FONDO
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
WHERE RESULTADO_ORDEN.estado_proceso = 'OK'
GROUP BY ORDEN_FONDO.codigo_fondo
ORDER BY SUM(RESULTADO_ORDEN.importe_calculado) DESC;

-- Resultado esperado (2 filas):
-- +--------------+-------------------------+
-- | codigo_fondo | importe_total_calculado |
-- +--------------+-------------------------+
-- | FONDO-INT-01 |                  456.91 |
-- | FONDO-EUR-02 |                  177.00 |
-- +--------------+-------------------------+

-- 7. Ejemplo de SUM + COUNT + GROUP BY + HAVING.
-- Muestra cada codigo_fondo, cuántas órdenes válidas tiene y su importe total
-- calculado, únicamente para los fondos cuyo importe total supere 200.
-- FONDO-EUR-02 suma 177.00, así que queda descartado por el HAVING.

SELECT ORDEN_FONDO.codigo_fondo,
       COUNT(*) AS total_ordenes_validas,
       SUM(RESULTADO_ORDEN.importe_calculado) AS importe_total_calculado
FROM ORDEN_FONDO
INNER JOIN RESULTADO_ORDEN
    ON ORDEN_FONDO.id_orden = RESULTADO_ORDEN.id_orden
WHERE RESULTADO_ORDEN.estado_proceso = 'OK'
GROUP BY ORDEN_FONDO.codigo_fondo
HAVING SUM(RESULTADO_ORDEN.importe_calculado) > 200
ORDER BY SUM(RESULTADO_ORDEN.importe_calculado) DESC;

-- Resultado esperado (1 fila):
-- +--------------+-----------------------+-------------------------+
-- | codigo_fondo | total_ordenes_validas | importe_total_calculado |
-- +--------------+-----------------------+-------------------------+
-- | FONDO-INT-01 |                     2 |                  456.91 |
-- +--------------+-----------------------+-------------------------+

/*
============================================================
ORDEN FIJO DE ESCRITURA EN SQL (plantilla de referencia)
============================================================

SELECT columna_grupo, COUNT(*) AS total                -- 1. Qué muestras (con comas)
FROM TABLA_PRINCIPAL                                   -- 2. Tabla de partida
INNER JOIN TABLA_SECUNDARIA                            -- 3. Solo si necesitas otra tabla
    ON TABLA_PRINCIPAL.clave = TABLA_SECUNDARIA.clave
WHERE columna_texto = 'VALOR'                          -- 4. Filtra filas ANTES (con AND / OR)
  AND columna_numero > 0
GROUP BY columna_grupo                                 -- 5. Cómo haces los grupos (sin COUNT/SUM)
HAVING COUNT(*) > 1                                    -- 6. Filtra grupos DESPUÉS (con AND / OR)
ORDER BY columna_grupo ASC;                            -- 7. Orden final (ASC o DESC)


============================================================
REGLAS DE ORO PARA NO FALLAR
============================================================

- Regla del espejo en GROUP BY: toda columna normal del SELECT (lo que no va
  dentro de COUNT, SUM, AVG, MAX o MIN) tiene que aparecer exactamente igual
  en el GROUP BY, ni una columna de más ni de menos.

- Comas frente a AND / OR: entre columnas del SELECT y del GROUP BY se pone
  coma (,). Entre condiciones del WHERE y del HAVING se pone AND o OR, nunca comas.

- WHERE frente a HAVING: WHERE filtra filas individuales antes de agrupar
  (por ejemplo, estado_proceso = 'OK'); HAVING filtra los grupos ya formados
  después de agrupar (por ejemplo, SUM(importe) > 200).

- Cuándo poner JOIN (y cuál): añade un JOIN únicamente si necesitas una columna
  que no existe en tu tabla actual o si buscas qué registros no tienen pareja.
  Usa INNER JOIN si solo te interesan los que coinciden, y LEFT JOIN si quieres
  conservar todos los de la tabla izquierda (combinado con
  WHERE tabla_derecha.clave IS NULL para sacar los que faltan).

- Con NULL, nunca =: escribe siempre IS NULL o IS NOT NULL, nunca = NULL ni <> NULL.

- Diferencia entre los 3 COUNT: COUNT(*) cuenta todas las filas, COUNT(columna)
  ignora los NULL, y COUNT(DISTINCT columna) cuenta valores únicos sin repetir.
*/