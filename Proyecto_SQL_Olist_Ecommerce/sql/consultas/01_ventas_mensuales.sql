-- 1. ¿Cómo evolucionan las ventas cada mes?
WITH mensual AS (
    SELECT DATE_TRUNC('month', fecha_compra)::date AS mes,
           COUNT(DISTINCT pedido_id)               AS pedidos,
           SUM(precio)                             AS ventas
    FROM olist.v_ventas
    GROUP BY 1
)
SELECT mes,
       pedidos,
       ventas,
       ROUND(ventas / pedidos, 2) AS ticket_promedio,
       ROUND(100.0 * (ventas / LAG(ventas) OVER (ORDER BY mes) - 1), 1) AS crecimiento_pct
FROM mensual
ORDER BY mes;
