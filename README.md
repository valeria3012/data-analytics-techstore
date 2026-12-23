# Data Analytics | Proyecto de retail tecnológico

Proyecto académico del curso de Data Analytics de Coderhouse. El objetivo es construir una base de datos relacional de ventas y obtener métricas de negocio que sirvan de base para un futuro dashboard de inteligencia de negocios.

## Herramientas

- Microsoft SQL Server 2025 Express.
- SQL Server Management Studio (SSMS 22).
- SQL (Transact-SQL).
- GitHub para almacenar y documentar los scripts.

## Estructura del repositorio

```text
data-analytics-techstore/
├── README.md
├── modulo-03/
│   └── ventas_tech_db.sql
└── RetailPro/
    ├── m4_consultas_negocio.sql
    └── README.md
```

TechStore es el nombre del caso de negocio del módulo 3; RetailPro es el nombre solicitado en la consigna del módulo 4. Ambas entregas utilizan la misma base de datos.

## Modelo de datos: Ventas_Tech_DB

| Tabla | Función | Clave primaria | Claves foráneas | Registros de ejemplo |
| --- | --- | --- | --- | ---: |
| `categorias` | Clasifica los productos y almacena su descripción. | `id_categoria` | — | 4 |
| `clientes` | Almacena nombre, correo electrónico, ciudad y fecha de registro de cada cliente. | `id_cliente` | — | 5 |
| `productos` | Registra los productos, su categoría, precio, stock y estado. | `id_producto` | `id_categoria` | 6 |
| `ventas` | Tabla de hechos: registra cliente, producto, cantidad, precio unitario y fecha de cada venta. | `id_venta` | `id_cliente`, `id_producto` | 10 |

### Relaciones

```mermaid
erDiagram
    categorias ||--o{ productos : clasifica
    clientes ||--o{ ventas : realiza
    productos ||--o{ ventas : integra
```

El modelo separa las entidades para evitar repetir información y favorecer la integridad referencial. Las claves primarias identifican los registros y las claves foráneas relacionan las tablas. Los montos utilizan `DECIMAL(10,2)` para evitar las aproximaciones de los tipos de punto flotante; las fechas utilizan `DATE`.

## Cómo ejecutar los scripts

### Requisitos previos

Tener instalado SQL Server y SSMS, con acceso a una instancia local del motor de base de datos. En esta configuración se utiliza `.\SQLEXPRESS` y autenticación de Windows.

### Módulo 3: creación de la base

1. Descargar [ventas_tech_db.sql](modulo-03/ventas_tech_db.sql).
2. Abrir SSMS y conectarse a la instancia local.
3. Abrir el archivo mediante **Archivo > Abrir > Archivo** (`Ctrl+O`).
4. Ejecutar el script completo con `F5`, sin seleccionar solamente un fragmento.
5. Verificar que las cuatro consultas finales devuelvan 4, 5, 6 y 10 filas, respectivamente.

El script crea la base si no existe y se divide en cuatro secciones: DROP (eliminación de tablas), CREATE (estructura y restricciones), INSERT (25 registros) y VALIDACIÓN (consultas de comprobación).

**Advertencia:** al ejecutarse nuevamente, el script elimina y vuelve a crear las cuatro tablas de práctica, restaurando los datos originales. No utilizarlo sobre datos que se deseen conservar.

### Módulo 4: consultas de negocio

1. Comprobar que la base `Ventas_Tech_DB` ya esté creada y cargada.
2. Descargar [m4_consultas_negocio.sql](RetailPro/m4_consultas_negocio.sql) y abrirlo en SSMS.
3. Ejecutar el archivo completo con `F5`.
4. Revisar los cuatro conjuntos de resultados. El script únicamente consulta la información: no modifica las tablas ni los datos.

La documentación específica de las consultas y los resultados esperados está en [RetailPro/README.md](RetailPro/README.md).

## Alcance y próximos pasos

Los datos corresponden al conjunto de ejemplo de marzo de 2024 provisto por el curso. Las siguientes etapas del proyecto incorporarán cruces de tablas, Power Query, Power BI y DAX. El dashboard todavía no forma parte de estas entregas.



---

## Módulo 5 — Consultas SQL con JOINs

**Título:** Cruzando tablas para enriquecer el análisis.

### Objetivo

Integrar las tablas relacionales de RetailPro para enriquecer
el análisis comercial y preparar la fuente de datos para
un futuro dashboard de Power BI.

### Archivos

- [Script SQL - Módulo 5](RetailPro/m5_consultas_joins.sql)
- [Documentación técnica de RetailPro](RetailPro/README.md)

### Competencias aplicadas

- INNER JOIN para integrar tablas relacionales.
- LEFT JOIN e IS NULL para identificar registros sin ventas.
- UNION ALL para consolidar operaciones de distintos períodos.
- CTE y subconsultas.
- Clasificación mediante CASE WHEN, contemplando empates.
- Validación de integridad y consistencia de resultados.
- Análisis comercial y documentación de hallazgos.

### Principales resultados

| Indicador | Resultado |
| --- | ---: |
| Facturación total | 6.444,00 |
| Ticket promedio | 644,40 |
| Ventas registradas | 10 |
| Clientes registrados | 7 |
| Clientes compradores | 5 |
| Clientes sin compras | 2 |
| Productos del catálogo | 7 |
| Productos sin ventas | 1 |
| Participación de Computación | 76,82% |
| Participación de Laptop Pro 15 | 55,87% |

### Control de calidad

Se validó que los JOINs mantienen las métricas originales
del Módulo 4, sin duplicar operaciones ni alterar la facturación.

Se incorporaron las recomendaciones de la devolución docente,
incluyendo el tratamiento de empates en CASE WHEN y el uso
de ;WITH para iniciar expresiones CTE.

El script completo se ejecutó correctamente en SQL Server,
obteniendo ocho conjuntos de resultados y 32 filas.

### Próximos pasos

Utilizar la información enriquecida para desarrollar
indicadores, visualizaciones y dashboards de inteligencia
de negocios en Power BI.
