/* ============================================================================
   PROYECTO FINAL INTEGRADOR - SOLUCIÓN ANALÍTICA DE EXTREMO A EXTREMO
   Empresa: TechNova Store (Venta de Artículos Electrónicos y Tecnología)
   Motor: SQL Server
   ============================================================================ */

-- 0. CREACIÓN DE BASE DE DATOS Y ESQUEMAS
IF DB_ID('TechNova_DW') IS NULL
BEGIN
    CREATE DATABASE TechNova_DW;
END
GO

USE TechNova_DW;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'stg') EXEC('CREATE SCHEMA stg');
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dw')  EXEC('CREATE SCHEMA dw');
GO

/* ============================================================================
   CAPA STAGING (DATOS TRANSACCIONALES CRUDOS CON ERRORES INTENCIONALES)
   Simula la ingesta desde un sistema transaccional / POS antes del ETL.
   ============================================================================ */
DROP TABLE IF EXISTS stg.ventas_crudas;
CREATE TABLE stg.ventas_crudas (
    id_transaccion   INT IDENTITY(1,1) PRIMARY KEY,
    fecha_venta      DATE,
    sku_producto     VARCHAR(20),
    nombre_producto  VARCHAR(100),
    categoria_raw    VARCHAR(50),
    marca_raw        VARCHAR(50),
    id_cliente       VARCHAR(20),
    nombre_cliente   VARCHAR(100),
    segmento_cliente VARCHAR(50),
    sucursal_raw     VARCHAR(50),
    ciudad_raw       VARCHAR(50),
    cantidad         INT,
    precio_unitario  DECIMAL(10,2),
    costo_unitario   DECIMAL(10,2)
);

-- Inserción de datos crudos (incluye nulos, espacios extra y mayúsculas/minúsculas mezcladas)
INSERT INTO stg.ventas_crudas 
(fecha_venta, sku_producto, nombre_producto, categoria_raw, marca_raw, id_cliente, nombre_cliente, segmento_cliente, sucursal_raw, ciudad_raw, cantidad, precio_unitario, costo_unitario)
VALUES
('2025-01-15', 'LAP-001', 'Laptop Pro 15 i7 16GB', '  laptops ', 'dell', 'CLI-01', 'Corporación Alfa S.A.', 'Corporativo', 'Sucursal Central', 'San Salvador', 3, 1150.00, 890.00),
('2025-01-22', 'MON-010', 'Monitor Curvo 27" 144Hz', 'MONITORS', 'Samsung', 'CLI-02', 'Carlos Mendoza', NULL, 'sucursal norte', 'San Salvador', 2, 320.00, 230.00),
('2025-02-10', 'PER-005', 'Teclado Mecánico RGB', 'perifericos', 'LOGITECH', 'CLI-03', NULL, 'Consumidor Final', 'Sucursal Occidente', 'Santa Ana', 5, 85.00, 52.00),
('2025-02-18', 'CMP-020', 'SSD NVMe 1TB Gen4', 'Componentes ', 'kingston', 'CLI-01', 'Corporación Alfa S.A.', 'Corporativo', 'Sucursal Central', 'San Salvador', 10, 95.00, 64.00),
('2025-03-05', 'LAP-002', 'Ultrabook Air 13 M2', 'Laptops', 'APPLE', 'CLI-04', 'Estudio Creativo Beta', 'PYME', 'Sucursal Central', 'San Salvador', 2, 1350.00, 1080.00),
('2025-03-19', 'RED-008', 'Router WiFi 6 Mesh', 'redes', 'tp-link', 'CLI-05', 'Laura Jiménez', 'Consumidor Final', 'Sucursal Oriente', 'San Miguel', 4, 140.00, 92.00),
('2025-04-08', 'MON-011', 'Monitor 24" IPS FHD', 'Monitores', 'LG', 'CLI-06', 'TechSolutions SV', 'PYME', 'sucursal norte', 'San Salvador', 6, 180.00, 125.00),
('2025-04-25', 'PER-006', 'Mouse Inalámbrico Ergonomic', 'Periféricos', 'Logitech', 'CLI-02', 'Carlos Mendoza', NULL, 'Sucursal Central', 'San Salvador', 3, 65.00, 38.00),
('2025-05-12', 'LAP-001', 'Laptop Pro 15 i7 16GB', 'laptops', 'Dell', 'CLI-07', 'Inversiones del Sur', 'Corporativo', 'Sucursal Oriente', 'San Miguel', 4, 1150.00, 890.00),
('2025-05-29', 'CMP-021', 'Memoria RAM 32GB DDR5', 'COMPONENTES', 'Corsair', 'CLI-04', 'Estudio Creativo Beta', 'PYME', 'Sucursal Central', 'San Salvador', 4, 130.00, 88.00),
('2025-06-14', 'PER-007', 'Audífonos Noise Cancelling', 'Perifericos', 'Sony', 'CLI-08', 'Sofía Castro', 'Consumidor Final', 'Sucursal Occidente', 'Santa Ana', 2, 210.00, 145.00),
('2025-06-27', 'LAP-003', 'Laptop Gamer RTX 4060', 'Laptops', 'ASUS', 'CLI-09', 'Gaming Arena SV', 'PYME', 'Sucursal Central', 'San Salvador', 3, 1450.00, 1120.00),
('2025-07-09', 'MON-010', 'Monitor Curvo 27" 144Hz', 'Monitores', 'SAMSUNG', 'CLI-01', 'Corporación Alfa S.A.', 'Corporativo', 'Sucursal Central', 'San Salvador', 5, 320.00, 230.00),
('2025-07-21', 'RED-009', 'Switch Gigabit 24 Puertos', 'Redes', 'Cisco', 'CLI-06', 'TechSolutions SV', 'PYME', 'sucursal norte', 'San Salvador', 2, 290.00, 210.00),
('2025-08-11', 'CMP-020', 'SSD NVMe 1TB Gen4', 'Componentes', 'Kingston', 'CLI-10', 'Diego Ramírez', NULL, 'Sucursal Occidente', 'Santa Ana', 3, 95.00, 64.00),
('2025-08-26', 'LAP-002', 'Ultrabook Air 13 M2', 'laptops', 'Apple', 'CLI-07', 'Inversiones del Sur', 'Corporativo', 'Sucursal Oriente', 'San Miguel', 3, 1350.00, 1080.00),
('2025-09-15', 'PER-005', 'Teclado Mecánico RGB', 'Periféricos', 'logitech', 'CLI-09', 'Gaming Arena SV', 'PYME', 'Sucursal Central', 'San Salvador', 8, 85.00, 52.00),
('2025-10-04', 'LAP-003', 'Laptop Gamer RTX 4060', 'Laptops', 'Asus', 'CLI-05', 'Laura Jiménez', 'Consumidor Final', 'Sucursal Oriente', 'San Miguel', 1, 1450.00, 1120.00),
('2025-11-18', 'MON-011', 'Monitor 24" IPS FHD', 'Monitores', 'lg', 'CLI-01', 'Corporación Alfa S.A.', 'Corporativo', 'Sucursal Central', 'San Salvador', 12, 180.00, 125.00),
('2025-12-05', 'LAP-001', 'Laptop Pro 15 i7 16GB', 'Laptops', 'DELL', 'CLI-06', 'TechSolutions SV', 'PYME', 'Sucursal Norte', 'San Salvador', 5, 1150.00, 890.00);
GO

/* ============================================================================
   FASE 1: MODELADO DE DATOS (ESQUEMA DE ESTRELLA CON INTEGRIDAD REFERENCIAL)
   1 Fact Table (dw.fact_ventas) + 4 Dimensiones (Tiempo, Producto, Cliente, Sucursal)
   ============================================================================ */

-- Limpieza previa ordenada (primero tabla de hechos, luego dimensiones)
DROP TABLE IF EXISTS dw.fact_ventas;
DROP TABLE IF EXISTS dw.dim_tiempo;
DROP TABLE IF EXISTS dw.dim_producto;
DROP TABLE IF EXISTS dw.dim_cliente;
DROP TABLE IF EXISTS dw.dim_sucursal;
GO

-- Dimensión 1: Tiempo
CREATE TABLE dw.dim_tiempo (
    tiempo_key     INT PRIMARY KEY, -- Formato YYYYMMDD
    fecha          DATE NOT NULL UNIQUE,
    anio           INT NOT NULL,
    trimestre      VARCHAR(5) NOT NULL,
    mes_numero     INT NOT NULL,
    mes_nombre     VARCHAR(20) NOT NULL,
    dia_semana     VARCHAR(20) NOT NULL
);

-- Dimensión 2: Producto
CREATE TABLE dw.dim_producto (
    producto_key    INT IDENTITY(1,1) PRIMARY KEY,
    sku_producto    VARCHAR(20) NOT NULL UNIQUE,
    nombre_producto VARCHAR(100) NOT NULL,
    categoria       VARCHAR(50) NOT NULL,
    marca           VARCHAR(50) NOT NULL
);

-- Dimensión 3: Cliente
CREATE TABLE dw.dim_cliente (
    cliente_key      INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente       VARCHAR(20) NOT NULL UNIQUE,
    nombre_cliente   VARCHAR(100) NOT NULL,
    segmento_cliente VARCHAR(50) NOT NULL
);

-- Dimensión 4: Sucursal (Geografía/Tienda)
CREATE TABLE dw.dim_sucursal (
    sucursal_key    INT IDENTITY(1,1) PRIMARY KEY,
    nombre_sucursal VARCHAR(50) NOT NULL UNIQUE,
    ciudad          VARCHAR(50) NOT NULL
);

-- Tabla de Hechos: Ventas (Con claves foráneas y restricciones CHECK)
CREATE TABLE dw.fact_ventas (
    venta_key       INT IDENTITY(1,1) PRIMARY KEY,
    id_transaccion  INT NOT NULL UNIQUE,
    tiempo_key      INT NOT NULL,
    producto_key    INT NOT NULL,
    cliente_key     INT NOT NULL,
    sucursal_key    INT NOT NULL,
    cantidad        INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario >= 0),
    costo_unitario  DECIMAL(10,2) NOT NULL CHECK (costo_unitario >= 0),
    ingreso_total   DECIMAL(12,2) NOT NULL,
    costo_total     DECIMAL(12,2) NOT NULL,
    margen_bruto    DECIMAL(12,2) NOT NULL,
    margen_pct      DECIMAL(5,2)  NOT NULL,
    CONSTRAINT FK_Fact_Tiempo   FOREIGN KEY (tiempo_key)   REFERENCES dw.dim_tiempo(tiempo_key),
    CONSTRAINT FK_Fact_Producto FOREIGN KEY (producto_key) REFERENCES dw.dim_producto(producto_key),
    CONSTRAINT FK_Fact_Cliente  FOREIGN KEY (cliente_key)  REFERENCES dw.dim_cliente(cliente_key),
    CONSTRAINT FK_Fact_Sucursal FOREIGN KEY (sucursal_key) REFERENCES dw.dim_sucursal(sucursal_key)
);
GO

/* ============================================================================
   FASE 2: PROCESO ETL (LIMPIEZA DE NULOS, ESTANDARIZACIÓN Y CÁLCULO DE MARGEN)
   ============================================================================ */
CREATE OR ALTER PROCEDURE dw.sp_ejecutar_etl
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Cargar Dimensión Tiempo
    INSERT INTO dw.dim_tiempo (tiempo_key, fecha, anio, trimestre, mes_numero, mes_nombre, dia_semana)
    SELECT DISTINCT
        CAST(CONVERT(VARCHAR(8), fecha_venta, 112) AS INT) AS tiempo_key,
        fecha_venta,
        YEAR(fecha_venta),
        'Q' + CAST(DATEPART(QUARTER, fecha_venta) AS VARCHAR(1)),
        MONTH(fecha_venta),
        DATENAME(MONTH, fecha_venta),
        DATENAME(WEEKDAY, fecha_venta)
    FROM stg.ventas_crudas s
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.dim_tiempo t WHERE t.fecha = s.fecha_venta
    );

    -- 2. Cargar Dimensión Producto (Estandarización de categorías y marcas)
    INSERT INTO dw.dim_producto (sku_producto, nombre_producto, categoria, marca)
    SELECT DISTINCT
        UPPER(LTRIM(RTRIM(sku_producto))),
        LTRIM(RTRIM(nombre_producto)),
        CASE 
            WHEN LOWER(LTRIM(RTRIM(categoria_raw))) LIKE 'laptop%' THEN 'Laptops'
            WHEN LOWER(LTRIM(RTRIM(categoria_raw))) LIKE 'monitor%' THEN 'Monitores'
            WHEN LOWER(LTRIM(RTRIM(categoria_raw))) LIKE 'perif%' THEN 'Periféricos'
            WHEN LOWER(LTRIM(RTRIM(categoria_raw))) LIKE 'component%' THEN 'Componentes'
            WHEN LOWER(LTRIM(RTRIM(categoria_raw))) LIKE 'red%' THEN 'Redes'
            ELSE 'Otros'
        END AS categoria_estandar,
        UPPER(LEFT(LTRIM(RTRIM(marca_raw)), 1)) + LOWER(SUBSTRING(LTRIM(RTRIM(marca_raw)), 2, 50)) AS marca_estandar
    FROM stg.ventas_crudas s
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.dim_producto p WHERE p.sku_producto = UPPER(LTRIM(RTRIM(s.sku_producto)))
    );

    -- 3. Cargar Dimensión Cliente (Limpieza de valores NULL con COALESCE)
    INSERT INTO dw.dim_cliente (id_cliente, nombre_cliente, segmento_cliente)
    SELECT 
        UPPER(LTRIM(RTRIM(id_cliente))),
        MAX(COALESCE(NULLIF(LTRIM(RTRIM(nombre_cliente)), ''), 'Cliente General')),
        MAX(COALESCE(NULLIF(LTRIM(RTRIM(segmento_cliente)), ''), 'No Clasificado'))
    FROM stg.ventas_crudas s
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.dim_cliente c WHERE c.id_cliente = UPPER(LTRIM(RTRIM(s.id_cliente)))
    )
    GROUP BY UPPER(LTRIM(RTRIM(id_cliente)));

    -- 4. Cargar Dimensión Sucursal (Capitalización uniforme)
    INSERT INTO dw.dim_sucursal (nombre_sucursal, ciudad)
    SELECT DISTINCT
        UPPER(LEFT(LTRIM(RTRIM(sucursal_raw)), 1)) + LOWER(SUBSTRING(LTRIM(RTRIM(sucursal_raw)), 2, 50)),
        LTRIM(RTRIM(ciudad_raw))
    FROM stg.ventas_crudas s
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.dim_sucursal su 
        WHERE su.nombre_sucursal = UPPER(LEFT(LTRIM(RTRIM(s.sucursal_raw)), 1)) + LOWER(SUBSTRING(LTRIM(RTRIM(s.sucursal_raw)), 2, 50))
    );

    -- 5. Cargar Tabla de Hechos con Cálculo de Ingresos, Costos y Margen
    INSERT INTO dw.fact_ventas (
        id_transaccion, tiempo_key, producto_key, cliente_key, sucursal_key,
        cantidad, precio_unitario, costo_unitario,
        ingreso_total, costo_total, margen_bruto, margen_pct
    )
    SELECT 
        s.id_transaccion,
        t.tiempo_key,
        p.producto_key,
        c.cliente_key,
        su.sucursal_key,
        s.cantidad,
        s.precio_unitario,
        s.costo_unitario,
        (s.cantidad * s.precio_unitario) AS ingreso_total,
        (s.cantidad * s.costo_unitario)  AS costo_total,
        ((s.cantidad * s.precio_unitario) - (s.cantidad * s.costo_unitario)) AS margen_bruto,
        CAST(
            (((s.cantidad * s.precio_unitario) - (s.cantidad * s.costo_unitario)) / NULLIF((s.cantidad * s.precio_unitario), 0)) * 100 
            AS DECIMAL(5,2)
        ) AS margen_pct
    FROM stg.ventas_crudas s
    INNER JOIN dw.dim_tiempo t    ON s.fecha_venta = t.fecha
    INNER JOIN dw.dim_producto p  ON UPPER(LTRIM(RTRIM(s.sku_producto))) = p.sku_producto
    INNER JOIN dw.dim_cliente c   ON UPPER(LTRIM(RTRIM(s.id_cliente))) = c.id_cliente
    INNER JOIN dw.dim_sucursal su ON UPPER(LEFT(LTRIM(RTRIM(s.sucursal_raw)), 1)) + LOWER(SUBSTRING(LTRIM(RTRIM(s.sucursal_raw)), 2, 50)) = su.nombre_sucursal
    WHERE NOT EXISTS (
        SELECT 1 FROM dw.fact_ventas f WHERE f.id_transaccion = s.id_transaccion
    );
END;
GO

-- Ejecutar el proceso ETL
EXEC dw.sp_ejecutar_etl;
GO

/* ============================================================================
   FASE 3: OPTIMIZACIÓN DE RENDIMIENTO (ÍNDICES, VISTA ANALÍTICA Y MEDICIÓN)
   Nota: En SQL Server se usa SET STATISTICS IO, TIME ON + Plan de Ejecución
   (equivalente funcional a EXPLAIN ANALYZE en PostgreSQL/MySQL).
   ============================================================================ */

-- 3.1 ANTES DE OPTIMIZAR: Consulta analítica directa sin índices en FKs
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT 
    t.anio,
    t.mes_nombre,
    p.categoria,
    su.nombre_sucursal,
    SUM(f.cantidad) AS unidades_vendidas,
    SUM(f.ingreso_total) AS ventas_totales,
    SUM(f.margen_bruto) AS margen_total
FROM dw.fact_ventas f
JOIN dw.dim_tiempo t    ON f.tiempo_key = t.tiempo_key
JOIN dw.dim_producto p  ON f.producto_key = p.producto_key
JOIN dw.dim_sucursal su ON f.sucursal_key = su.sucursal_key
GROUP BY t.anio, t.mes_nombre, p.categoria, su.nombre_sucursal;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- 3.2 OPTIMIZACIÓN REAL: Vista Indexada (Materializada en SQL Server)
DROP VIEW IF EXISTS dw.vw_resumen_ejecutivo;
GO

CREATE VIEW dw.vw_resumen_ejecutivo
WITH SCHEMABINDING
AS
SELECT 
    t.anio,
    t.mes_numero,
    t.mes_nombre,
    p.categoria,
    su.nombre_sucursal,
    SUM(f.cantidad)      AS unidades_vendidas,
    SUM(f.ingreso_total) AS ventas_totales,
    SUM(f.margen_bruto)  AS margen_total,
    COUNT_BIG(*)         AS total_registros
FROM dw.fact_ventas f
INNER JOIN dw.dim_tiempo t    ON f.tiempo_key = t.tiempo_key
INNER JOIN dw.dim_producto p  ON f.producto_key = p.producto_key
INNER JOIN dw.dim_sucursal su ON f.sucursal_key = su.sucursal_key
GROUP BY 
    t.anio,
    t.mes_numero,
    t.mes_nombre,
    p.categoria,
    su.nombre_sucursal;
GO

-- Materializar la vista creando su Índice Clustered Único
CREATE UNIQUE CLUSTERED INDEX IX_VW_ResumenEjecutivo
ON dw.vw_resumen_ejecutivo (anio, mes_numero, categoria, nombre_sucursal);
GO

-- 3.3 DESPUÉS DE OPTIMIZAR: Consulta con NOEXPAND para leer directo del índice materializado
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT 
    anio,
    mes_nombre,
    categoria,
    nombre_sucursal,
    unidades_vendidas,
    ventas_totales,
    margen_total
FROM dw.vw_resumen_ejecutivo WITH (NOEXPAND);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO