-- 3. ¿Qué porcentaje de pedidos llega tarde? Por mes de compra y en total (ROLLUP)
SELECT COALESCE(TO_CHAR(DATE_TRUNC('month', fecha_compra), 'YYYY-MM'), 'Total') AS mes,
       COUNT(*)                                                       AS entregados,
       COUNT(*) FILTER (WHERE llego_tarde)                            AS tarde,
       ROUND(100.0 * COUNT(*) FILTER (WHERE llego_tarde) / COUNT(*), 1) AS pct_tarde,
       ROUND(AVG(dias_entrega), 1)                                    AS dias_entrega_promedio
FROM olist.v_entregas
GROUP BY ROLLUP (DATE_TRUNC('month', fecha_compra))
ORDER BY DATE_TRUNC('month', fecha_compra) NULLS LAST;
