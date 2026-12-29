-- 4. ¿Cuánto baja la calificación cuando un pedido se retrasa?
WITH clasificado AS (
    SELECT r.calificacion,
           CASE
               WHEN e.dias_retraso <= 0  THEN '1. A tiempo'
               WHEN e.dias_retraso <= 3  THEN '2. 1 a 3 días tarde'
               WHEN e.dias_retraso <= 7  THEN '3. 4 a 7 días tarde'
               WHEN e.dias_retraso <= 14 THEN '4. 8 a 14 días tarde'
               ELSE                           '5. Más de 14 días tarde'
           END AS entrega
    FROM olist.v_entregas e
    JOIN olist.resenas r USING (pedido_id)
)
SELECT entrega,
       COUNT(*)                                                               AS pedidos,
       ROUND(AVG(calificacion), 2)                                            AS calificacion_promedio,
       ROUND(100.0 * COUNT(*) FILTER (WHERE calificacion <= 2) / COUNT(*), 1) AS pct_malas,
       ROUND(100.0 * COUNT(*) FILTER (WHERE calificacion <= 2)
             / SUM(COUNT(*) FILTER (WHERE calificacion <= 2)) OVER (), 1)     AS pct_de_todas_las_malas
FROM clasificado
GROUP BY entrega
ORDER BY entrega;
