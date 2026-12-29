-- 5. ¿Qué estados tienen más retrasos? Por tasa y por cantidad, para decidir dónde actuar primero
SELECT RANK() OVER (ORDER BY AVG(llego_tarde::int) DESC) AS posicion_tasa,
       estado,
       COUNT(*)                                          AS entregados,
       SUM(llego_tarde::int)                             AS tarde,
       ROUND(100 * AVG(llego_tarde::int), 1)             AS pct_tarde,
       ROUND(100.0 * SUM(llego_tarde::int) / (SELECT COUNT(*) FROM olist.v_entregas WHERE llego_tarde), 1)
                                                         AS pct_de_todos_los_retrasos,
       ROUND(AVG(dias_entrega), 1)                       AS dias_entrega_promedio
FROM olist.v_entregas
GROUP BY estado
HAVING COUNT(*) >= 300          -- evita tasas engañosas en estados con pocos pedidos
ORDER BY posicion_tasa;
