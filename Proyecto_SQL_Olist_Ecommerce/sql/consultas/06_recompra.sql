-- 6. ¿Cuántos clientes vuelven a comprar?
-- Se mide la recompra en los 180 días siguientes, y solo en clientes con 180 días de historia
-- posterior, para que los clientes nuevos no bajen la tasa artificialmente.
WITH compras AS (
    SELECT DISTINCT cliente_unico_id, fecha_compra::date AS dia
    FROM olist.v_ventas
),
ordenadas AS (
    SELECT dia,
           ROW_NUMBER() OVER cliente AS num_compra,
           LEAD(dia)    OVER cliente AS siguiente_dia
    FROM compras
    WINDOW cliente AS (PARTITION BY cliente_unico_id ORDER BY dia)
),
primera AS (
    SELECT dia AS primer_dia,
           COALESCE(siguiente_dia <= dia + 180, FALSE) AS recompro
    FROM ordenadas
    WHERE num_compra = 1
      AND dia + 180 <= DATE '2018-08-31'
)
SELECT COALESCE(TO_CHAR(DATE_TRUNC('quarter', primer_dia), 'YYYY-"T"Q'), 'Total') AS cohorte,
       COUNT(*)                              AS clientes_nuevos,
       SUM(recompro::int)                    AS recompraron,
       ROUND(100 * AVG(recompro::int), 2)    AS pct_recompra
FROM primera
GROUP BY ROLLUP (DATE_TRUNC('quarter', primer_dia))
ORDER BY DATE_TRUNC('quarter', primer_dia) NULLS LAST;
