CREATE DATABASE IF NOT EXISTS ordenes_fondos_proyecto
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE ordenes_fondos_proyecto;

CREATE TABLE FONDO (
    codigo_fondo VARCHAR(25) PRIMARY KEY
);

CREATE TABLE ORDEN_FONDO (
    id_orden          VARCHAR(20)   PRIMARY KEY,
    codigo_fondo      VARCHAR(25)   NOT NULL,
    tipo_operacion    VARCHAR(15)   NOT NULL,
    participaciones   DECIMAL(15,6) NOT NULL,
    valor_liquidativo DECIMAL(15,6) NOT NULL,
    FOREIGN KEY (codigo_fondo) REFERENCES FONDO(codigo_fondo)
);

CREATE TABLE RESULTADO_ORDEN (
    id_orden          VARCHAR(20)   PRIMARY KEY,
    importe_calculado DECIMAL(14,2) NOT NULL,
    estado_proceso    VARCHAR(10)   NOT NULL,
    detalle_proceso   VARCHAR(30)   NOT NULL,
    FOREIGN KEY (id_orden) REFERENCES ORDEN_FONDO(id_orden)
);

INSERT INTO FONDO (codigo_fondo) VALUES
('FONDO-INT-01'),
('FONDO-EUR-02');

INSERT INTO ORDEN_FONDO (id_orden, codigo_fondo, tipo_operacion, participaciones, valor_liquidativo) VALUES
('ORD001', 'FONDO-INT-01', 'COMPRA',   10.500000, 20.000000),
('ORD002', 'FONDO-EUR-02', 'VENTA',     5.000000, 35.400000),
('ORD003', 'FONDO-INT-01', 'COMPRA',    0.000000, 20.000000),
('ORD004', 'FONDO-EUR-02', 'VENTA',    -5.000000, 35.400000),
('ORD005', 'FONDO-INT-01', 'TRASPASO', 10.000000, 20.000000),
('ORD006', 'FONDO-INT-01', 'COMPRA',   12.345600, 20.000000);

INSERT INTO RESULTADO_ORDEN (id_orden, importe_calculado, estado_proceso, detalle_proceso) VALUES
('ORD001', 210.00, 'OK',    'CALCULADO'),
('ORD002', 177.00, 'OK',    'CALCULADO'),
('ORD003',   0.00, 'ERROR', 'DATOS_INVALIDOS'),
('ORD004',   0.00, 'ERROR', 'DATOS_INVALIDOS'),
('ORD005',   0.00, 'ERROR', 'OPERACION_NO_VALIDA'),
('ORD006', 246.91, 'OK',    'CALCULADO');