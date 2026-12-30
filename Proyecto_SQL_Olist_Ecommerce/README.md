# Olist: ¿cuánto cuestan los retrasos de entrega?

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-1F3A5F?style=flat-square&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-1F3A5F?style=flat-square)
![Python](https://img.shields.io/badge/Python-1F3A5F?style=flat-square&logo=python&logoColor=white)
![Matplotlib](https://img.shields.io/badge/Matplotlib-1F3A5F?style=flat-square)

> **Resultado:** solo el **6.8%** de los pedidos llega tarde, pero concentra el **33% de las malas reseñas**. Río de Janeiro es donde conviene actuar primero.

Estos resultados también se pueden explorar en el [dashboard de Power BI](../Proyecto_PowerBI_Olist_Dashboard).

## Problema de negocio
Olist conecta a pequeños vendedores de Brasil con grandes tiendas en línea. Este proyecto responde: **¿cuánto afectan los retrasos a la satisfacción de los clientes, y dónde conviene actuar primero?**

## Datos
Casi 100,000 pedidos reales y anonimizados. Se analiza de **enero de 2017 a agosto de 2018**, los meses con datos completos: 97,905 pedidos y R\$ 13.4 millones en ventas.

```mermaid
erDiagram
    clientes ||--|| pedidos : realiza
    pedidos ||--o{ articulos : contiene
    pedidos ||--o{ pagos : "se paga con"
    pedidos ||--o| resenas : recibe
    productos ||--o{ articulos : "se vende en"
    vendedores ||--o{ articulos : vende
```

## Preguntas y consultas

| # | Pregunta | SQL utilizado | Respuesta |
|---|---|---|---|
| 1 | [¿Cómo evolucionan las ventas?](sql/consultas/01_ventas_mensuales.sql) | `LAG`, `DATE_TRUNC` | Pico de R\$ 1.00 M en noviembre de 2017; estables en 2018 |
| 2 | [¿Qué categorías venden más?](sql/consultas/02_categorias.sql) | `RANK`, porcentaje acumulado | Salud y belleza (9.3%) y relojes y regalos (8.9%) |
| 3 | [¿Cuántos pedidos llegan tarde?](sql/consultas/03_entregas_tarde.sql) | `FILTER`, `ROLLUP` | 6.8%, con un máximo de 19.0% en marzo de 2018 |
| 4 | [¿Cuánto baja la calificación?](sql/consultas/04_retraso_y_calificacion.sql) | CTE, `CASE` | De 4.29 a 2.10 con 4 a 7 días de retraso |
| 5 | [¿Dónde hay más retrasos?](sql/consultas/05_retrasos_por_estado.sql) | `HAVING`, subconsulta | Río de Janeiro: 12.1% tarde y 22.9% de todos los retrasos |
| 6 | [¿Los clientes vuelven?](sql/consultas/06_recompra.sql) | `LEAD`, `ROW_NUMBER`, cohortes | Solo el 2.0% recompra en 180 días |
| 7 | [¿Quién concentra las ventas?](sql/consultas/07_concentracion_vendedores.sql) | `NTILE` | El 10% de los vendedores genera el 67.4% |
| 8 | [¿Qué clientes valen más?](sql/consultas/08_segmentacion_clientes.sql) | Segmentación RFM | El 18.5% de mayor gasto aporta el 52.2% de las ventas |

## Hallazgos

**Un retraso de más de 3 días hunde la calificación.** Entre 4 y 7 días tarde, el 67.7% de las reseñas son de 1 o 2 estrellas, frente al 9.2% de los pedidos a tiempo.

![Calificación según el retraso](imagenes/02_retraso_calificacion.png)

**Río de Janeiro es la prioridad.** Alagoas tiene la tasa más alta (21.5%), pero con muy pocos pedidos. Río reúne el 12.8% de las entregas y el 22.9% de los retrasos.

![Retrasos por estado](imagenes/03_retrasos_estado.png)

**El negocio depende de pocos vendedores y de clientes nuevos.** El 10% de los vendedores genera dos tercios de las ventas, y casi nadie vuelve a comprar.

![Concentración de ventas](imagenes/04_concentracion_vendedores.png)

## Recomendaciones
1. **Empezar por Río de Janeiro:** revisar transportistas y ajustar las fechas prometidas.
2. **Avisar antes de que el cliente reclame:** contactar a quien vaya a recibir su pedido tarde, antes de que pasen 3 días.
3. **Prepararse para los picos:** los retrasos subieron al 12.4% en noviembre de 2017 y al 19.0% en marzo de 2018.
4. **Probar una campaña de recompra** con los clientes de alto valor inactivos: son el 11.0% y aportaron el 30.7% de las ventas.

## Calidad de los datos
- **`customer_id` no identifica a la persona:** cambia en cada pedido. Para medir la recompra se usa `customer_unique_id`.
- **Pedidos con varias reseñas:** se conserva la más reciente.
- **610 productos sin categoría:** se marcan como `sin_categoria`, no se eliminan.
- **Validación:** ninguna tabla pierde filas, y lo pagado coincide con precio más flete en el 99.69% de los pedidos.

## Optimización
Un índice en `articulos (vendedor_id)` redujo la búsqueda de los artículos de un vendedor de unos **34 ms a 0.15 ms** (mediana de 5 mediciones). [Ver el script](sql/05_indice.sql).

## Limitaciones
- La relación entre retraso y calificación es una asociación: otros problemas del pedido también pueden influir.
- Las ventas son el precio de los artículos, sin flete. No hay datos de costos ni de ganancias.
- No se usa la tabla de geolocalización, porque las preguntas se responden por estado.

## Cómo ejecutarlo
Probado con PostgreSQL 18. Descarga los datos de [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), coloca los CSV en `datos/` y ejecuta en PowerShell, desde esta carpeta:

```powershell
$env:PGCLIENTENCODING = "UTF8"
createdb -U postgres olist
psql -U postgres -d olist -f sql/01_crear_tablas.sql -f sql/02_cargar_datos.sql -f sql/03_limpiar_datos.sql -f sql/04_validar_datos.sql
psql -U postgres -d olist -f sql/consultas/04_retraso_y_calificacion.sql
```

Los resultados ya están en [`resultados/`](resultados). Para crear las gráficas: `pip install -r requirements.txt` y `python graficas.py`.

---
**Datos:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), con licencia [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Los archivos de `resultados/` y las gráficas derivan de esos datos y conservan la misma licencia.

**Abraham Gómez** · [GitHub](https://github.com/abraham232425) · [LinkedIn](https://www.linkedin.com/in/abraham-gomez-rangel)
