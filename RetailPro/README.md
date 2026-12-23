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



---

# Módulo 5 | RetailPro: Consultas con JOINs

## Objetivo

Enriquecer el análisis comercial mediante la integración de tablas
relacionales, identificar clientes y productos sin ventas y consolidar
la facturación por períodos mediante UNION ALL.

Esta etapa prepara la fuente de datos para el futuro dashboard de Power BI.

## Archivo de entrega

[m5_consultas_joins.sql](m5_consultas_joins.sql)

## Requisitos y ejecución

- Microsoft SQL Server 2025 Express.
- SQL Server Management Studio (SSMS 22).
- Base de datos Ventas_Tech_DB, creada en el Módulo 3.

1. Abrir SSMS y conectarse a la instancia local.
2. Abrir el archivo m5_consultas_joins.sql.
3. Ejecutar el script completo con F5.
4. Verificar los ocho conjuntos de resultados.

El script incorpora dos clientes y un producto sin ventas mediante
condiciones IF NOT EXISTS, evitando duplicaciones de claves primarias
en ejecuciones sucesivas sobre la base de práctica.

No elimina ni modifica las ventas originales.

## Consultas desarrolladas

### Consulta 1 — Vista base del proyecto (INNER JOIN)

Integra las tablas ventas, clientes, productos y categorias para
obtener una vista enriquecida con 11 columnas y 10 operaciones.

Incluye fecha, cliente, ciudad, producto, categoría, cantidad,
precio unitario y total de venta.

**Hallazgo:** la categoría Computación concentra 4.950,00,
equivalentes al 76,82% de la facturación total.

### Consulta 2 — Clientes sin ventas (LEFT JOIN)

Identifica clientes registrados que todavía no realizaron compras.

| Cliente | Ciudad | Fecha de registro |
| --- | --- | --- |
| Julián Ortiz | Salta | 2024-03-20 |
| Sofía Paz | Neuquén | 2024-03-22 |

**Hallazgo:** 2 de los 7 clientes registrados (28,57%) no realizaron
compras. El área de CRM puede desarrollar acciones de activación
comercial para incentivar su primera compra.

### Consulta 3 — Productos sin ventas (LEFT JOIN)

Identifica artículos del catálogo sin operaciones registradas.

| Producto | Categoría | Precio | Stock |
| --- | --- | ---: | ---: |
| Webcam HD | Accesorios | 65,00 | 25 |

**Hallazgo:** 1 de los 7 productos (14,29%) no registra ventas.
El área de producto puede evaluar acciones promocionales para
Webcam HD, que cuenta con 25 unidades disponibles.

### Consulta 4 — Consolidado por canal (UNION ALL)

Consolida las ventas de dos períodos mediante UNION ALL,
utilizando etiquetas literales para identificar cada origen.

La base no contiene canales comerciales reales, por lo que
la columna canal representa períodos temporales.

| Período | Ventas | Facturación | Participación |
| --- | ---: | ---: | ---: |
| 1 al 10 de marzo | 5 | 3.620,00 | 56,18% |
| 11 al 31 de marzo | 5 | 2.824,00 | 43,82% |
| Total | 10 | 6.444,00 | 100% |

**Hallazgo:** ambos períodos registran cinco operaciones,
pero el primero genera 796,00 adicionales de facturación.

## Auditoría técnica y validación contra el Módulo 4

Se incorporaron cuatro controles adicionales para comprobar
la consistencia de los resultados después de aplicar JOINs.

| Indicador | Módulo 4 | Módulo 5 |
| --- | ---: | ---: |
| Cantidad de ventas | 10 | 10 |
| Facturación total | 6.444,00 | 6.444,00 |
| Ticket promedio | 644,40 | 644,40 |
| Clientes compradores | 5 | 5 |

Los JOINs conservan las operaciones originales sin duplicar registros.

### Ranking de productos

| Producto | Unidades vendidas | Facturación |
| --- | ---: | ---: |
| Laptop Pro 15 | 3 | 3.600,00 |
| Monitor 4K 27 | 3 | 1.350,00 |
| SSD Externo 1TB | 3 | 390,00 |
| Teclado Mecánico | 4 | 380,00 |
| Mouse Inalámbrico | 13 | 364,00 |

### Clientes recurrentes

| Cliente | Pedidos | Total gastado |
| --- | ---: | ---: |
| María López | 2 | 2.640,00 |
| Laura Torres | 2 | 2.100,00 |
| Ana Gómez | 2 | 674,00 |
| Carlos Ruiz | 2 | 520,00 |
| Pedro Sanz | 2 | 510,00 |

### Comparación con el promedio de facturación

El promedio de facturación de los seis productos con ventas
es de 1.074,00.

Laptop Pro 15 y Monitor 4K 27 superan dicho promedio.

La clasificación contempla tres escenarios: por encima,
por debajo e igual al promedio.

## Mejoras incorporadas

A partir de la devolución docente del Módulo 4:

- Tratamiento de empates mediante CASE WHEN.
- Uso de ;WITH para iniciar expresiones CTE.
- Incorporación de nombres descriptivos mediante JOINs.
- Validación de rankings e indicadores originales.
- Control de duplicación de operaciones.
- Documentación de hallazgos cuantitativos de negocio.
- Preparación reproducible de los registros sin ventas.

## Validación de ejecución

El script completo fue ejecutado correctamente en SSMS,
obteniendo ocho conjuntos de resultados y 32 filas en total,
sin errores de ejecución.

## Conclusión y próximos pasos

Las consultas permiten transformar registros transaccionales
en información comercial enriquecida para la toma de decisiones.

La concentración de ingresos, la activación de clientes y los
productos sin movimiento representan oportunidades de análisis
para las próximas etapas del proyecto.

La vista base obtenida mediante INNER JOIN servirá como fuente
para la construcción del dashboard de Power BI.

---

**Autora:** Valeria Iglesias  
**Formación:** Data Analytics — Coderhouse  
**Proyecto:** RetailPro
