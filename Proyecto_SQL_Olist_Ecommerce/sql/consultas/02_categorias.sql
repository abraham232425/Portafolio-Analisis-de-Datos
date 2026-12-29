-- 2. ¿Qué categorías generan más ingresos?
SELECT RANK() OVER (ORDER BY SUM(v.precio) DESC)               AS posicion,
       pr.categoria,
       COUNT(*)                                                AS articulos,
       SUM(v.precio)                                           AS ventas,
       ROUND(AVG(v.precio), 2)                                 AS precio_promedio,
       ROUND(100.0 * SUM(v.precio) / SUM(SUM(v.precio)) OVER (), 1) AS pct_ventas,
       ROUND(100.0 * SUM(SUM(v.precio)) OVER (ORDER BY SUM(v.precio) DESC)
             / SUM(SUM(v.precio)) OVER (), 1)                  AS pct_acumulado
FROM olist.v_ventas v
JOIN olist.productos pr USING (producto_id)
GROUP BY pr.categoria
ORDER BY posicion
LIMIT 10;
