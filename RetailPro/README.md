# Módulo 4 | RetailPro: Consultas SQL de negocio

## Objetivo

Extraer métricas de ventas para responder preguntas del equipo comercial: cuánto se facturó, qué productos generan mayores ingresos, qué clientes son recurrentes y qué productos superan el promedio de facturación.

Esta pre-entrega utiliza la base `Ventas_Tech_DB`, creada en el módulo 3, y trabaja exclusivamente con la tabla `ventas`, sin JOIN. Los productos y clientes se identifican mediante sus IDs.

## Requisitos y ejecución

- SQL Server 2025 Express y SQL Server Management Studio (SSMS 22).
- Base `Ventas_Tech_DB` con los 25 registros originales (10 en la tabla `ventas`).

Si la base todavía no está creada, ejecutar primero [ventas_tech_db.sql](../modulo-03/ventas_tech_db.sql). Este script elimina y reconstruye las tablas de práctica cuando se vuelve a ejecutar, por lo que no debe utilizarse si se necesitan conservar cambios posteriores.

1. Abrir SSMS y conectarse al servidor local `.\SQLEXPRESS` con autenticación de Windows.
2. Descargar y abrir [m4_consultas_negocio.sql](m4_consultas_negocio.sql) (`Ctrl+O`).
3. Ejecutar el script completo (`F5`). La instrucción `USE Ventas_Tech_DB` selecciona la base correspondiente.
4. Revisar los cuatro conjuntos de resultados en la pestaña **Resultados**.

El script es de solo lectura; se puede ejecutar nuevamente sin modificar los datos.

## Consultas y resultados esperados

### 1. Resumen ejecutivo mensual

Agrupa las ventas con `MONTH(fecha_venta)` y calcula la facturación (`SUM`), los pedidos (`COUNT`) y el ticket promedio (`AVG`). El importe de cada venta es `cantidad * precio_unitario`. Dado que todas las ventas de ejemplo corresponden a marzo de 2024, se espera una sola fila.

| Mes | Total facturado | Cantidad de pedidos | Ticket promedio |
| ---: | ---: | ---: | ---: |
| 3 | 6.444,00 | 10 | 644,40 |

### 2. Ranking de productos

Utiliza `TOP 5`, `GROUP BY`, `SUM` y `ORDER BY` para identificar los cinco productos con mayor facturación, junto con sus unidades vendidas.

| ID producto | Unidades vendidas | Total facturado |
| ---: | ---: | ---: |
| 1 | 3 | 3.600,00 |
| 3 | 3 | 1.350,00 |
| 5 | 3 | 390,00 |
| 6 | 4 | 380,00 |
| 2 | 13 | 364,00 |

### 3. Clientes recurrentes

Agrupa por `id_cliente` y utiliza `HAVING COUNT(*) > 1` para identificar a quienes realizaron más de un pedido.

| ID cliente | Cantidad de pedidos | Total gastado |
| ---: | ---: | ---: |
| 1 | 2 | 2.640,00 |
| 5 | 2 | 2.100,00 |
| 3 | 2 | 674,00 |
| 2 | 2 | 520,00 |
| 4 | 2 | 510,00 |

### 4. Facturación por encima o por debajo del promedio

Una expresión de tabla común (`WITH`) calcula primero la facturación total por producto. Luego, una subconsulta calcula el promedio de esos totales y `CASE WHEN` clasifica cada producto. El promedio esperado es 1.074,00 (6.444,00 divididos entre seis productos).

| ID producto | Total facturado | Comparación con el promedio |
| ---: | ---: | --- |
| 1 | 3.600,00 | Por encima |
| 3 | 1.350,00 | Por encima |
| 5 | 390,00 | Por debajo |
| 6 | 380,00 | Por debajo |
| 2 | 364,00 | Por debajo |
| 4 | 360,00 | Por debajo |

## Hallazgos de negocio

1. En marzo de 2024 se facturaron 6.444,00 en 10 pedidos, con un ticket promedio de 644,40.
2. El producto 1 generó 3.600,00 (55,87 % de la facturación total) con solo tres unidades vendidas.
3. Los cinco clientes realizaron dos pedidos cada uno; el cliente 1 registró el mayor gasto total, con 2.640,00.

## Alcance del análisis

Las conclusiones se limitan a los datos de ejemplo del curso. Se considera cada fila de ventas como un pedido según la consigna. No se especifica una moneda. La agrupación por número de mes es adecuada para estos datos de un único año; un análisis de varios años debería distinguir también el año. En la clasificación del promedio, se sigue la condición binaria de la consigna; ningún producto tiene facturación exactamente igual al promedio en este conjunto de datos.
