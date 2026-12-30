# Dashboard de Olist: ¿dónde conviene actuar primero?

![Power BI](https://img.shields.io/badge/Power_BI-1F3A5F?style=flat-square)
![DAX](https://img.shields.io/badge/DAX-1F3A5F?style=flat-square)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-1F3A5F?style=flat-square&logo=postgresql&logoColor=white)
![Modelo en estrella](https://img.shields.io/badge/Modelo_en_estrella-1F3A5F?style=flat-square)

> **Resultado:** Río de Janeiro recibe el **12.8%** de las entregas, pero concentra el **22.9% de los retrasos**. Es donde conviene actuar primero.

![Página de entregas del tablero](imagenes/2_entregas.png)

**[Descargar el tablero (.pbix, 8 MB)](https://github.com/abraham232425/Portafolio-Analisis-de-Datos/raw/main/Proyecto_PowerBI_Olist_Dashboard/Dashboard_Olist.pbix)** y abrirlo con [Power BI Desktop](https://www.microsoft.com/es-mx/power-platform/products/power-bi/desktop), gratuito para Windows. Los datos ya vienen incluidos.

## Problema de negocio
Olist conecta a pequeños vendedores de Brasil con grandes tiendas en línea. El tablero permite a un gerente revisar en minutos **cómo va el negocio, dónde fallan las entregas y de quién dependen las ventas**, con filtros por año y estado.

## Páginas

### 1. Resumen: ¿cómo va el negocio?
Las ventas llegaron a R\$ 1 millón en noviembre de 2017, un 52.1% más que el mes anterior, y se estabilizaron en 2018.

![Página de resumen](imagenes/1_resumen.png)

### 2. Entregas: ¿dónde conviene actuar primero?
Es la página que abre este README. La calificación baja de 4.29 a 2.10 cuando el pedido llega de 4 a 7 días tarde. Alagoas tiene la tasa de retraso más alta, pero con muy pocos pedidos; Río combina una tasa alta con mucho volumen.

### 3. Vendedores y clientes: ¿de quién dependen las ventas?
El 10% de los vendedores genera el 67.4% de las ventas, y solo el 3.0% de los clientes compró más de una vez.

![Página de vendedores y clientes](imagenes/3_vendedores_y_clientes.png)

## Recomendaciones
1. **Empezar por Río de Janeiro:** revisar transportistas y ajustar las fechas prometidas.
2. **Prepararse para los picos:** los retrasos llegaron al 19% en marzo de 2018.
3. **Cuidar a los vendedores principales:** 303 de 3,029 generan dos tercios de las ventas.
4. **Probar una campaña de recompra** con los clientes de alto valor inactivos, que aportaron el 30.7% de las ventas.

## Modelo de datos
Modelo en estrella con 2 tablas de hechos y 5 dimensiones. Los datos se limpian en PostgreSQL, en el [proyecto de SQL](../Proyecto_SQL_Olist_Ecommerce), y se exportan con [este script](modelo/exportar_modelo.sql).

```mermaid
erDiagram
    dim_fecha ||--o{ hecho_ventas : fecha
    dim_estado ||--o{ hecho_ventas : estado
    dim_cliente ||--o{ hecho_ventas : cliente
    dim_producto ||--o{ hecho_ventas : producto
    dim_vendedor ||--o{ hecho_ventas : vendedor
    dim_fecha ||--o{ hecho_entregas : fecha
    dim_estado ||--o{ hecho_entregas : estado
```

## Medidas DAX
El tablero usa 15 medidas, todas en [`medidas.dax`](modelo/medidas.dax). Un ejemplo:

```dax
% malas reseñas =
DIVIDE (
    CALCULATE ( COUNT ( hecho_entregas[calificacion] ), hecho_entregas[calificacion] IN { 1, 2 } ),
    COUNT ( hecho_entregas[calificacion] )
)
```

Se usa `IN { 1, 2 }` en lugar de `<= 2` porque DAX trata un valor vacío como 0 y contaría pedidos sin reseña.

## Validación
Diez indicadores del tablero coinciden con las consultas de PostgreSQL en cuatro escenarios. Una muestra:

| Indicador | Sin filtros | 2018 | Río de Janeiro | 2018 y Río |
|---|---:|---:|---:|---:|
| Ventas (R\$) | 13,449,530 | 7,341,037 | 1,802,436 | 901,278 |
| Pedidos | 97,905 | 53,530 | 12,654 | 6,516 |
| Pedidos tarde | 6.8% | 7.7% | 12.1% | 13.7% |
| Calificación promedio | 4.16 | 4.14 | 3.97 | 3.90 |

## Limitaciones
- Los datos son históricos, de enero de 2017 a agosto de 2018. El tablero no se actualiza solo.
- Los títulos describen el periodo completo y no cambian al aplicar filtros.
- Los grupos de vendedores y los segmentos de clientes se calculan con todo el periodo.
- La relación entre retraso y calificación es una asociación, no una prueba de causa.
- Las ventas son el precio de los artículos, sin flete. No hay datos de costos ni de ganancias.

---
**Datos:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), con licencia [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Se limpiaron, se tradujeron las categorías y se organizaron en un modelo en estrella. El archivo `.pbix` y las imágenes derivan de esos datos y conservan la misma licencia.

**Abraham Gómez** · [GitHub](https://github.com/abraham232425) · [LinkedIn](https://www.linkedin.com/in/abraham-gomez-rangel)
