-- Motor utilizado: SQL Server 2025 Express
-- Proyecto: RetailPro
-- Estudiante: Valeria Iglesias
-- Pre-entrega 5: Consultas con JOINs
-- Título: Cruzando tablas para enriquecer el análisis

USE Ventas_Tech_DB;
GO

-- ============================================================
-- PREPARACIÓN: Incorporación de registros sin ventas
-- ============================================================
-- Se verifica la existencia de cada registro para evitar
-- errores de claves primarias al volver a ejecutar el script.

IF NOT EXISTS (
    SELECT 1 FROM clientes WHERE id_cliente = 6
)
BEGIN
    INSERT INTO clientes
        (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
        (6, 'Julián Ortiz', 'julian@mail.com',
         'Salta', '2024-03-20');
END;

IF NOT EXISTS (
    SELECT 1 FROM clientes WHERE id_cliente = 7
)
BEGIN
    INSERT INTO clientes
        (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
        (7, 'Sofía Paz', 'sofia@mail.com',
         'Neuquén', '2024-03-22');
END;

IF NOT EXISTS (
    SELECT 1 FROM productos WHERE id_producto = 7
)
BEGIN
    INSERT INTO productos
        (id_producto, nombre_producto, id_categoria,
         precio, stock, activo)
    VALUES
        (7, 'Webcam HD', 2, 65.00, 25, 1);
END;


-- CONSULTA 1: Vista base del proyecto (INNER JOIN)
-- ============================================================
-- Propósito: integrar las ventas con la información de clientes,
-- productos y categorías para enriquecer el análisis comercial
-- y preparar la fuente de datos para Power BI.

SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad AS ciudad_cliente,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;

-- Hallazgo: las 10 ventas conservan una facturación de 6444.00.
-- Computación concentra 4950.00 (76.82% del total), evidenciando
-- una elevada concentración de ingresos en esta categoría.


-- ============================================================
-- CONSULTA 2: Clientes sin ventas (LEFT JOIN)
-- ============================================================
-- Propósito: identificar clientes registrados que todavía
-- no realizaron compras, para generar oportunidades de
-- activación comercial desde el área de CRM.

SELECT
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.email,
    c.ciudad,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.id_cliente;

-- Hallazgo: 2 de los 7 clientes registrados (28.57%) nunca
-- compraron; CRM puede contactarlos para incentivar su primera compra.


-- ============================================================
-- CONSULTA 3: Productos sin ventas (LEFT JOIN)
-- ============================================================
-- Propósito: identificar productos del catálogo sin movimiento
-- comercial para detectar oportunidades de promoción y revisar
-- su posicionamiento dentro de la oferta de productos.

SELECT
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio,
    p.stock
FROM productos AS p
LEFT JOIN ventas AS v
    ON p.id_producto = v.id_producto
LEFT JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;

-- Hallazgo: 1 de los 7 productos (14.29%) no registra ventas.
-- Producto debe evaluar la promocion de Webcam HD, con 25 unidades en stock.


-- ============================================================
-- CONSULTA 4: Consolidado por canal (UNION ALL)
-- ============================================================
-- Propósito: comparar la facturación de dos períodos de marzo
-- mediante UNION ALL, conservando todas las operaciones.
-- La columna canal identifica períodos, no canales reales.

SELECT
    canal,
    COUNT(*) AS cantidad_ventas,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Periodo 1: 01 al 10 de marzo' AS canal
    FROM ventas
    WHERE fecha_venta >= '20240301'
      AND fecha_venta < '20240311'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Periodo 2: 11 al 31 de marzo' AS canal
    FROM ventas
    WHERE fecha_venta >= '20240311'
      AND fecha_venta < '20240401'
) AS consolidado
GROUP BY canal
ORDER BY canal;

-- Hallazgo: el primer periodo concentra el 56.18% de la facturacion.
-- Ambos registran 5 ventas, pero el primero genera 796.00 mas.


-- ============================================================
-- CONTROLES DE CALIDAD Y VALIDACION CONTRA EL MODULO 4
-- ============================================================
-- Se incorporan las recomendaciones de la devolucion anterior
-- para comprobar que los JOINs no alteran las metricas originales.

-- CONTROL 1: Validacion de indicadores generales.

SELECT
    COUNT(*) AS cantidad_ventas,
    COUNT(DISTINCT v.id_venta) AS ventas_unicas,
    SUM(v.cantidad * v.precio_unitario) AS total_facturado,
    CAST(AVG(v.cantidad * v.precio_unitario)
        AS DECIMAL(18,2)) AS ticket_promedio,
    COUNT(DISTINCT c.id_cliente) AS clientes_compradores
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria;


-- CONTROL 2: Ranking de productos con nombres.

SELECT TOP 5
    p.id_producto,
    p.nombre_producto,
    SUM(v.cantidad) AS unidades_vendidas,
    SUM(v.cantidad * v.precio_unitario) AS total_facturado
FROM ventas AS v
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre_producto
ORDER BY total_facturado DESC, p.id_producto;


-- CONTROL 3: Clientes recurrentes con nombres.

SELECT
    c.id_cliente,
    c.nombre AS nombre_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(v.cantidad * v.precio_unitario) AS total_gastado
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC, c.id_cliente;


-- CONTROL 4: Comparacion de productos contra el promedio.
-- Se aplica la devolucion de M4: ;WITH y tratamiento de empates.

;WITH facturacion_por_producto AS (
    SELECT
        p.id_producto,
        p.nombre_producto,
        SUM(v.cantidad * v.precio_unitario) AS total_facturado
    FROM ventas AS v
    INNER JOIN productos AS p
        ON v.id_producto = p.id_producto
    GROUP BY p.id_producto, p.nombre_producto
)
SELECT
    id_producto,
    nombre_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM facturacion_por_producto
        ) THEN 'Por encima'

        WHEN total_facturado < (
            SELECT AVG(total_facturado)
            FROM facturacion_por_producto
        ) THEN 'Por debajo'

        ELSE 'Igual al promedio'
    END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC, id_producto;

-- ============================================================
-- CONCLUSION DE LA AUDITORIA TECNICA
-- ============================================================
-- Los JOINs conservan las 10 ventas originales y una
-- facturacion total de 6444.00, sin duplicar operaciones.
-- El ticket promedio permanece en 644.40.
-- Los rankings de productos y clientes coinciden con M4.
-- Se incorpora el tratamiento de empates en CASE WHEN
-- y el uso de ;WITH, siguiendo la devolucion docente.
-- Los resultados serviran como base para el futuro
-- dashboard de Power BI.