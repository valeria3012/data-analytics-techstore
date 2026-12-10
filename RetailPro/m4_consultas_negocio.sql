-- Motor utilizado: SQL Server 2025 Express
-- Pre-entrega 4: Consultas SQL de negocio
-- Proyecto: RetailPro | Base de datos: Ventas_Tech_DB

USE Ventas_Tech_DB;
GO

-- ============================================================
-- CONSULTA 1: Resumen ejecutivo mensual
-- ============================================================
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(18,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- ============================================================
-- CONSULTA 2: Ranking de los 5 productos por facturación
-- ============================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- ============================================================
-- CONSULTA 3: Clientes recurrentes
-- ============================================================
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC, id_cliente ASC;

-- ============================================================
-- CONSULTA 4: Productos por encima o por debajo del promedio
-- ============================================================
;WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- ============================================================
-- HALLAZGOS DE NEGOCIO (datos de marzo de 2024)
-- ============================================================
-- 1. En marzo se facturaron 6444.00 en 10 pedidos, con un ticket
--    promedio de 644.40.
-- 2. El producto 1 generó 3600.00, aproximadamente el 55.87% de
--    la facturación total, con 3 unidades vendidas.
-- 3. Los 5 clientes realizaron 2 pedidos cada uno. El cliente 1
--    fue el de mayor gasto total, con 2640.00.
