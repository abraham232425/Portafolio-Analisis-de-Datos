-- 7. ¿Qué vendedores concentran las ventas? Se dividen en 10 grupos iguales, de mayor a menor venta
WITH por_vendedor AS (
    SELECT vendedor_id, SUM(precio) AS ventas
    FROM olist.v_ventas
    GROUP BY vendedor_id
),
grupos AS (
    SELECT ventas, NTILE(10) OVER (ORDER BY ventas DESC, vendedor_id) AS decil
    FROM por_vendedor
)
SELECT decil,
       COUNT(*)                                                       AS vendedores,
       SUM(ventas)                                                    AS ventas,
       ROUND(AVG(ventas), 2)                                          AS venta_promedio,
       ROUND(100.0 * SUM(ventas) / SUM(SUM(ventas)) OVER (), 1)       AS pct_ventas,
       ROUND(100.0 * SUM(SUM(ventas)) OVER (ORDER BY decil)
             / SUM(SUM(ventas)) OVER (), 1)                           AS pct_acumulado
FROM grupos
GROUP BY decil
ORDER BY decil;
